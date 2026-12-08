// Pulling library screens during an agent turn. The agent is a separate program and cannot
// call the app, so it runs app/agent/library.js, which uses this file. The app opens a turn
// (startTurn) before the agent starts and closes it (endTurn) when the agent is done; the
// limit per turn is kept in the turn's own file, so it holds whatever the agent is told.
// No Electron in here, so it can be tested with plain node.

const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const projects = require('./projects');

const LIMIT = 10; // screens one message may pull
const turnFile = project => path.join(project.dir, '.vdt', 'pull-turn.json');
const hashOf = text => crypto.createHash('sha1').update(text).digest('hex');

function readTurn(project) {
  try { return JSON.parse(fs.readFileSync(turnFile(project), 'utf8')); } catch { return null; }
}
function writeTurn(project, turn) {
  fs.mkdirSync(path.dirname(turnFile(project)), { recursive: true });
  fs.writeFileSync(turnFile(project), JSON.stringify(turn, null, 2) + '\n');
}

/** Opens a turn. `at` is where the designer is looking on the canvas ({ x, y } in canvas points), or null. */
function startTurn(project, at) {
  const spot = at && Number.isFinite(at.x) && Number.isFinite(at.y) ? { x: Math.round(at.x), y: Math.round(at.y) } : null;
  writeTurn(project, { limit: LIMIT, at: spot, pulled: [] });
}
/** Closes the turn. Returns what it pulled: [{ from, to, hash }] (`to` under screens/). */
function endTurn(project) {
  const turn = readTurn(project);
  fs.rmSync(turnFile(project), { force: true });
  return turn && Array.isArray(turn.pulled) ? turn.pulled : [];
}

/** Every library screen as "<area>/<screen>@<state>", sorted, with the state its layout comes from. */
function listLibrary(libraryRoot) {
  const out = [];
  const walk = dir => {
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
      const full = path.join(dir, entry.name);
      if (entry.isDirectory()) walk(full);
      else if (entry.name.endsWith('.json')) {
        let header = {};
        try { header = JSON.parse(fs.readFileSync(full, 'utf8')); } catch { /* listed anyway */ }
        out.push({ name: path.relative(libraryRoot, full).replace(/\.json$/, '').split(path.sep).join('/'), file: full, layoutFrom: typeof header.layoutFrom === 'string' ? header.layoutFrom : null });
      }
    }
  };
  if (fs.existsSync(libraryRoot)) walk(libraryRoot);
  return out.sort((a, b) => a.name.localeCompare(b.name));
}

/** The library screens whose name holds every word given (no words: all of them). */
function findInLibrary(libraryRoot, words) {
  const wanted = (words || []).map(w => String(w).toLowerCase()).filter(Boolean);
  return listLibrary(libraryRoot).filter(s => wanted.every(w => s.name.toLowerCase().includes(w)));
}

/**
 * Pulls the named library screens into the project, at most what the turn has left.
 * `names` are "<area>/<screen>@<state>" (".json" allowed). A screen the project already has is
 * skipped unless `copy` is true (then it arrives as a numbered state). A state that names a
 * layout goes after that layout's state when both are asked for, so the two stay linked.
 * The new frames form a row where the designer is looking.
 * Returns { pulled: [name], skipped: [name], unknown: [name], overLimit: [name], left }.
 */
function pullMany(project, libraryRoot, names, { copy = false } = {}) {
  const turn = readTurn(project);
  if (!turn) throw new Error('Screens can only be pulled while the designer is waiting for an answer.');
  const library = new Map(listLibrary(libraryRoot).map(s => [s.name, s]));
  const asked = [...new Set(names.map(n => String(n).replace(/\.json$/, '').replace(/^screens\//, '')))];
  const unknown = asked.filter(n => !library.has(n));
  let wanted = asked.filter(n => library.has(n)).map(n => library.get(n));
  // A layout's own state first, then the states that follow it.
  const ownerOf = s => (s.layoutFrom ? `${s.name.split('@')[0]}@${s.layoutFrom}` : null);
  const rank = s => (wanted.some(o => ownerOf(o) === s.name) ? 0 : 1);
  wanted = wanted.map((s, index) => ({ s, index })).sort((a, b) => {
    const sameScreen = a.s.name.split('@')[0] === b.s.name.split('@')[0];
    return sameScreen && rank(a.s) !== rank(b.s) ? rank(a.s) - rank(b.s) : a.index - b.index;
  }).map(x => x.s);

  const screensDir = path.join(project.dir, 'screens');
  const skipped = [];
  if (!copy) {
    wanted = wanted.filter(s => {
      const there = fs.existsSync(path.join(screensDir, s.name + '.json'));
      if (there) skipped.push(s.name);
      return !there;
    });
  }
  const room = Math.max(0, (turn.limit || LIMIT) - turn.pulled.length);
  const overLimit = wanted.slice(room).map(s => s.name);
  wanted = wanted.slice(0, room);

  // Where the row starts: where the designer is looking, moved right past screens in the way.
  const taken = Object.values(projects.placeScreens(project));
  let spot = turn.at;
  if (!spot && taken.length) spot = { x: Math.max(...taken.map(p => p.x)) + projects.SLOT, y: taken[taken.length - 1].y };
  if (!spot) spot = { x: 0, y: 0 };
  const blocked = x => taken.some(p => Math.abs(p.x - x) < projects.SLOT - 20 && Math.abs(p.y - spot.y) < 900);
  let x = spot.x;

  const pulled = [];
  for (const s of wanted) {
    const target = projects.pullScreen(project, libraryRoot, s.file);
    while (blocked(x)) x += projects.SLOT;
    projects.setPosition(project, target, x, spot.y);
    taken.push({ x, y: spot.y });
    turn.pulled.push({ from: s.name + '.json', to: path.relative(screensDir, target), hash: hashOf(fs.readFileSync(target, 'utf8')) });
    pulled.push(s.name);
    writeTurn(project, turn);
  }
  // The next pull of this turn continues the row.
  if (pulled.length) { turn.at = { x: x + projects.SLOT, y: spot.y }; writeTurn(project, turn); }
  return { pulled, skipped, unknown, overLimit, left: Math.max(0, (turn.limit || LIMIT) - turn.pulled.length) };
}

/**
 * project.json after a turn: what it was before the turn plus a record for each pulled screen
 * that is still there. Anything else written to it during the turn is dropped.
 */
function projectRecord(project, textBefore, pulled) {
  const data = JSON.parse(textBefore);
  const kept = pulled.filter(p => fs.existsSync(path.join(project.dir, 'screens', p.to)));
  if (!kept.length) return textBefore;
  const at = new Date().toISOString();
  data.pulled = [...(data.pulled || []), ...kept.map(p => ({ from: p.from, to: p.to, at, by: 'agent' }))];
  return JSON.stringify(data, null, 2) + '\n';
}

module.exports = { LIMIT, turnFile, startTurn, endTurn, listLibrary, findInLibrary, pullMany, projectRecord, hashOf };
