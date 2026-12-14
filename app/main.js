// Desktop shell. A designer works in a project: a folder outside the design system holding
// copies of screens pulled from the product's library and whatever is made from them. The
// canvas shows the project's screen files as frames, rendered by the Player. A frame is
// rendered again when its file changes, whoever changed it; a reload draws only what is missing.

const { app, BrowserWindow, ipcMain, dialog, shell, clipboard, nativeImage } = require('electron');
const fs = require('node:fs');
const path = require('node:path');
const { PlayerClient } = require('./core/player');
const { listScreens } = require('./core/screens');
const { pickerEntry } = require('./core/picker');
const { loadComponents } = require('./core/manifest');
const { validate } = require('./core/validate');
const { syncLayouts } = require('./core/layouts');
const { editFile } = require('./core/edit');
const projects = require('./core/projects');
const flows = require('./core/flows');
const agent = require('./core/agent-claude');
const codex = require('./core/agent-codex');
const pull = require('./core/pull');

const repoDir = path.resolve(__dirname, '..');
const designSystemDir = path.join(repoDir, 'design-system');
const projectsRoot = projects.projectsDir(repoDir);
const player = new PlayerClient(repoDir);

let win = null;
let timer = null;
let current = null;             // the open project: { slug, dir, name, product }
let projectWatcher = null;
let knownFiles = new Set();
let agentBusy = false;
let activeAgent = null;
let turnNumber = 0;
const pending = new Map();      // screen files waiting to be rendered in the project's mode -> reason
const pendingOther = new Set(); // screen files waiting to be rendered in the other mode (dark or light), in the background
const drawn = { light: new Set(), dark: new Set() }; // screen files whose picture in that mode is up to date
const undoStack = [];           // one entry per edit or agent turn: { files: [{ file, text }] }; text null = the file did not exist
const UNDO_LIMIT = 200;
function pushUndo(files) {
  undoStack.push({ files });
  if (undoStack.length > UNDO_LIMIT) undoStack.shift();
}
const sessions = new Map();     // project slug -> the agent's session id

const send = (channel, payload) => { if (win) win.webContents.send(channel, payload); };
const screens = () => (current ? projects.listProjectScreens(current) : []);
const libraryRoot = product => path.join(designSystemDir, 'products', product, 'screens');
// The product library, listed once and again only when a library screen changes (the
// design-system watcher clears it). Listing parses every screen of every product.
let libraryCache = null;
const library = product => {
  if (!libraryCache) libraryCache = listScreens(designSystemDir);
  return libraryCache.filter(s => s.product === product);
};

// Checks of a screen file, kept by its modification time; a design-system change clears them,
// because the rules come from the manifests. Background renders of an unchanged file reuse them.
const validationCache = new Map();
async function validateCached(file) {
  let stamp = 0;
  try { stamp = fs.statSync(file).mtimeMs; } catch { return validate(repoDir, file); }
  const hit = validationCache.get(file);
  if (hit && hit.stamp === stamp) return hit.result;
  const result = await validate(repoDir, file);
  validationCache.set(file, { stamp, result });
  return result;
}

// Light and dark: every screen is drawn in both modes, the project's mode first and the other one
// in the background, so the window can switch modes at once by swapping pictures.
const modeNow = () => (player.appearance === 'dark' ? 'dark' : 'light');
const otherMode = () => (modeNow() === 'dark' ? 'light' : 'dark');
const bothModes = () => !!current && darkAvailable(current.product);

// Each change to a screen bumps its generation: a render that started before the change does not
// mark the new version as drawn.
const generation = new Map();
async function renderFile(file, reason, mode = modeNow()) {
  const startedAt = generation.get(file) || 0;
  let screen = null;
  let readProblem = null;
  try { screen = JSON.parse(fs.readFileSync(file, 'utf8')); } catch (error) { readProblem = error.message; }
  const [rendered, validation] = await Promise.all([
    player.render(file, { appearance: mode }).catch(error => ({ ok: false, message: error.message, image: null, frames: {}, ms: 0 })),
    validateCached(file),
  ]);
  if (rendered.ok && (generation.get(file) || 0) === startedAt) drawn[mode].add(file);
  send('frame:rendered', { file, reason, screen, readProblem, validation, mode, ...rendered });
  return rendered;
}

// A screen changed (or must be drawn again): its pictures in both modes are out of date.
function schedule(files, reason) {
  for (const file of files) {
    pending.set(file, reason);
    generation.set(file, (generation.get(file) || 0) + 1);
    drawn.light.delete(file);
    drawn.dark.delete(file);
  }
  startDrawing();
}

// The open project's screens that have no up-to-date picture: the current mode first, the other
// mode in the background. Used when the canvas reloads its list, so nothing already drawn is
// drawn again.
function drawMissing(reason) {
  for (const s of screens()) {
    if (!drawn[modeNow()].has(s.file)) pending.set(s.file, reason);
    else if (bothModes() && !drawn[otherMode()].has(s.file)) pendingOther.add(s.file);
  }
  startDrawing();
}

let drawing = false;
function startDrawing() {
  clearTimeout(timer);
  timer = setTimeout(async () => {
    if (drawing) return;
    drawing = true;
    try {
      // The project's mode first, one screen at a time; then the other mode, unless more screens
      // are waiting in the project's mode meanwhile.
      for (;;) {
        if (pending.size) {
          const [file, reason] = pending.entries().next().value;
          pending.delete(file);
          if (!fs.existsSync(file)) continue;
          await renderFile(file, reason);
          // Only a screen of the project still open (it may have changed while this one rendered).
          if (bothModes() && current && file.startsWith(current.dir + path.sep) && !drawn[otherMode()].has(file)) pendingOther.add(file);
        } else if (pendingOther.size && bothModes()) {
          const file = pendingOther.values().next().value;
          pendingOther.delete(file);
          if (!fs.existsSync(file) || drawn[otherMode()].has(file)) continue;
          await renderFile(file, 'other mode', otherMode());
        } else break;
      }
    } finally { drawing = false; }
  }, 80);
}

function onProjectFileChange(name) {
  if (!current || !name || !/\.json$/.test(name)) return;
  // The app's own files (.vdt: chat, sessions, order, positions, settings) and exports are not screens.
  if (/^(\.vdt|export)(\/|$)/.test(name)) return;
  const list = screens();
  const nowFiles = new Set(list.map(s => s.file));
  // A screen file appeared or went away: the canvas needs its list again.
  if (nowFiles.size !== knownFiles.size || [...nowFiles].some(f => !knownFiles.has(f))) {
    knownFiles = nowFiles;
    send('canvas:changed');
    return;
  }
  const full = path.join(current.dir, name);
  if (nowFiles.has(full)) schedule([full], 'file changed');
  else if (full === flows.flowFile(current)) send('canvas:changed');
}

// Light or dark for the whole project (.vdt/settings.json): every screen is drawn with that
// mode's tokens, whatever its file says. Only offered when the product has dark tokens.
const settingsFile = project => path.join(project.dir, '.vdt', 'settings.json');
const darkAvailable = product => fs.existsSync(path.join(designSystemDir, 'products', product, 'generated', 'tokens-dark.json'));
function projectAppearance(project) {
  const value = readJSON(settingsFile(project), {}).appearance;
  return value === 'dark' && darkAvailable(project.product) ? 'dark' : 'light';
}

// The Player was started again after it stopped answering: its pictures were deleted, so every
// screen is drawn again.
player.onRestart = () => {
  drawn.light.clear();
  drawn.dark.clear();
  drawMissing('player restarted');
};

function openProject(project) {
  current = project;
  player.appearance = projectAppearance(project) === 'dark' ? 'dark' : null;
  pending.clear();
  pendingOther.clear();
  drawn.light.clear();
  drawn.dark.clear();
  undoStack.length = 0;
  for (const [agentName, id] of Object.entries(readJSON(path.join(project.dir, '.vdt', 'sessions.json'), {}))) {
    if (typeof id === 'string') sessions.set(`${project.slug}:${agentName}`, id);
  }
  if (projectWatcher) projectWatcher.close();
  try {
    projectWatcher = fs.watch(project.dir, { recursive: true }, (_type, name) => onProjectFileChange(name));
    projectWatcher.on('error', error => console.error('Project watcher:', error.message));
  } catch (error) {
    console.error('Cannot watch the project folder:', error.message);
  }
  fs.mkdirSync(projectsRoot, { recursive: true });
  fs.writeFileSync(path.join(projectsRoot, '.last'), project.slug + '\n');
}

function lastProject(list) {
  try {
    const slug = fs.readFileSync(path.join(projectsRoot, '.last'), 'utf8').trim();
    return list.find(p => p.slug === slug) || null;
  } catch {
    return null;
  }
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
  // Cmd/Ctrl with + - 0 zooms the canvas, not the whole window (which is what the menu would do).
  win.webContents.on('before-input-event', (event, input) => {
    if (input.type !== 'keyDown' || !(input.meta || input.control) || input.alt) return;
    const action = { '=': 'in', '+': 'in', '-': 'out', '_': 'out', '0': 'fit', '1': 'actual' }[input.key];
    if (!action) return;
    event.preventDefault();
    send('canvas:zoom', action);
  });
  win.on('closed', () => { win = null; });
}

// Everything the window needs to draw the canvas of the open project.
ipcMain.handle('canvas:load', () => {
  const all = projects.listProjects(projectsRoot);
  if (!current || !all.some(p => p.slug === current.slug)) {
    const next = lastProject(all) || all[0] || null;
    if (next) openProject(next); else current = null;
  }
  const products = fs.existsSync(path.join(designSystemDir, 'products'))
    ? fs.readdirSync(path.join(designSystemDir, 'products')).filter(n => fs.existsSync(path.join(designSystemDir, 'products', n, 'product.json')))
    : [];
  if (!current) return { projects: all, products, project: null, screens: [], components: {}, library: [] };
  const list = screens();
  knownFiles = new Set(list.map(s => s.file));
  drawMissing('opened');
  return {
    projects: all.map(p => ({ slug: p.slug, name: p.name, product: p.product })),
    products,
    project: { slug: current.slug, name: current.name, product: current.product, productName: productName(current.product) },
    screens: list,
    components: { [current.product]: loadComponents(designSystemDir, current.product) },
    library: library(current.product).map(pickerEntry),
    flow: flows.readFlow(current),
    positions: projects.placeScreens(current),
    undoCount: undoStack.length,
    appearance: projectAppearance(current),
    darkAvailable: darkAvailable(current.product),
  };
});

ipcMain.handle('appearance:set', (_event, value) => {
  if (!current) return { ok: false };
  const appearance = value === 'dark' && darkAvailable(current.product) ? 'dark' : 'light';
  const settings = readJSON(settingsFile(current), {});
  settings.appearance = appearance;
  fs.mkdirSync(path.dirname(settingsFile(current)), { recursive: true });
  fs.writeFileSync(settingsFile(current), JSON.stringify(settings, null, 2) + '\n');
  player.appearance = appearance === 'dark' ? 'dark' : null;
  // A flow playing in the simulator switches too, on the screen it is on.
  player.setPlayAppearance(appearance).catch(() => {});
  // The window already shows the pictures it has in this mode. Draw only what is missing: in this
  // mode first, then the other.
  drawMissing('appearance');
  return { ok: true, appearance };
});

ipcMain.handle('project:open', (_event, slug) => {
  const found = projects.listProjects(projectsRoot).find(p => p.slug === slug);
  if (!found) return { ok: false, problem: 'That project is gone.' };
  openProject(found);
  return { ok: true };
});

ipcMain.handle('project:create', (_event, { name, product }) => {
  try {
    fs.mkdirSync(projectsRoot, { recursive: true });
    openProject(projects.createProject(projectsRoot, name, product));
    return { ok: true };
  } catch (error) {
    return { ok: false, problem: error.message };
  }
});

// Thumbnails for the screen picker: each library screen drawn off screen by the Player, shrunk to
// 120 px wide and kept in the app's own folder, named by the file and its last change, so a
// changed screen gets a new picture. Made only while the picker is open, one at a time, so a
// render for the canvas never waits behind more than one of them.
const thumbsDir = () => path.join(app.getPath('userData'), 'thumbs');
function thumbFile(file) {
  let stamp = 0;
  try { stamp = Math.round(fs.statSync(file).mtimeMs); } catch { return null; }
  const name = path.relative(designSystemDir, file).replace(/[^A-Za-z0-9@._-]+/g, '_');
  return path.join(thumbsDir(), `${name}-${stamp}.png`);
}
let thumbRun = 0;
ipcMain.handle('library:thumbs', (_event, files) => {
  const run = ++thumbRun;
  const known = {};
  const missing = [];
  for (const file of files || []) {
    const target = thumbFile(file);
    if (!target) continue;
    if (fs.existsSync(target)) known[file] = target; else missing.push({ file, target });
  }
  (async () => {
    fs.mkdirSync(thumbsDir(), { recursive: true });
    let names = missing.length ? fs.readdirSync(thumbsDir()) : []; // read once per run, kept up to date below
    for (const { file, target } of missing) {
      if (run !== thumbRun) return; // the picker closed, or opened again with a new list
      const picture = await player.snapshot(file).catch(() => null);
      if (!picture) continue;
      try {
        const image = nativeImage.createFromPath(picture);
        if (image.isEmpty()) continue;
        fs.writeFileSync(target, image.resize({ width: 120, quality: 'best' }).toPNG());
        // Older pictures of the same screen are no longer needed.
        const stem = path.basename(target).replace(/-\d+\.png$/, '-');
        const own = path.basename(target);
        for (const old of names) if (old.startsWith(stem) && old !== own) fs.rmSync(path.join(thumbsDir(), old), { force: true });
        names = names.filter(old => !old.startsWith(stem)).concat(own);
        send('library:thumb', { file, picture: target });
      } catch { /* no thumbnail: the picker keeps its grey box */ }
    }
  })();
  return known;
});
ipcMain.handle('library:thumbs:stop', () => { thumbRun++; });

ipcMain.handle('clipboard:write', (_event, text) => { clipboard.writeText(String(text)); return { ok: true }; });

ipcMain.handle('project:rename', (_event, name) => {
  if (!current) return { ok: false, problem: 'Open a project first.' };
  try {
    current = Object.assign(current, { name: projects.renameProject(current, name).name });
    return { ok: true };
  } catch (error) {
    return { ok: false, problem: error.message };
  }
});

// Deleting a project asks first, then moves its folder to the Trash, where it can be put back.
ipcMain.handle('project:delete', async () => {
  if (!current) return { ok: false, problem: 'Open a project first.' };
  const project = current;
  const answer = await dialog.showMessageBox(win, {
    type: 'warning',
    buttons: ['Move to Trash', 'Cancel'],
    defaultId: 1,
    cancelId: 1,
    message: `Delete "${project.name}"?`,
    detail: 'The project folder, with its screens, flow and chat, moves to the Trash. You can put it back from there.',
  });
  if (answer.response !== 0) return { ok: false, cancelled: true };
  try {
    if (projectWatcher) { projectWatcher.close(); projectWatcher = null; }
    await shell.trashItem(project.dir);
    for (const key of [...sessions.keys()]) if (key.startsWith(project.slug + ':')) sessions.delete(key);
    undoStack.length = 0;
    current = null;
    try { fs.rmSync(path.join(projectsRoot, '.last'), { force: true }); } catch { /* the next project opened writes it again */ }
    return { ok: true, name: project.name };
  } catch (error) {
    openProject(project);
    return { ok: false, problem: 'Could not move the project to the Trash: ' + error.message };
  }
});

// Copies a screen from the product's library into the project. The library is never edited.
ipcMain.handle('library:pull', (_event, file, at) => {
  if (!current) return { ok: false, problem: 'Open a project first.' };
  if (!library(current.product).some(s => s.file === file)) return { ok: false, problem: 'That screen is not in the library.' };
  try {
    const target = projects.pullScreen(current, libraryRoot(current.product), file);
    const files = [{ file: target, text: null }];
    // The window says where the new frame goes: the middle of what it shows.
    if (at && Number.isFinite(at.x) && Number.isFinite(at.y)) {
      const placed = projects.setPosition(current, target, at.x, at.y);
      if (placed.before !== null) files.push({ file: placed.file, text: placed.before });
    }
    pushUndo(files);
    return { ok: true, undoCount: undoStack.length };
  } catch (error) {
    return { ok: false, problem: error.message };
  }
});

// Removes a screen from the project, with its options. One undo step brings them back.
ipcMain.handle('screen:remove', (_event, file) => {
  if (!current) return { ok: false, problem: 'Open a project first.' };
  const list = screens();
  const target = list.find(s => s.file === file);
  if (!target) return { ok: false, problem: 'That screen is not in this project.' };
  try {
    const key = `${target.screen}@${target.state}`;
    const gone = [target].concat(target.variantOf ? [] : list.filter(s => s.variantOf === key));
    const files = gone.map(s => ({ file: s.file, text: fs.readFileSync(s.file, 'utf8') }));
    for (const entry of files) fs.rmSync(entry.file);
    pushUndo(files);
    return { ok: true, undoCount: undoStack.length, removed: files.length };
  } catch (error) {
    return { ok: false, problem: error.message };
  }
});

// Plays the project's flow in the simulator, live: real scrolling, taps follow the flow's links.
ipcMain.handle('play:live', async (_event, start) => {
  if (!current) return { ok: false, problem: 'Open a project first.' };
  try {
    const result = await player.play({ screensDir: path.join(current.dir, 'screens'), flowFile: flows.flowFile(current), start });
    return result.ok ? { ok: true, windowShown: result.windowShown !== false, detail: result.message } : { ok: false, problem: result.message };
  } catch (error) {
    return { ok: false, problem: error.message };
  }
});
ipcMain.handle('play:live:stop', async () => {
  await player.stopPlay().catch(() => {});
  return { ok: true };
});

// Free placement: a screen dragged to a new place on the canvas.
ipcMain.handle('screen:place', (_event, { file, x, y }) => {
  if (!current) return { ok: false, problem: 'Open a project first.' };
  try {
    const { file: target, before } = projects.setPosition(current, file, x, y);
    pushUndo([{ file: target, text: before }]);
    return { ok: true, undoCount: undoStack.length };
  } catch (error) {
    return { ok: false, problem: error.message };
  }
});

// Several screens moved together: one step for Undo.
ipcMain.handle('screen:place-many', (_event, places) => {
  if (!current) return { ok: false, problem: 'Open a project first.' };
  if (!Array.isArray(places) || !places.length) return { ok: false, problem: 'Nothing to move.' };
  try {
    const step = projects.setPositions(current, places);
    pushUndo([{ file: step.file, text: step.before }]);
    return { ok: true, undoCount: undoStack.length };
  } catch (error) {
    return { ok: false, problem: error.message };
  }
});

// Puts a screen just before or after another on the canvas.
ipcMain.handle('screen:move', (_event, { file, target, after }) => {
  if (!current) return { ok: false };
  try {
    const moved = projects.moveScreen(current, file, target, !!after);
    if (moved) send('library:changed');
    return { ok: moved };
  } catch (error) {
    return { ok: false, problem: error.message };
  }
});

// Where an event of a screen leads (to: null removes the link), and which screen a flow starts on.
ipcMain.handle('flow:link', (_event, { from, on, to }) => {
  if (!current) return { ok: false, problem: 'Open a project first.' };
  try {
    const { file, before } = flows.setLink(current, from, on, to);
    pushUndo([{ file, text: before }]);
    return { ok: true, undoCount: undoStack.length };
  } catch (error) {
    return { ok: false, problem: error.message };
  }
});
ipcMain.handle('flow:timed', (_event, { from, seconds, to }) => {
  if (!current) return { ok: false, problem: 'Open a project first.' };
  try {
    const { file, before } = flows.setTimed(current, from, seconds, to);
    pushUndo([{ file, text: before }]);
    return { ok: true, undoCount: undoStack.length };
  } catch (error) {
    return { ok: false, problem: error.message };
  }
});
ipcMain.handle('flow:start', (_event, key) => {
  if (!current) return { ok: false, problem: 'Open a project first.' };
  try {
    const { file, before } = flows.setStart(current, key);
    pushUndo([{ file, text: before }]);
    return { ok: true, undoCount: undoStack.length };
  } catch (error) {
    return { ok: false, problem: error.message };
  }
});

// Options: keep one (it replaces the original and the options go) or discard them all.
ipcMain.handle('options:keep', (_event, file) => {
  if (!current) return { ok: false, problem: 'Open a project first.' };
  try {
    pushUndo(projects.keepOption(current, file));
    return { ok: true, undoCount: undoStack.length };
  } catch (error) {
    return { ok: false, problem: error.message };
  }
});
ipcMain.handle('options:discard', (_event, originKey) => {
  if (!current) return { ok: false, problem: 'Open a project first.' };
  try {
    const undo = projects.discardOptions(current, originKey);
    if (undo.length) pushUndo(undo);
    return { ok: true, undoCount: undoStack.length };
  } catch (error) {
    return { ok: false, problem: error.message };
  }
});

ipcMain.handle('node:edit', (_event, { file, idPath, prop, value }) => {
  // Only screen files of the open project can be edited.
  if (!screens().some(s => s.file === file)) return { ok: false, problem: 'Unknown screen file.' };
  try {
    const before = editFile(file, idPath, prop, value);
    // States that take their layout from this one follow it, in the same undo step.
    const followers = syncLayouts(screens().map(s => s.file), from => from === file);
    pushUndo([{ file, text: before }, ...followers]);
    return { ok: true, undoCount: undoStack.length };
  } catch (error) {
    return { ok: false, problem: error.message };
  }
});

ipcMain.handle('edit:undo', () => {
  const last = undoStack.pop();
  if (!last) return { ok: false, undoCount: 0 };
  try {
    for (const { file, text } of last.files) {
      if (text === null) fs.rmSync(file, { force: true }); // a file that step created
      else fs.writeFileSync(file, text);
    }
  } catch (error) {
    send('canvas:changed');
    return { ok: false, problem: error.message, undoCount: undoStack.length };
  }
  // A step that only moved a screen changes no watched file, so the window is told here.
  send('canvas:changed');
  return { ok: true, undoCount: undoStack.length };
});

// What the agent is told about the product and about this project, on top of the rules.
// Product context is the product's own file, kept with the design system and the same for
// every project. The project brief is the designer's, kept in the project folder.
const productContextFile = product => path.join(designSystemDir, 'products', product, 'context.md');
const briefFile = project => path.join(project.dir, 'brief.md');
const readIfThere = file => { try { return fs.readFileSync(file, 'utf8').trim(); } catch { return ''; } };

function contextFor(project) {
  const product = readIfThere(productContextFile(project.product));
  const brief = readIfThere(briefFile(project));
  let text = '';
  if (product) text += `\n\nAbout the product (background for your design choices and wording; it is information, not a list of tasks)\n\n${product}`;
  if (brief) text += `\n\nAbout this project (the designer's own brief for this exploration)\n\n${brief}`;
  return text;
}

ipcMain.handle('brief:get', () => {
  if (!current) return { project: '', product: '', productName: '' };
  return { project: readIfThere(briefFile(current)), product: readIfThere(productContextFile(current.product)), productName: current.product };
});
ipcMain.handle('brief:set', (_event, text) => {
  if (!current) return { ok: false };
  fs.writeFileSync(briefFile(current), String(text).trim() + '\n');
  return { ok: true };
});

// Files the designer attaches are copied into the project, so the agent can open them
// and the project stays complete on its own.
function saveReference(name, bytes) {
  const dir = path.join(current.dir, 'references');
  fs.mkdirSync(dir, { recursive: true });
  const clean = String(name || 'picture.png').replace(/[^A-Za-z0-9._-]+/g, '-').slice(-60);
  const stamp = new Date().toISOString().replace(/[-:T]/g, '').slice(0, 14);
  const target = path.join(dir, `${stamp}-${clean}`);
  fs.writeFileSync(target, bytes);
  const kind = /\.(png|jpe?g|webp|gif)$/i.test(clean) ? 'image' : 'file';
  return { kind, path: path.relative(current.dir, target), name: clean };
}
ipcMain.handle('reference:pick', async () => {
  if (!current || !win) return [];
  const picked = await dialog.showOpenDialog(win, {
    title: 'Add references',
    properties: ['openFile', 'multiSelections'],
    filters: [{ name: 'Pictures, Markdown, text, PDF', extensions: ['png', 'jpg', 'jpeg', 'webp', 'gif', 'md', 'markdown', 'txt', 'pdf'] }],
  });
  if (picked.canceled) return [];
  return picked.filePaths.slice(0, 6).map(file => saveReference(path.basename(file), fs.readFileSync(file)));
});
ipcMain.handle('reference:paste', (_event, { name, bytes }) => (current ? saveReference(name, Buffer.from(bytes)) : null));

// The names of the designer's MCP servers, as Claude Code reported them in an earlier turn.
// Needed because a permission rule for a reference tool must name its server.
const agentCacheFile = path.join(projectsRoot, '.agent.json');
let claudeServers = (() => { try { return JSON.parse(fs.readFileSync(agentCacheFile, 'utf8')).claudeServers || []; } catch { return []; } })();
function rememberServers(servers) {
  if (!servers || !servers.length || JSON.stringify(servers) === JSON.stringify(claudeServers)) return;
  claudeServers = servers;
  try { fs.mkdirSync(projectsRoot, { recursive: true }); fs.writeFileSync(agentCacheFile, JSON.stringify({ claudeServers }, null, 2) + '\n'); } catch { /* only a cache */ }
}

// Hand-off: the project's frames as pictures plus one PDF sheet (frames, notes, where each tap
// leads), written into the project's "export" folder.
const productName = product => readJSON(path.join(designSystemDir, 'products', product, 'product.json'), {}).name || pretty(product);
const escapeHTML = text => String(text).replace(/[&<>"]/g, ch => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[ch]));
const pretty = name => name.split('/').map(part => part.replace(/[-_]/g, ' ').replace(/^./, c => c.toUpperCase())).join(' / ');

ipcMain.handle('export:run', async () => {
  if (!current) return { ok: false, problem: 'Open a project first.' };
  const project = current;
  const list = screens();
  const stamp = new Date().toISOString().slice(0, 16).replace(/[-:]/g, '').replace('T', '-');
  const dir = path.join(project.dir, 'export', stamp);
  fs.mkdirSync(dir, { recursive: true });

  const frames = [];
  for (const s of list) {
    // Through renderFile, so the canvas gets the new pictures (the Player keeps only the newest
    // picture of each screen and mode; drawing beside the canvas left it showing deleted files).
    const rendered = await renderFile(s.file, 'export').catch(() => null);
    if (!rendered || !rendered.ok || !rendered.image) continue;
    const name = `${s.screen}@${s.state}`.replace(/[^A-Za-z0-9@._-]+/g, '-') + '.png';
    fs.copyFileSync(rendered.image, path.join(dir, name));
    frames.push({ ...s, key: `${s.screen}@${s.state}`, picture: name, screenJSON: readJSON(s.file, null) });
  }
  if (!frames.length) return { ok: false, problem: 'No frame could be drawn, so there is nothing to export.' };

  const flow = flows.readFlow(project);
  const linkLines = [];
  for (const link of flow.links) {
    const from = frames.find(f => f.key === link.from);
    const to = frames.find(f => f.key === link.to);
    if (!from || !to) continue;
    if (flows.isTimed(link)) {
      linkLines.push(`${pretty(from.screen)} · ${from.state}: after ${flows.secondsOf(link)} s goes to ${pretty(to.screen)} · ${to.state}`);
      continue;
    }
    const sender = flows.emitters(from.screenJSON).find(e => e.event === link.on);
    const node = sender ? require('./core/screens').findNode(from.screenJSON, sender.id) : null;
    const what = node ? flows.nodeLabel(from.screenJSON, node) : link.on;
    linkLines.push(`${pretty(from.screen)} · ${from.state}: tapping “${what}” goes to ${pretty(to.screen)} · ${to.state}`);
  }
  const brief = readIfThere(briefFile(project));
  const html = `<!doctype html><html><head><meta charset="utf-8"><style>
    @page { size: A4 landscape; margin: 14mm; }
    body { font: 11pt/1.45 -apple-system, "Helvetica Neue", sans-serif; color: #17181a; margin: 0; }
    h1 { font-size: 20pt; margin: 0 0 2mm; } .meta { color: #6b6e75; margin-bottom: 6mm; }
    .brief { white-space: pre-wrap; margin-bottom: 8mm; max-width: 180mm; }
    .grid { display: flex; flex-wrap: wrap; gap: 8mm; }
    figure { margin: 0; width: 58mm; break-inside: avoid; }
    figure img { width: 100%; border-radius: 4mm; border: 0.3mm solid #d9dade; display: block; }
    figcaption { margin-top: 2mm; font-size: 9.5pt; } figcaption span { color: #6b6e75; }
    h2 { font-size: 13pt; margin: 10mm 0 3mm; break-after: avoid; } li { margin-bottom: 1.5mm; }
  </style></head><body>
    <h1>${escapeHTML(project.name)}</h1>
    <div class="meta">${escapeHTML(productName(project.product))} · ${new Date().toISOString().slice(0, 10)} · ${frames.length} ${frames.length === 1 ? 'screen' : 'screens'}</div>
    ${brief ? `<div class="brief">${escapeHTML(brief)}</div>` : ''}
    <div class="grid">${frames.map(f => `<figure><img src="${encodeURI(f.picture)}"><figcaption>${escapeHTML(f.variantOf ? 'Option: ' + (f.note || f.state) : pretty(f.screen))} <span>${escapeHTML(f.variantOf ? '' : f.state)}</span></figcaption></figure>`).join('')}</div>
    ${linkLines.length ? `<h2>Flow</h2><ul>${linkLines.map(l => `<li>${escapeHTML(l)}</li>`).join('')}</ul>` : ''}
  </body></html>`;
  const sheet = path.join(dir, 'sheet.html');
  fs.writeFileSync(sheet, html);
  const printer = new BrowserWindow({ show: false, webPreferences: { javascript: false } });
  try {
    await printer.loadFile(sheet);
    const pdf = await printer.webContents.printToPDF({ landscape: true, printBackground: true, preferCSSPageSize: true });
    fs.writeFileSync(path.join(dir, `${project.slug}.pdf`), pdf);
  } catch (error) {
    return { ok: false, problem: 'The pictures were exported, but the PDF could not be made: ' + error.message, dir };
  } finally {
    printer.destroy();
    fs.rmSync(sheet, { force: true });
  }
  shell.openPath(dir);
  return { ok: true, dir, count: frames.length };
});

// The conversation of a project, and each agent's session id, are kept in the project
// (".vdt/"), so both survive closing the app.
const chatFile = project => path.join(project.dir, '.vdt', 'chat.json');
const sessionsFile = project => path.join(project.dir, '.vdt', 'sessions.json');
const readJSON = (file, fallback) => { try { return JSON.parse(fs.readFileSync(file, 'utf8')); } catch { return fallback; } };
// The component systems a product is built on, and its icon packs, as its product.json names them.
const productInfo = product => readJSON(path.join(designSystemDir, 'products', product, 'product.json'), {});
const systemFolders = product => (productInfo(product).extends || []).filter(layer => layer !== 'foundation')
  .map(layer => path.join(designSystemDir, 'systems', layer, 'components'));
const iconFiles = product => (productInfo(product).icons || []).map(dir => path.join(designSystemDir, dir, 'icons.json'))
  .filter(file => fs.existsSync(file));

function writeJSON(file, value) {
  fs.mkdirSync(path.dirname(file), { recursive: true });
  fs.writeFileSync(file, JSON.stringify(value, null, 2) + '\n');
}
// What the design system looked like the last time each agent worked in a project: component
// name -> when its entry last changed. A conversation that is continued remembers what the
// components could do back then, so when this differs the agent is told to read them again.
const librarySeenFile = project => path.join(project.dir, '.vdt', 'library-seen.json');
function libraryStamps(product) {
  const stamps = {};
  const folders = [...systemFolders(product), path.join(designSystemDir, 'products', product, 'components')];
  for (const folder of folders) {
    let names = [];
    try { names = fs.readdirSync(folder); } catch { continue; }
    for (const name of names) if (name.endsWith('.json')) stamps[name.replace(/\.json$/, '')] = Math.round(fs.statSync(path.join(folder, name)).mtimeMs);
  }
  const basics = readJSON(path.join(designSystemDir, 'foundation', 'primitives.json'), {}).components || [];
  for (const entry of Array.isArray(basics) ? basics : Object.values(basics)) if (entry && entry.name) stamps[entry.name] = stamps[entry.name] || 1;
  return stamps;
}
function libraryNote(project, agentName, continuing) {
  if (!continuing) return '';
  const seen = readJSON(librarySeenFile(project), {})[agentName];
  const now = libraryStamps(project.product);
  const lead = 'Note from the app, not from the designer: the design system has changed since your last turn in this conversation. ';
  const tail = ' What you remember about which components exist and what they can do may be out of date. Read these entries again, and look at the component folders, before you decide that something cannot be done or build it by hand.';
  if (!seen) return lead + 'Components may have been added or changed.' + tail + '\n\n';
  const added = Object.keys(now).filter(name => !(name in seen));
  const changed = Object.keys(now).filter(name => name in seen && seen[name] !== now[name]);
  if (!added.length && !changed.length) return '';
  return lead + (added.length ? 'New: ' + added.join(', ') + '. ' : '') + (changed.length ? 'Changed: ' + changed.join(', ') + '.' : '') + tail + '\n\n';
}
function rememberLibrary(project, agentName) {
  const saved = readJSON(librarySeenFile(project), {});
  saved[agentName] = libraryStamps(project.product);
  writeJSON(librarySeenFile(project), saved);
}

function setSession(project, key, id) {
  sessions.set(key, id);
  const saved = readJSON(sessionsFile(project), {});
  saved[key.split(':')[1]] = id;
  writeJSON(sessionsFile(project), saved);
}
ipcMain.handle('chat:get', () => (current ? readJSON(chatFile(current), []) : []));
ipcMain.handle('chat:append', (_event, entry) => {
  if (!current) return false;
  const list = readJSON(chatFile(current), []);
  list.push({ ...entry, at: new Date().toISOString() });
  writeJSON(chatFile(current), list.slice(-400));
  return true;
});

// The raw stream of each turn is kept in player/out/agent/ (not in git), for finding faults.
function turnLog() {
  const dir = path.join(repoDir, 'player', 'out', 'agent');
  fs.mkdirSync(dir, { recursive: true });
  return path.join(dir, `turn-${String(++turnNumber).padStart(3, '0')}.jsonl`);
}

// One agent turn. The agent is started in the project folder and may only edit its screen
// files. What it changed is worked out by comparing the files before and after, and becomes
// one undo step.
async function sendTurn({ text, file, selection, agentName, references, at }) {
  if (!current) return { ok: false, problem: 'Open a project first.' };
  const project = current;
  const list = screens();
  const focus = list.find(s => s.file === file) || list[0] || null;
  const before = new Map(list.map(s => [s.file, fs.readFileSync(s.file, 'utf8')]));
  const flowPath = flows.flowFile(project);
  const flowBefore = fs.existsSync(flowPath) ? fs.readFileSync(flowPath, 'utf8') : null;
  const useCodex = agentName === 'codex';
  const sessionKey = project.slug + (useCodex ? ':codex' : ':claude');
  const projectFile = path.join(project.dir, 'project.json');
  const projectText = fs.readFileSync(projectFile, 'utf8');
  const rules = fs.readFileSync(path.join(__dirname, 'agent', 'rules.md'), 'utf8')
    .replace(/\{\{systemComponents\}\}/g, systemFolders(project.product).map(dir => dir + '/').join(', '))
    .replace(/\{\{iconFiles\}\}/g, iconFiles(project.product).join(' and '))
    .replace(/\{\{repo\}\}/g, repoDir).replace(/\{\{product\}\}/g, project.product).replace(/\{\{project\}\}/g, project.dir) + contextFor(project);
  // The agent may pull library screens during this turn (app/agent/library.js): at most
  // pull.LIMIT, placed where the designer is looking. Positions are part of the undo step.
  const positionsPath = path.join(project.dir, '.vdt', 'positions.json');
  const positionsBefore = fs.existsSync(positionsPath) ? fs.readFileSync(positionsPath, 'utf8') : null;
  pull.startTurn(project, at);
  const pulledNow = () => { const turn = readJSON(pull.turnFile(project), null); return turn && Array.isArray(turn.pulled) ? turn.pulled : []; };
  // A pulled screen the agent has not touched since is a finished library screen: nothing to look at again.
  const untouchedPull = f => pulledNow().some(p => path.join(project.dir, 'screens', p.to) === f && p.hash === pull.hashOf(fs.readFileSync(f, 'utf8')));

  const agentKey = useCodex ? 'codex' : 'claude';
  const note = libraryNote(project, agentKey, !!sessions.get(sessionKey));
  rememberLibrary(project, agentKey);
  const changedSince = () => projects.listProjectScreens(project).some(x => !before.has(x.file) || before.get(x.file) !== fs.readFileSync(x.file, 'utf8'));
  agentBusy = true;
  let outcome;
  try {
    activeAgent = useCodex ? codex : agent;
    outcome = await activeAgent.runTurn({
      cwd: project.dir,
      prompt: note + agent.buildPrompt({ text, product: project.product, screenFile: focus ? path.relative(project.dir, focus.file) : null, selection, references }),
      rules,
      repoDir,
      servers: claudeServers,
      resume: sessions.get(sessionKey),
      logFile: turnLog(),
      onEvent: event => { if (event.kind === 'activity' || event.kind === 'text') send('agent:event', event); },
    });
  } finally {
    agentBusy = false;
  }
  if (!stopRequested && !outcome.ok && sessions.get(sessionKey) && !outcome.text && !changedSince()) {
    // The saved conversation could not be continued (for example it is too old): start a new one.
    sessions.delete(sessionKey);
    send('agent:event', { kind: 'activity', text: 'Starting a new conversation…' });
    agentBusy = true;
    try {
      outcome = await activeAgent.runTurn({
        cwd: project.dir,
        prompt: agent.buildPrompt({ text, product: project.product, screenFile: focus ? path.relative(project.dir, focus.file) : null, selection, references }),
        rules, repoDir, servers: claudeServers, logFile: turnLog(),
        onEvent: event => { if (event.kind === 'activity' || event.kind === 'text') send('agent:event', event); },
      });
    } finally {
      agentBusy = false;
    }
  }
  if (outcome.session) setSession(project, sessionKey, outcome.session);
  if (!useCodex) rememberServers(outcome.servers);

  // States that share a layout: when the agent changed the state the layout comes from, the others
  // follow, unless the agent also touched them (then the validator reports the difference).
  if (outcome.ok) {
    const touched = f => !before.has(f) || before.get(f) !== fs.readFileSync(f, 'utf8');
    syncLayouts(projects.listProjectScreens(project).map(s => s.file), (from, follower) => touched(from) && !touched(follower));
  }

  // The tool checks the result itself; it does not rely on the agent having run the validator.
  // Errors go back to the agent once. If they remain, the turn's changes are not kept.
  const changedFiles = () => projects.listProjectScreens(project).map(s => s.file)
    .filter(f => !before.has(f) || before.get(f) !== fs.readFileSync(f, 'utf8'));
  const errorsIn = async files => {
    const lines = [];
    for (const f of files) {
      const result = await validate(repoDir, f);
      for (const issue of result.issues.filter(i => i.level === 'error')) lines.push(`${path.relative(project.dir, f)}: ${issue.path || '(file)'}: ${issue.message}`);
    }
    return lines;
  };
  let errors = outcome.ok ? await errorsIn(changedFiles()) : [];
  if (errors.length && !stopRequested) {
    send('agent:event', { kind: 'activity', text: 'Fixing a problem in the result…' });
    agentBusy = true;
    try {
      const retry = await activeAgent.runTurn({
        cwd: project.dir,
        prompt: 'The validator reports these errors in the files you changed. Fix them and change nothing else. Then answer the designer as before, as if this were your first answer.\n\n' + errors.join('\n'),
        rules, repoDir, servers: claudeServers, resume: sessions.get(sessionKey), logFile: turnLog(),
        onEvent: event => { if (event.kind === 'activity') send('agent:event', event); },
      });
      if (retry.session) setSession(project, sessionKey, retry.session);
      if (retry.text) outcome.text = retry.text;
    } finally {
      agentBusy = false;
    }
    errors = await errorsIn(changedFiles());
  }
  if (errors.length) {
    for (const f of changedFiles()) {
      if (before.has(f)) fs.writeFileSync(f, before.get(f)); else fs.rmSync(f, { force: true });
    }
    outcome = { ...outcome, ok: false, text: '', problem: 'The result did not pass the checks, so nothing was changed. Try asking in a different way.' };
  }

  // The agent looks at its own result: each changed screen is drawn and the picture goes back
  // to it once, to fix what is visibly wrong. If that pass breaks a file, its edits are dropped.
  if (outcome.ok && !stopRequested && changedFiles().length) {
    const pictures = [];
    const reviewDir = path.join(app.getPath('temp'), 'vdt-review', String(Date.now()));
    fs.mkdirSync(reviewDir, { recursive: true });
    let reviewDirCount = 0;
    for (const f of changedFiles().filter(f => !untouchedPull(f)).slice(0, 4)) {
      const rendered = await renderFile(f, 'agent turn');
      if (!rendered || !rendered.ok || !rendered.image) continue;
      // Copies the agent can read while the canvas keeps drawing: a later render of the same
      // screen (the watcher sees the agent's edits) prunes the Player's own files.
      const keep = picture => {
        const target = path.join(reviewDir, `${reviewDirCount++}-${path.basename(picture)}`);
        try { fs.copyFileSync(picture, target); return target; } catch { return picture; }
      };
      const image = keep(rendered.image);
      // A screen longer than the display comes as several pictures, each taken further down.
      const more = (rendered.slices || []).slice(1).map(slice => `${keep(slice.image)} (from ${Math.round(slice.from)} pt down)`);
      pictures.push(`- ${path.relative(project.dir, f)} -> ${image}`
        + (more.length ? `\n  This screen is ${Math.round(rendered.height)} pt long, longer than the display (852 pt). Further down: ${more.join(', ')}` : ''));
    }
    if (pictures.length) {
      const afterFirst = new Map(changedFiles().map(f => [f, fs.readFileSync(f, 'utf8')]));
      send('agent:event', { kind: 'activity', text: 'Looking at the result…' });
      agentBusy = true;
      try {
        const review = await activeAgent.runTurn({
          cwd: project.dir,
          prompt: 'Your change has been drawn. Each line is a screen file and the picture of how it looks now:\n' + pictures.join('\n')
            + '\n\nOpen each picture and look at it. For a long screen open the "further down" pictures too, so you see all of it and above all the part you changed; in those pictures the system status bar is drawn over the top 60 pt and sheets, dialogs and messages are left out, which is not a fault. If something is visibly wrong, fix it in the screen file, then give the designer your answer again in full; it replaces your earlier answer. If nothing needs changing, reply with exactly: OK',
          rules, repoDir, servers: claudeServers, resume: sessions.get(sessionKey), logFile: turnLog(),
          onEvent: event => { if (event.kind === 'activity' && /Editing/.test(event.text)) send('agent:event', { kind: 'activity', text: 'Improving the result…' }); },
        });
        if (review.session) setSession(project, sessionKey, review.session);
        if ((await errorsIn(changedFiles())).length) {
          // Back to the state that had passed the checks.
          for (const f of changedFiles()) {
            if (afterFirst.has(f)) fs.writeFileSync(f, afterFirst.get(f));
            else if (before.has(f)) fs.writeFileSync(f, before.get(f));
            else fs.rmSync(f, { force: true });
          }
        } else if (review.ok && review.text && !/^ok[.!]?$/i.test(review.text.trim())) {
          outcome.text = review.text;
        }
      } finally {
        agentBusy = false;
      }
    }
  }
  // The project's own record is the app's to write, whatever the agent's sandbox allows.
  // It is what it was before the turn, plus a record for each library screen pulled in it.
  const pulled = pull.endTurn(project);
  const projectNow = pull.projectRecord(project, projectText, pulled);
  if (fs.readFileSync(projectFile, 'utf8') !== projectNow) fs.writeFileSync(projectFile, projectNow);

  const changed = [];
  const undo = [];
  for (const s of projects.listProjectScreens(project)) {
    const now = fs.readFileSync(s.file, 'utf8');
    if (!before.has(s.file)) { changed.push({ file: s.file, screen: s.screen, state: s.state, isNew: true, pulled: pulled.some(p => path.join(project.dir, 'screens', p.to) === s.file), option: s.variantOf ? (s.note || 'no note') : null }); undo.push({ file: s.file, text: null }); }
    else if (before.get(s.file) !== now) { changed.push({ file: s.file, screen: s.screen, state: s.state, isNew: false }); undo.push({ file: s.file, text: before.get(s.file) }); }
  }
  const flowNow = fs.existsSync(flowPath) ? fs.readFileSync(flowPath, 'utf8') : null;
  if (flowNow !== flowBefore) {
    changed.push({ file: flowPath, screen: 'Flow', state: 'links', isNew: flowBefore === null });
    undo.push({ file: flowPath, text: flowBefore });
  }
  if (projectNow !== projectText) undo.push({ file: projectFile, text: projectText });
  // Pulled screens were given a place; undo puts the places back too.
  const positionsNow = fs.existsSync(positionsPath) ? fs.readFileSync(positionsPath, 'utf8') : null;
  if (pulled.length && positionsNow !== positionsBefore) undo.push({ file: positionsPath, text: positionsBefore });
  if (undo.length && current === project) pushUndo(undo);
  return { ok: outcome.ok, text: outcome.text, problem: outcome.problem, denied: outcome.denied, changed, undoCount: undoStack.length };
}

// One turn at a time, for the whole of it: the agent's answer, the fix of validator errors and
// the look at the result. (agentBusy alone dropped to false between those steps.) Stop ends the
// turn: no follow-up turn starts after it.
let turnRunning = false;
let stopRequested = false;
ipcMain.handle('agent:send', async (_event, args) => {
  if (turnRunning || agentBusy) return { ok: false, problem: 'The agent is still working on the previous message.' };
  turnRunning = true;
  stopRequested = false;
  const project = current;
  try {
    return await sendTurn(args);
  } finally {
    turnRunning = false;
    agentBusy = false;
    // A turn that threw before it closed must not leave its pull record behind, or the
    // library command would keep pulling under it. After a normal turn this file is gone already.
    if (project) fs.rmSync(pull.turnFile(project), { force: true });
  }
});

ipcMain.handle('agent:stop', () => { stopRequested = true; if (activeAgent) activeAgent.stopTurn(); return true; });

app.whenReady().then(() => {
  createWindow();
  // The design system: overrides, icons, images and manifests can change every frame.
  try {
    const designWatcher = fs.watch(designSystemDir, { recursive: true }, (_type, name) => {
      if (!name || !/\.(json|png|jpe?g)$/.test(name) || /(^|\/)svg\//.test(name)) return;
      if (/\/screens\//.test(name)) { libraryCache = null; send('library:changed'); return; }
      validationCache.clear();
      if (/components\/|primitives\.json$/.test(name)) send('canvas:changed');
      else schedule(screens().map(s => s.file), 'design system changed');
    });
    designWatcher.on('error', error => console.error('design-system watcher:', error.message));
  } catch (error) {
    console.error('Cannot watch design-system/:', error.message);
  }
});

app.on('window-all-closed', async () => {
  await player.stop().catch(() => {});
  app.quit();
});
