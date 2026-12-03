// Desktop shell. The canvas shows every screen file of the product as a frame, rendered by
// the Player; clicking a component selects it for chat and for direct edits. A frame is
// rendered again whenever its file, or anything else under design-system/, changes, so an
// edit made anywhere (this window, an editor, an agent) shows up at once.

const { app, BrowserWindow, ipcMain } = require('electron');
const fs = require('node:fs');
const path = require('node:path');
const { PlayerClient } = require('./core/player');
const { listScreens } = require('./core/screens');
const { loadComponents } = require('./core/manifest');
const { validate } = require('./core/validate');
const { editFile } = require('./core/edit');
const agent = require('./core/agent-claude');

const repoDir = path.resolve(__dirname, '..');
const designSystemDir = path.join(repoDir, 'design-system');
const player = new PlayerClient(repoDir);

let win = null;
let timer = null;
const pending = new Set();      // screen files waiting to be rendered
const undoStack = [];           // one entry per edit or agent turn: { files: [{ file, text }] }; text null = the file did not exist
const sessions = new Map();     // product -> the agent's session id, so the next turn continues the conversation
let agentBusy = false;
let knownFiles = new Set();

async function renderFile(file, reason) {
  let screen = null;
  let readProblem = null;
  try { screen = JSON.parse(fs.readFileSync(file, 'utf8')); } catch (error) { readProblem = error.message; }
  const [rendered, validation] = await Promise.all([
    player.render(file).catch(error => ({ ok: false, message: error.message, image: null, frames: {}, ms: 0 })),
    validate(repoDir, file),
  ]);
  if (win) win.webContents.send('frame:rendered', { file, reason, screen, readProblem, validation, ...rendered });
}

function schedule(files, reason) {
  for (const file of files) pending.add(file);
  clearTimeout(timer);
  timer = setTimeout(async () => {
    const batch = [...pending];
    pending.clear();
    for (const file of batch) await renderFile(file, reason);
  }, 80);
}

function screens() {
  return listScreens(designSystemDir);
}

function createWindow() {
  win = new BrowserWindow({
    width: 1440,
    height: 940,
    minWidth: 1100,
    minHeight: 680,
    title: 'vibeDesignTool',
    backgroundColor: '#17181a',
    webPreferences: { preload: path.join(__dirname, 'preload.js'), contextIsolation: true, nodeIntegration: false },
  });
  win.loadFile(path.join(__dirname, 'renderer', 'index.html'));
  win.on('closed', () => { win = null; });
}

ipcMain.handle('canvas:load', () => {
  const list = screens();
  knownFiles = new Set(list.map(s => s.file));
  const components = {};
  for (const product of new Set(list.map(s => s.product))) components[product] = loadComponents(designSystemDir, product);
  schedule(list.map(s => s.file), 'opened');
  return { screens: list, components };
});

ipcMain.handle('node:edit', (_event, { file, idPath, prop, value }) => {
  // Only screen files the canvas shows can be edited.
  if (!screens().some(s => s.file === file)) return { ok: false, problem: 'Unknown screen file.' };
  try {
    const before = editFile(file, idPath, prop, value);
    undoStack.push({ files: [{ file, text: before }] });
    if (undoStack.length > 200) undoStack.shift();
    return { ok: true, undoCount: undoStack.length };
  } catch (error) {
    return { ok: false, problem: error.message };
  }
});

ipcMain.handle('edit:undo', () => {
  const last = undoStack.pop();
  if (!last) return { ok: false, undoCount: 0 };
  for (const { file, text } of last.files) {
    if (text === null) fs.rmSync(file, { force: true }); // a file the agent created in that turn
    else fs.writeFileSync(file, text);
  }
  if (last.files.some(f => f.text === null) && win) win.webContents.send('canvas:changed');
  return { ok: true, undoCount: undoStack.length };
});

// The raw stream of each turn is kept in player/out/agent/ (not in git), for finding faults.
let turnNumber = 0;
function turnLog() {
  const dir = path.join(repoDir, 'player', 'out', 'agent');
  fs.mkdirSync(dir, { recursive: true });
  return path.join(dir, `turn-${String(++turnNumber).padStart(3, '0')}.jsonl`);
}

// One agent turn. The agent may only edit screen files of the product; what it changed is
// worked out by comparing the files before and after, and becomes one undo step.
ipcMain.handle('agent:send', async (_event, { text, file, selection }) => {
  if (agentBusy) return { ok: false, problem: 'The agent is still working on the previous message.' };
  const list = screens();
  const current = list.find(s => s.file === file) || list[0];
  if (!current) return { ok: false, problem: 'There is no screen to work on.' };
  const product = current.product;
  const before = new Map();
  for (const s of list.filter(s => s.product === product)) before.set(s.file, fs.readFileSync(s.file, 'utf8'));

  agentBusy = true;
  let outcome;
  try {
    outcome = await agent.runTurn({
      cwd: repoDir,
      prompt: agent.buildPrompt({ text, product, screenFile: path.relative(repoDir, current.file), selection }),
      rules: fs.readFileSync(path.join(__dirname, 'agent', 'rules.md'), 'utf8'),
      product,
      resume: sessions.get(product),
      logFile: turnLog(),
      onEvent: event => { if (win && (event.kind === 'activity' || event.kind === 'text')) win.webContents.send('agent:event', event); },
    });
  } finally {
    agentBusy = false;
  }
  if (outcome.session) sessions.set(product, outcome.session);

  const changed = [];
  const undo = [];
  for (const s of screens().filter(s => s.product === product)) {
    const now = fs.readFileSync(s.file, 'utf8');
    if (!before.has(s.file)) { changed.push({ file: s.file, screen: s.screen, state: s.state, isNew: true }); undo.push({ file: s.file, text: null }); }
    else if (before.get(s.file) !== now) { changed.push({ file: s.file, screen: s.screen, state: s.state, isNew: false }); undo.push({ file: s.file, text: before.get(s.file) }); }
  }
  if (undo.length) undoStack.push({ files: undo });
  return { ok: outcome.ok, text: outcome.text, problem: outcome.problem, denied: outcome.denied, changed, undoCount: undoStack.length };
});

ipcMain.handle('agent:stop', () => { agent.stopTurn(); return true; });

app.whenReady().then(() => {
  createWindow();
  try {
    fs.watch(designSystemDir, { recursive: true }, (_type, name) => {
      if (!name || !/\.(json|png|jpe?g)$/.test(name)) return;
      const full = path.join(designSystemDir, name);
      const list = screens();
      const one = list.find(s => s.file === full);
      // A screen file appeared or went away: the canvas needs its list again.
      const nowFiles = new Set(list.map(s => s.file));
      if (win && (nowFiles.size !== knownFiles.size || [...nowFiles].some(f => !knownFiles.has(f)))) {
        knownFiles = nowFiles;
        win.webContents.send('canvas:changed');
        return;
      }
      // A screen file changes one frame; anything else (overrides, icons, images, manifests) may change all.
      schedule(one ? [one.file] : list.map(s => s.file), 'file changed: ' + name);
      if (!one && /components\/|primitives\.json$/.test(name) && win) win.webContents.send('canvas:changed');
    });
  } catch (error) {
    console.error('Cannot watch design-system/:', error.message);
  }
});

app.on('window-all-closed', async () => {
  await player.stop().catch(() => {});
  app.quit();
});
