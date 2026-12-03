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

const repoDir = path.resolve(__dirname, '..');
const designSystemDir = path.join(repoDir, 'design-system');
const player = new PlayerClient(repoDir);

let win = null;
let timer = null;
const pending = new Set();      // screen files waiting to be rendered
const undoStack = [];           // { file, text } before each edit made in this window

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
    undoStack.push({ file, text: before });
    if (undoStack.length > 200) undoStack.shift();
    return { ok: true, undoCount: undoStack.length };
  } catch (error) {
    return { ok: false, problem: error.message };
  }
});

ipcMain.handle('edit:undo', () => {
  const last = undoStack.pop();
  if (!last) return { ok: false, undoCount: 0 };
  fs.writeFileSync(last.file, last.text);
  return { ok: true, undoCount: undoStack.length };
});

app.whenReady().then(() => {
  createWindow();
  try {
    fs.watch(designSystemDir, { recursive: true }, (_type, name) => {
      if (!name || !/\.(json|png|jpe?g)$/.test(name)) return;
      const full = path.join(designSystemDir, name);
      const list = screens();
      const one = list.find(s => s.file === full);
      // A screen file changes one frame; anything else (overrides, icons, images, manifests) may change all.
      schedule(one ? [one.file] : list.map(s => s.file), 'file changed: ' + name);
      if (!one && /components\/|primitives\.json$/.test(name) && win) win.webContents.send('components:changed');
    });
  } catch (error) {
    console.error('Cannot watch design-system/:', error.message);
  }
});

app.on('window-all-closed', async () => {
  await player.stop().catch(() => {});
  app.quit();
});
