// Designers' projects: folders outside the design system. A project holds copies of screen
// files pulled from a product's library plus whatever is made from them; the library itself
// is never edited. By default projects sit beside the repo, in "../projects".
//
//   <projects>/<slug>/project.json   { schema, name, product, created, pulled: [...] }
//   <projects>/<slug>/screens/**     screen files, same format as the library's

const fs = require('node:fs');
const path = require('node:path');

function projectsDir(repoDir) {
  return process.env.VDT_PROJECTS || path.resolve(repoDir, '..', 'projects');
}

function slugify(name) {
  return name.toLowerCase().normalize('NFKD').replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '').slice(0, 48) || 'project';
}

function readProject(dir) {
  try {
    const data = JSON.parse(fs.readFileSync(path.join(dir, 'project.json'), 'utf8'));
    return { slug: path.basename(dir), dir, name: data.name || path.basename(dir), product: data.product || '', pulled: data.pulled || [] };
  } catch {
    return null;
  }
}

function listProjects(root) {
  if (!fs.existsSync(root)) return [];
  return fs.readdirSync(root, { withFileTypes: true })
    .filter(e => e.isDirectory() && !e.name.startsWith('.') && !e.name.startsWith('_'))
    .map(e => readProject(path.join(root, e.name)))
    .filter(Boolean)
    .sort((a, b) => a.name.localeCompare(b.name));
}

function createProject(root, name, product) {
  const clean = String(name || '').trim();
  if (!clean) throw new Error('Give the project a name.');
  let slug = slugify(clean);
  for (let n = 2; fs.existsSync(path.join(root, slug)); n++) slug = `${slugify(clean)}-${n}`;
  const dir = path.join(root, slug);
  fs.mkdirSync(path.join(dir, 'screens'), { recursive: true });
  const data = { schema: 1, name: clean, product, created: new Date().toISOString(), pulled: [] };
  fs.writeFileSync(path.join(dir, 'project.json'), JSON.stringify(data, null, 2) + '\n');
  return readProject(dir);
}

/** Gives a project a new name. The folder keeps its name, so nothing that points at it breaks. */
function renameProject(project, name) {
  const clean = String(name || '').trim();
  if (!clean) throw new Error('Give the project a name.');
  const file = path.join(project.dir, 'project.json');
  const data = JSON.parse(fs.readFileSync(file, 'utf8'));
  data.name = clean;
  fs.writeFileSync(file, JSON.stringify(data, null, 2) + '\n');
  return readProject(project.dir);
}

/** Screen files of a project: [{ product, screen, state, mode, file }], sorted. */
function listProjectScreens(project) {
  const root = path.join(project.dir, 'screens');
  const out = [];
  if (!fs.existsSync(root)) return out;
  const walk = dir => {
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
      const full = path.join(dir, entry.name);
      if (entry.isDirectory()) walk(full);
      else if (entry.name.endsWith('.json')) {
        let header = {};
        try { header = JSON.parse(fs.readFileSync(full, 'utf8')); } catch { /* shown anyway; the frame reports it */ }
        out.push({
          product: header.product || project.product,
          screen: header.screen || path.relative(root, full).replace(/\.json$/, ''),
          state: header.state || '',
          mode: header.mode || '',
          variantOf: typeof header.variantOf === 'string' ? header.variantOf : null,
          note: typeof header.note === 'string' ? header.note : '',
          file: full,
        });
      }
    }
  };
  walk(root);
  return inCanvasOrder(project, root, out);
}

/**
 * Screens stay where they were first put: the order they were added in is kept in
 * .vdt/order.json, new ones go to the end, and an option sits right after the screen it is for.
 */
function inCanvasOrder(project, root, list) {
  const orderFile = path.join(project.dir, '.vdt', 'order.json');
  let order = [];
  try { order = JSON.parse(fs.readFileSync(orderFile, 'utf8')); } catch { /* first time */ }
  if (!Array.isArray(order)) order = [];
  const names = list.map(s => path.relative(root, s.file));
  const next = order.filter(name => names.includes(name));
  // A new state of a screen that is already there goes right after that screen's last state,
  // so the two stay side by side; a screen that is new altogether goes to the end.
  const sameScreen = (a, b) => a.split('@')[0] === b.split('@')[0];
  for (const name of names.filter(name => !next.includes(name)).sort()) {
    let at = -1;
    next.forEach((other, index) => { if (sameScreen(other, name)) at = index; });
    if (at >= 0) next.splice(at + 1, 0, name); else next.push(name);
  }
  if (JSON.stringify(next) !== JSON.stringify(order)) {
    try {
      fs.mkdirSync(path.dirname(orderFile), { recursive: true });
      fs.writeFileSync(orderFile, JSON.stringify(next, null, 2) + '\n');
    } catch { /* the order is then simply not remembered */ }
  }
  const place = s => next.indexOf(path.relative(root, s.file));
  const plain = list.filter(s => !s.variantOf).sort((a, b) => place(a) - place(b));
  const out = [];
  for (const s of plain) {
    out.push(s);
    out.push(...list.filter(o => o.variantOf === `${s.screen}@${s.state}`).sort((a, b) => place(a) - place(b)));
  }
  // Options whose screen is gone still show, at the end.
  out.push(...list.filter(s => s.variantOf && !out.includes(s)).sort((a, b) => place(a) - place(b)));
  return out;
}

/** Moves a screen to just before or after another in the canvas order. */
function moveScreen(project, file, targetFile, after) {
  const root = path.join(project.dir, 'screens');
  const order = listProjectScreens(project).filter(s => !s.variantOf).map(s => path.relative(root, s.file));
  const name = path.relative(root, file), target = path.relative(root, targetFile);
  if (name === target || !order.includes(name) || !order.includes(target)) return false;
  const next = order.filter(n => n !== name);
  next.splice(next.indexOf(target) + (after ? 1 : 0), 0, name);
  // Options keep their own entries after the plain screens; they are drawn after their screen anyway.
  const options = listProjectScreens(project).filter(s => s.variantOf).map(s => path.relative(root, s.file));
  fs.mkdirSync(path.join(project.dir, '.vdt'), { recursive: true });
  fs.writeFileSync(path.join(project.dir, '.vdt', 'order.json'), JSON.stringify(next.concat(options), null, 2) + '\n');
  return true;
}

// Free placement: where each screen sits on the canvas, in canvas points (a screen is 393 wide),
// kept in .vdt/positions.json by the screen's file name under screens/. Options have no
// position of their own: they are drawn under the screen they belong to and move with it.
const SLOT = 453; // a screen's width plus the room between two screens in a row
const positionsFile = project => path.join(project.dir, '.vdt', 'positions.json');
function readPositions(project) {
  try {
    const data = JSON.parse(fs.readFileSync(positionsFile(project), 'utf8'));
    return data && typeof data === 'object' && !Array.isArray(data) ? data : {};
  } catch { return {}; }
}
/**
 * The position of every plain screen, by absolute file path. A project that has none yet gets
 * its screens in one row in canvas order, as before free placement. A screen that is new goes
 * to the right end of the row of the screen before it in the order.
 */
function placeScreens(project) {
  const root = path.join(project.dir, 'screens');
  const plain = listProjectScreens(project).filter(s => !s.variantOf);
  const names = plain.map(s => path.relative(root, s.file));
  const stored = readPositions(project);
  const next = {};
  for (const name of names) {
    const p = stored[name];
    if (p && Number.isFinite(p.x) && Number.isFinite(p.y)) next[name] = { x: p.x, y: p.y };
  }
  const none = Object.keys(next).length === 0;
  names.forEach((name, index) => {
    if (next[name]) return;
    if (none) { next[name] = { x: index * SLOT, y: 0 }; return; }
    const before = names.slice(0, index).reverse().find(other => next[other]);
    const y = before ? next[before].y : 0;
    const row = Object.values(next).filter(p => Math.abs(p.y - y) < 900);
    next[name] = { x: row.length ? Math.max(...row.map(p => p.x)) + SLOT : 0, y };
  });
  if (JSON.stringify(next) !== JSON.stringify(stored)) {
    try {
      fs.mkdirSync(path.dirname(positionsFile(project)), { recursive: true });
      fs.writeFileSync(positionsFile(project), JSON.stringify(next, null, 2) + '\n');
    } catch { /* the positions are then simply not remembered */ }
  }
  const out = {};
  plain.forEach((s, index) => { out[s.file] = next[names[index]]; });
  return out;
}
/** Moves one screen to a place on the canvas. Returns { file, before } for undo. */
function setPosition(project, file, x, y) {
  return setPositions(project, [{ file, x, y }]);
}

/** Several screens moved together: the project is listed and positions.json written once. */
function setPositions(project, places) {
  placeScreens(project); // every screen has a position before one is changed
  const target = positionsFile(project);
  const before = fs.existsSync(target) ? fs.readFileSync(target, 'utf8') : null;
  const all = readPositions(project);
  for (const { file, x, y } of places) {
    const name = path.relative(path.join(project.dir, 'screens'), file);
    all[name] = { x: Math.round(Number(x)), y: Math.round(Number(y)) };
  }
  fs.mkdirSync(path.dirname(target), { recursive: true });
  fs.writeFileSync(target, JSON.stringify(all, null, 2) + '\n');
  return { file: target, before };
}

// Options: alternatives for one screen, each its own file with "variantOf": "<screen>@<state>"
// (the screen it is an alternative to) and a one-line "note" on what is different.

/**
 * Keeps one option: its content becomes the original screen, and every option of that screen
 * is removed. Returns [{ file, text }] holding what each touched file was before, for undo.
 */
function keepOption(project, optionFile) {
  const list = listProjectScreens(project);
  const option = list.find(s => s.file === optionFile);
  if (!option || !option.variantOf) throw new Error('That frame is not an option.');
  const origin = list.find(s => `${s.screen}@${s.state}` === option.variantOf);
  if (!origin) throw new Error('The screen this is an option for is gone.');
  const undo = [{ file: origin.file, text: fs.readFileSync(origin.file, 'utf8') }];
  const chosen = JSON.parse(fs.readFileSync(option.file, 'utf8'));
  const original = JSON.parse(undo[0].text);
  chosen.screen = original.screen;
  chosen.state = original.state;
  delete chosen.variantOf;
  delete chosen.note;
  fs.writeFileSync(origin.file, JSON.stringify(chosen, null, 2) + '\n');
  for (const other of list.filter(s => s.variantOf === option.variantOf)) {
    undo.push({ file: other.file, text: fs.readFileSync(other.file, 'utf8') });
    fs.rmSync(other.file);
  }
  return undo;
}

/** Removes every option of a screen. Returns [{ file, text }] for undo. */
function discardOptions(project, originKey) {
  const undo = [];
  for (const option of listProjectScreens(project).filter(s => s.variantOf === originKey)) {
    undo.push({ file: option.file, text: fs.readFileSync(option.file, 'utf8') });
    fs.rmSync(option.file);
  }
  return undo;
}

/**
 * Copies a screen file from the library into the project and notes where it came from.
 * `libraryRoot` is the product's screens folder; the copy keeps its path under it.
 * If the project already has that file, the copy gets a numbered state. Returns the new file.
 */
function pullScreen(project, libraryRoot, libraryFile) {
  const relative = path.relative(libraryRoot, libraryFile);
  if (relative.startsWith('..')) throw new Error('That screen is not in the library.');
  const text = fs.readFileSync(libraryFile, 'utf8');
  let target = path.join(project.dir, 'screens', relative);
  let screen = null;
  try { screen = JSON.parse(text); } catch { /* copied as it is */ }
  for (let n = 2; fs.existsSync(target); n++) {
    const state = `${(screen && screen.state) || 'default'}-${n}`;
    target = path.join(project.dir, 'screens', path.dirname(relative), `${path.basename(relative).split('@')[0]}@${state}.json`);
    if (!fs.existsSync(target) && screen) screen = { ...screen, state };
  }
  fs.mkdirSync(path.dirname(target), { recursive: true });
  const original = (() => { try { return JSON.parse(text).state; } catch { return null; } })();
  // A state that shares another state's layout stands on its own in the project unless that
  // state is in the project too.
  let alone = false;
  if (screen && typeof screen.layoutFrom === 'string') {
    const from = path.join(path.dirname(target), `${path.basename(relative).split('@')[0]}@${screen.layoutFrom}.json`);
    if (!fs.existsSync(from)) { screen = { ...screen }; delete screen.layoutFrom; delete screen.adds; alone = true; }
  }
  fs.writeFileSync(target, screen && (alone || screen.state !== original) ? JSON.stringify(screen, null, 2) + '\n' : text);
  const file = path.join(project.dir, 'project.json');
  const data = JSON.parse(fs.readFileSync(file, 'utf8'));
  data.pulled = [...(data.pulled || []), { from: relative, to: path.relative(path.join(project.dir, 'screens'), target), at: new Date().toISOString() }];
  fs.writeFileSync(file, JSON.stringify(data, null, 2) + '\n');
  return target;
}

module.exports = { projectsDir, slugify, listProjects, createProject, renameProject, listProjectScreens, moveScreen, placeScreens, setPosition, setPositions, SLOT, pullScreen, readProject, keepOption, discardOptions };
