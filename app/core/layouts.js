// States that share a layout. A screen file that says "layoutFrom": "<state>" must have the same
// body and background as that sibling state and may differ only in its data. The validator
// enforces it; this module copies the layout across when the source state changes.

const fs = require('node:fs');
const path = require('node:path');

const same = (a, b) => JSON.stringify(a === undefined ? null : a) === JSON.stringify(b === undefined ? null : b);
const read = file => { try { return JSON.parse(fs.readFileSync(file, 'utf8')); } catch { return null; } };

function sourceFile(file, screen) {
  const name = path.basename(file, '.json');
  const at = name.indexOf('@');
  return path.join(path.dirname(file), `${at === -1 ? name : name.slice(0, at)}@${screen.layoutFrom}.json`);
}

// files: every screen file of the project. only: when given, a function(sourceFile, followerFile)
// that says whether this follower may be rewritten. Returns the files it rewrote, with their old text.
function syncLayouts(files, only) {
  const rewritten = [];
  for (const file of files) {
    const screen = read(file);
    if (!screen || typeof screen.layoutFrom !== 'string') continue;
    const from = sourceFile(file, screen);
    const base = read(from);
    if (!base || base.layoutFrom !== undefined) continue;
    if (same(base.body, screen.body) && same(base.background, screen.background)) continue;
    if (only && !only(from, file)) continue;
    const before = fs.readFileSync(file, 'utf8');
    screen.body = base.body;
    if (base.background === undefined) delete screen.background; else screen.background = base.background;
    fs.writeFileSync(file, JSON.stringify(screen, null, 2) + '\n');
    rewritten.push({ file, text: before });
  }
  return rewritten;
}

module.exports = { syncLayouts };
