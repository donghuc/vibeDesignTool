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
    const request = { id, screenFile, outPrefix: prefix, show: true, designSystem: this.designSystemDir };
    fs.writeFileSync(prefix + '.tmp', JSON.stringify(request) + '\n');
    fs.renameSync(prefix + '.tmp', prefix + '.request.json');
    if (!await waitForFile(prefix + '.done', 10)) {
      this.started = false; // start again on the next render
      return { ok: false, message: 'The Player did not answer within 10 seconds.', image: null, frames: {}, ms: Date.now() - started };
    }
    const message = fs.readFileSync(prefix + '.done', 'utf8').trim();
    if (!message.startsWith('ok')) return { ok: false, message, image: null, frames: {}, ms: Date.now() - started };
    const image = prefix + '.live.png';
    await run('xcrun', ['simctl', 'io', this.udid, 'screenshot', image]);
    let frames = {};
    try { frames = JSON.parse(fs.readFileSync(prefix + '.frames.json', 'utf8')); } catch { /* no frames: nothing can be selected */ }
    this.latest.set(screenFile, id);
    this.prune();
    return { ok: true, message, image, frames, ms: Date.now() - started };
  }

  /** Keeps the files of the latest render of each screen file. */
  prune() {
    const keep = new Set(this.latest.values());
    for (const name of fs.readdirSync(this.serveDir)) {
      if (name === 'ready' || keep.has(name.split('.')[0])) continue;
      fs.rmSync(path.join(this.serveDir, name), { force: true });
    }
  }

  async stop() {
    if (this.udid && this.bundleId) await run('xcrun', ['simctl', 'terminate', this.udid, this.bundleId], { allowFailure: true });
    this.started = false;
  }
}

module.exports = { PlayerClient };
