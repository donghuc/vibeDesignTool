// Desktop shell, first slice: pick a screen file, see it rendered by the Player, click a
// component to inspect it. The canvas re-renders whenever a file in design-system/ changes,
// so an edit made anywhere (an editor, an agent in a terminal) shows up at once.

const { app, BrowserWindow, ipcMain } = require('electron');
const fs = require('node:fs');
const path = require('node:path');
const { PlayerClient } = require('./core/player');
const { listScreens } = require('./core/screens');
const { validate } = require('./core/validate');

const repoDir = path.resolve(__dirname, '..');
const designSystemDir = path.join(repoDir, 'design-system');
const player = new PlayerClient(repoDir);

let win = null;
let currentFile = null;
let renderTimer = null;

async function renderCurrent(reason) {
  if (!currentFile || !win) return;
  const file = currentFile;
  let screen = null;
  let readProblem = null;
  try { screen = JSON.parse(fs.readFileSync(file, 'utf8')); } catch (error) { readProblem = error.message; }
  const [rendered, validation] = await Promise.all([
    player.render(file).catch(error => ({ ok: false, message: error.message, image: null, frames: {}, ms: 0 })),
    validate(repoDir, file),
  ]);
  if (file !== currentFile || !win) return; // another screen was opened meanwhile
  win.webContents.send('screen:rendered', { file, reason, screen, readProblem, validation, ...rendered });
}

function scheduleRender(reason) {
  clearTimeout(renderTimer);
  renderTimer = setTimeout(() => renderCurrent(reason), 80);
}

function createWindow() {
  win = new BrowserWindow({
    width: 1440,
    height: 940,
    minWidth: 1000,
    minHeight: 640,
    title: 'vibeDesignTool',
    backgroundColor: '#17181a',
    webPreferences: { preload: path.join(__dirname, 'preload.js'), contextIsolation: true, nodeIntegration: false },
  });
  win.loadFile(path.join(__dirname, 'renderer', 'index.html'));
  win.on('closed', () => { win = null; });
}

ipcMain.handle('screens:list', () => listScreens(designSystemDir).map(s => ({ ...s, relative: path.relative(repoDir, s.file) })));
ipcMain.handle('screen:open', (_event, file) => {
  // Only files the list offered can be opened.
  if (!listScreens(designSystemDir).some(s => s.file === file)) return false;
  currentFile = file;
  scheduleRender('opened');
  return true;
});

app.whenReady().then(() => {
  createWindow();
  // Screen files, override files, icon packs and images all live under design-system/.
  try {
    fs.watch(designSystemDir, { recursive: true }, (_type, name) => {
      if (name && /\.(json|png|jpe?g)$/.test(name) && !/\/svg\//.test(name)) scheduleRender('file changed: ' + name);
    });
  } catch (error) {
    console.error('Cannot watch design-system/:', error.message);
  }
});

app.on('window-all-closed', async () => {
  await player.stop().catch(() => {});
  app.quit();
});
