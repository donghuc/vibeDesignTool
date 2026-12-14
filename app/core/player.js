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
const FIXED = new Set(['Free', 'Sheet', 'Scrim', 'Modal', 'Snackbar', 'Keyboard', 'Overlay']);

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

/**
 * A screen with something modal over it (a dialog, a modal sheet, a scrim, a keyboard) does not
 * scroll, and what lies over it belongs to the display, not to the content. Such a screen is
 * one picture of one display: cut into pictures further down, the sheet lost its lower edge
 * and the rows behind it showed through undimmed (found 2026-12-08, a picker over a long profile).
 */
function holdsStill(screenFile) {
  let screen;
  try { screen = JSON.parse(fs.readFileSync(screenFile, 'utf8')); } catch { return false; }
  const shows = node => {
    if (typeof node.when !== 'string') return true;
    let value = screen.data;
    for (const key of node.when.split('.')) value = value == null ? undefined : value[key];
    return Array.isArray(value) ? value.length > 0 : !!value;
  };
  return (screen.body || []).some(node => node && shows(node)
    && (['Modal', 'Scrim', 'Keyboard', 'SystemAlert'].includes(node.use) || (node.use === 'Sheet' && node.type === 'Modal')));
}

class PlayerClient {
  constructor(repoDir) {
    this.repoDir = repoDir;
    this.designSystemDir = path.join(repoDir, 'design-system');
    this.outDir = path.join(repoDir, 'player', 'out');
    this.serveDir = path.join(this.outDir, 'app-serve');
    this.started = false;
    this.counter = 0;
    this.latest = new Map(); // screen file and mode ('file|light', 'file|dark') -> id of its latest render
    this.appearance = null;  // 'light' | 'dark' for every screen of the open project; null: as each file says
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
    // A start after the first one (the Player stopped answering) has deleted every picture.
    if (this.everStarted && this.onRestart) setTimeout(() => this.onRestart(), 0);
    this.everStarted = true;
    this.started = true;
  }

  /**
   * Shows a screen file in the Player. Renders run one at a time, in the order asked.
   * Returns { ok, message, image, frames, ms }: `image` is a screenshot of the simulator
   * (3 pixels per point), `frames` maps node id paths to frames in points.
   */
  render(screenFile, options = {}) {
    // While a flow is played in the simulator, drawing waits: a render would end the play.
    // options.appearance: 'dark' or 'light' for this render; left out, the project's mode.
    const appearance = options.appearance === undefined ? this.appearance : options.appearance;
    const job = this.queue.then(async () => {
      if (this.playGate) await this.playGate;
      return this.renderNow(screenFile, appearance === 'dark' ? 'dark' : null);
    });
    this.queue = job.catch(() => {});
    return job;
  }

  async renderNow(screenFile, appearance) {
    if (!this.started) await this.start();
    const started = Date.now();
    const id = `r${String(++this.counter).padStart(5, '0')}`;
    const prefix = path.join(this.serveDir, id);
    const fail = message => ({ ok: false, message, image: null, frames: {}, height: SCREEN_HEIGHT, slices: [], ms: Date.now() - started });
    // One request to the Player and one screenshot of the simulator.
    const shot = async (suffix, scrollY) => {
      const p = prefix + suffix;
      const request = { id: id + suffix, screenFile, outPrefix: p, show: true, snapshot: false, designSystem: this.designSystemDir };
      if (appearance) request.appearance = appearance;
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
    const height = holdsStill(screenFile) ? SCREEN_HEIGHT : Math.min(MAX_HEIGHT, Math.max(SCREEN_HEIGHT, Math.ceil(contentBottom(screenFile, frames))));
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
    this.latest.set(screenFile + '|' + (appearance || 'light'), id);
    this.prune();
    return { ok: true, message: first.message, image: first.image, frames, height: covered, slices, ms: Date.now() - started };
  }

  /**
   * Draws a screen file off screen, for a thumbnail: the Player's snapshot (393 x 852 at 3x),
   * with nothing changed on the simulator's display and no screenshot. Queued like render(), one
   * at a time. Returns the path of the picture (in the serve folder, removed at the next prune),
   * or null when it could not be drawn. The screen file's own appearance is used.
   */
  snapshot(screenFile) {
    const job = this.queue.then(async () => {
      if (this.playGate) await this.playGate;
      if (!this.started) await this.start();
      const id = `t${String(++this.counter).padStart(5, '0')}`;
      const p = path.join(this.serveDir, id);
      const request = { id, screenFile, outPrefix: p, show: false, snapshot: true, designSystem: this.designSystemDir };
      fs.writeFileSync(p + '.tmp', JSON.stringify(request) + '\n');
      fs.renameSync(p + '.tmp', p + '.request.json');
      if (!await waitForFile(p + '.done', 10)) return null;
      const message = fs.readFileSync(p + '.done', 'utf8').trim();
      return message.startsWith('ok') && fs.existsSync(p + '.png') ? p + '.png' : null;
    });
    this.queue = job.catch(() => {});
    return job;
  }

  /**
   * Plays a project's flow in the simulator: the Player shows the screens itself, follows the
   * flow's links on taps, and the Simulator window comes to the front. Drawing for the canvas
   * waits until stopPlay().
   */
  play({ screensDir, flowFile, start }) {
    const job = this.queue.then(async () => {
      if (!this.started) await this.start();
      const id = `p${String(++this.counter).padStart(5, '0')}`;
      const prefix = path.join(this.serveDir, id);
      const spec = { screens: screensDir, designSystem: this.designSystemDir };
      if (this.appearance) spec.appearance = this.appearance;
      if (flowFile && fs.existsSync(flowFile)) spec.flow = flowFile;
      if (start) spec.start = start;
      fs.writeFileSync(prefix + '.tmp', JSON.stringify({ id, outPrefix: prefix, play: spec }) + '\n');
      fs.renameSync(prefix + '.tmp', prefix + '.request.json');
      if (!await waitForFile(prefix + '.done', 10)) {
        this.started = false;
        return { ok: false, message: 'The Player did not answer within 10 seconds.' };
      }
      let message = fs.readFileSync(prefix + '.done', 'utf8').trim();
      if (!message.startsWith('ok')) return { ok: false, message };
      if (!this.playGate) this.playGate = new Promise(resolve => { this.releasePlay = resolve; });
      // Show the simulated iPhone's window and bring it to the front; the simulator may be
      // running with no window at all. Xcode 27 replaced Simulator.app with Device Hub, which
      // opens a device through a link; older Xcodes still have Simulator.app. Tried in turn.
      const developer = (await run('/usr/bin/xcode-select', ['-p'], { allowFailure: true })).trim();
      const deviceHub = path.join(developer, '..', 'Applications', 'DeviceHub.app');
      const simulatorApp = path.join(developer, 'Applications', 'Simulator.app');
      const ways = [
        ['/usr/bin/open', [`devices://device/open?id=${this.udid}`]],
        ['/usr/bin/open', ['-a', 'DeviceHub']],
        ['/usr/bin/open', [deviceHub]],
        ['/usr/bin/open', [simulatorApp, '--args', '-CurrentDeviceUDID', this.udid]],
      ];
      let shown = false;
      const problems = [];
      for (const [command, args] of ways) {
        try { await run(command, args); shown = true; break; } catch (error) { problems.push(error.message.trim().split('\n')[0]); }
      }
      if (!shown) message += ' (window: ' + problems.join(' | ') + ')';
      return { ok: true, message, windowShown: shown };
    });
    this.queue = job.catch(() => {});
    return job;
  }

  /** The light / dark switch during a play: the Player redraws the screen on show in that mode. */
  async setPlayAppearance(appearance) {
    if (!this.playGate) return false;
    const id = `p${String(++this.counter).padStart(5, '0')}`;
    const prefix = path.join(this.serveDir, id);
    try {
      fs.writeFileSync(prefix + '.tmp', JSON.stringify({ id, outPrefix: prefix, playAppearance: appearance === 'dark' ? 'dark' : 'light' }) + '\n');
      fs.renameSync(prefix + '.tmp', prefix + '.request.json');
      if (!await waitForFile(prefix + '.done', 3)) return false;
      return fs.readFileSync(prefix + '.done', 'utf8').startsWith('ok');
    } catch { return false; }
  }

  /** Ends the play; waiting renders then run, which puts the canvas's screens back on display. */
  async stopPlay() {
    if (!this.playGate) return;
    const id = `p${String(++this.counter).padStart(5, '0')}`;
    const prefix = path.join(this.serveDir, id);
    try {
      fs.writeFileSync(prefix + '.tmp', JSON.stringify({ id, outPrefix: prefix, stopPlay: true }) + '\n');
      fs.renameSync(prefix + '.tmp', prefix + '.request.json');
      await waitForFile(prefix + '.done', 3);
    } catch { /* the next render ends the play anyway */ }
    const release = this.releasePlay;
    this.playGate = null;
    this.releasePlay = null;
    if (release) release();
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
    await this.stopPlay().catch(() => {});
    if (this.udid && this.bundleId) await run('xcrun', ['simctl', 'terminate', this.udid, this.bundleId], { allowFailure: true });
    this.started = false;
  }
}

module.exports = { holdsStill, PlayerClient };
