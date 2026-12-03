// Direct edits from the window: change one prop of one node in a screen file.
// A prop whose value is a single placeholder, such as "{members.0.name}", shows sample data,
// so the edit goes to the screen's data instead of replacing the placeholder.

const fs = require('node:fs');
const { findNode } = require('./screens');

const WHOLE_PLACEHOLDER = /^\{([^{}]+)\}$/;

/** The value a prop shows: placeholders replaced from the screen's data. */
function shownValue(screen, value) {
  if (typeof value !== 'string') return value;
  return value.replace(/\{([^{}]+)\}/g, (whole, key) => {
    const found = lookup(screen.data, key.split('.'));
    return found === undefined || typeof found === 'object' ? whole : String(found);
  });
}

function lookup(data, parts) {
  let value = data;
  for (const part of parts) {
    if (value === null || typeof value !== 'object') return undefined;
    value = Array.isArray(value) ? value[Number(part)] : value[part];
  }
  return value;
}

/**
 * Where an edit of this prop would be written: { kind: 'node' } | { kind: 'data', path } |
 * { kind: 'none', reason }.
 */
function editTarget(screen, idPath, prop) {
  const node = findNode(screen, idPath);
  if (!node) return { kind: 'none', reason: 'This is not in the screen file.' };
  const current = node[prop];
  if (typeof current !== 'string') return { kind: 'node' };
  const whole = current.match(WHOLE_PLACEHOLDER);
  if (whole) {
    const parts = whole[1].split('.');
    if (parts[0] === 'item') return { kind: 'none', reason: 'This comes from a repeated list; edit it through chat for now.' };
    if (lookup(screen.data, parts) === undefined) return { kind: 'none', reason: 'Its sample data is missing.' };
    return { kind: 'data', path: parts };
  }
  if (current.includes('{')) return { kind: 'none', reason: 'This mixes text and sample data; edit it through chat for now.' };
  return { kind: 'node' };
}

/** Changes the screen object in place. Returns the target used. Throws when it cannot be edited. */
function setProp(screen, idPath, prop, value) {
  const target = editTarget(screen, idPath, prop);
  if (target.kind === 'none') throw new Error(target.reason);
  if (target.kind === 'data') {
    let holder = screen.data;
    for (const part of target.path.slice(0, -1)) holder = Array.isArray(holder) ? holder[Number(part)] : holder[part];
    const last = target.path[target.path.length - 1];
    if (Array.isArray(holder)) holder[Number(last)] = value; else holder[last] = value;
  } else {
    const node = findNode(screen, idPath);
    if (value === undefined) delete node[prop]; else node[prop] = value;
  }
  return target;
}

/** Reads the file, applies the edit, writes it back. Returns the file's text before the edit (for undo). */
function editFile(file, idPath, prop, value) {
  const before = fs.readFileSync(file, 'utf8');
  const screen = JSON.parse(before);
  setProp(screen, idPath, prop, value);
  fs.writeFileSync(file, JSON.stringify(screen, null, 2) + '\n');
  return before;
}

module.exports = { shownValue, editTarget, setProp, editFile };
