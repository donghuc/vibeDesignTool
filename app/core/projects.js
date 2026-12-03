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
          file: full,
        });
      }
    }
  };
  walk(root);
  return out.sort((a, b) => (a.screen + a.state).localeCompare(b.screen + b.state));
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
  fs.writeFileSync(target, screen && screen.state !== original ? JSON.stringify(screen, null, 2) + '\n' : text);
  const file = path.join(project.dir, 'project.json');
  const data = JSON.parse(fs.readFileSync(file, 'utf8'));
  data.pulled = [...(data.pulled || []), { from: relative, to: path.relative(path.join(project.dir, 'screens'), target), at: new Date().toISOString() }];
  fs.writeFileSync(file, JSON.stringify(data, null, 2) + '\n');
  return target;
}

module.exports = { projectsDir, slugify, listProjects, createProject, listProjectScreens, pullScreen, readProject };
