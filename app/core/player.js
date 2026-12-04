// Talks to the Player running in the iOS Simulator (serve mode, see player/Player/.../ServeMode.swift).
// One Player stays running; each render is a small request file and an answer on disk.
// Needs player/run.sh to have been run once (it builds the Player and records the simulator).

const fs = require('node:fs');
const path = require('node:path');
const { execFile } = require('node:child_process');

function run(command, args, { allowFailure = false } = {}) {
  return new Promise((resolve, reject) => {
    execFile(command, args, { maxBuffer: 16 * 1024 * 1024 }, (error, stdout, stderr) => {
      if (error && !allowFailure) reject(new Error(`${command} ${args.slice(0, 3).join(' ')}: ${stderr || error.message}`));
      else resolve(stdout);
    });
  });
}

async function waitForFile(file, seconds) {
  const end = Date.now() + seconds * 1000;
  while (Date.now() < end) {
    if (fs.existsSync(file)) return true;
    await new Promise(r => setTimeout(r, 10));
  }
  return fs.existsSync(file);
}

const SCREEN_HEIGHT = 852;
const MAX_HEIGHT = 852 * 6;
// Of the first picture, rows below this are left to the next one (the home indicator sits there).
const FIRST_ROWS = 800;
// Of a later picture, rows above this are not used (the status bar is drawn over them).
const SKIP_TOP = 60;
const FIXED = new Set(['Free', 'Sheet', 'Scrim', 'Modal', 'Snackbar', 'Keyboard']);

/** Where the scrolling content of a screen ends, in points from the top. */
function contentBottom(screenFile, frames) {
  let body = [];
  try { body = JSON.parse(fs.readFileSync(screenFile, 'utf8')).body || []; } catch { return SCREEN_HEIGHT; }
  let bottom = 0;
  for (const node of body) {
    if (!node || FIXED.has(node.use)) continue;
    const f = frames[node.id];
    if (f) bottom = Math.max(bottom, f.y + f.height);
  }
  return bottom;
}

class PlayerClient {
  constructor(repoDir) {
    this.repoDir = repoDir;
    this.designSystemDir = path.join(repoDir, 'design-system');
    this.outDir = path.join(repoDir, 'player', 'out');
    this.serveDir = path.join(this.outDir, 'app-serve');
    this.started = false;
    this.counter = 0;
    this.latest = new Map(); // screen file -> id of its latest render
    this.queue = Promise.resolve();
  }

  /** Boots the simulator if needed and starts the Player in serve mode. */
  async start() {
    const read = name => {
      const file = path.join(this.outDir, name);
      if (!fs.existsSync(file)) throw new Error(`Missing ${name}. Run "bash player/run.sh" once to build the Player.`);
      return fs.readFileSync(file, 'utf8').trim();
    };
    this.bundleId = read('bundle-id.txt');
    this.udid = read('udid.txt');
    fs.mkdirSync(this.serveDir, { recursive: true });
    for (const name of fs.readdirSync(this.serveDir)) fs.rmSync(path.join(this.serveDir, name), { force: true });
    this.latest.clear();

    await run('xcrun', ['simctl', 'boot', this.udid], { allowFailure: true }); // fails harmlessly when already booted
    await run('xcrun', ['simctl', 'bootstatus', this.udid, '-b']);
    await run('xcrun', ['simctl', 'status_bar', this.udid, 'override', '--time', '9:41', '--batteryState', 'discharging',
      '--batteryLevel', '100', '--wifiBars', '3', '--cellularBars', '4'], { allowFailure: true });
    await run('xcrun', ['simctl', 'terminate', this.udid, this.bundleId], { allowFailure: true });
    await run('xcrun', ['simctl', 'launch', this.udid, this.bundleId, '-serveDir', this.serveDir]);
    if (!await waitForFile(path.join(this.serveDir, 'ready'), 15)) {
      throw new Error('The Player did not report ready within 15 seconds.');
    }
    this.started = true;
  }

  /**
   * Shows a screen file in the Player. Renders run one at a time, in the order asked.
   * Returns { ok, message, image, frames, ms }: `image` is a screenshot of the simulator
   * (3 pixels per point), `frames` maps node id paths to frames in points.
   */
  render(screenFile) {
    const job = this.queue.then(() => this.renderNow(screenFile));
    this.queue = job.catch(() => {});
    return job;
  }

  async renderNow(screenFile) {
    if (!this.started) await this.start();
    const started = Date.now();
    const id = `r${String(++this.counter).padStart(5, '0')}`;
    const prefix = path.join(this.serveDir, id);
    const fail = message => ({ ok: false, message, image: null, frames: {}, height: SCREEN_HEIGHT, slices: [], ms: Date.now() - started });
    // One request to the Player and one screenshot of the simulator.
    const shot = async (suffix, scrollY) => {
      const p = prefix + suffix;
      const request = { id: id + suffix, screenFile, outPrefix: p, show: true, snapshot: false, designSystem: this.designSystemDir };
      if (scrollY) request.scrollY = scrollY;
      fs.writeFileSync(p + '.tmp', JSON.stringify(request) + '\n');
      fs.renameSync(p + '.tmp', p + '.request.json');
      if (!await waitForFile(p + '.done', 10)) {
        this.started = false; // start again on the next render
        return { problem: 'The Player did not answer within 10 seconds.' };
      }
      const message = fs.readFileSync(p + '.done', 'utf8').trim();
      if (!message.startsWith('ok')) return { problem: message };
      await run('xcrun', ['simctl', 'io', this.udid, 'screenshot', p + '.live.png']);
      return { message, image: p + '.live.png' };
    };

    const first = await shot('', 0);
    if (first.problem) return fail(first.problem);
    let frames = {};
    try { frames = JSON.parse(fs.readFileSync(prefix + '.frames.json', 'utf8')); } catch { /* no frames: nothing can be selected */ }

    // A screen longer than the display: more pictures further down, shown one under the other.
    // Each slice says which rows of its picture show which rows of the content, in points.
    const height = Math.min(MAX_HEIGHT, Math.max(SCREEN_HEIGHT, Math.ceil(contentBottom(screenFile, frames))));
    const slices = [{ image: first.image, from: 0, to: Math.min(height, height > SCREEN_HEIGHT ? FIRST_ROWS : SCREEN_HEIGHT), srcY: 0 }];
    let covered = slices[0].to;
    for (let n = 1; covered < height; n++) {
      // The last picture is taken with the content's end at the bottom of the display.
      const scrollY = Math.min(covered - SKIP_TOP, height - SCREEN_HEIGHT);
      const more = await shot('-s' + n, scrollY);
      if (more.problem) break;
      const last = scrollY + SCREEN_HEIGHT >= height;
      const to = last ? height : scrollY + FIRST_ROWS;
      slices.push({ image: more.image, from: covered, to, srcY: covered - scrollY });
      covered = to;
    }
    this.latest.set(screenFile, id);
    this.prune();
    return { ok: true, message: first.message, image: first.image, frames, height: covered, slices, ms: Date.now() - started };
  }

  /** Keeps the files of the latest render of each screen file. */
  prune() {
    const keep = new Set(this.latest.values());
    for (const name of fs.readdirSync(this.serveDir)) {
      if (name === 'ready' || keep.has(name.split('.')[0].split('-')[0])) continue;
      fs.rmSync(path.join(this.serveDir, name), { force: true });
    }
  }

  async stop() {
    if (this.udid && this.bundleId) await run('xcrun', ['simctl', 'terminate', this.udid, this.bundleId], { allowFailure: true });
    this.started = false;
  }
}

module.exports = { PlayerClient };
