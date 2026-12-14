// Screen files on disk: listing them, and finding a node from the id path the Player reports.
// No Electron in here, so it can be tested with plain node.

const fs = require('node:fs');
const path = require('node:path');

/** All screen files of all products: [{ product, screen, state, mode, title, flow, tags, note, figma, status, file }], sorted. */
function listScreens(designSystemDir) {
  const out = [];
  const products = path.join(designSystemDir, 'products');
  if (!fs.existsSync(products)) return out;
  for (const product of fs.readdirSync(products).sort()) {
    const root = path.join(products, product, 'screens');
    if (!fs.existsSync(root)) continue;
    const walk = dir => {
      for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
        const full = path.join(dir, entry.name);
        if (entry.isDirectory()) walk(full);
        else if (entry.name.endsWith('.json')) {
          let header = {};
          try { header = JSON.parse(fs.readFileSync(full, 'utf8')); } catch { /* listed anyway; the validator reports it */ }
          out.push({
            product,
            screen: header.screen || path.relative(root, full).replace(/\.json$/, ''),
            state: header.state || '',
            mode: header.mode || '',
            title: typeof header.title === 'string' ? header.title : '',
            flow: typeof header.flow === 'string' ? header.flow : '',
            tags: Array.isArray(header.tags) ? header.tags.filter(t => typeof t === 'string') : [],
            note: (header.source && typeof header.source.note === 'string') ? header.source.note : '',
            figma: (header.source && typeof header.source.figma === 'string') ? header.source.figma : '',
            status: (header.source && typeof header.source.status === 'string') ? header.source.status : '',
            file: full,
          });
        }
      }
    };
    walk(root);
  }
  return out.sort((a, b) => (a.product + a.screen + a.state).localeCompare(b.product + b.screen + b.state));
}

/**
 * The Player names every frame by an id path such as "sheet/first/row/lead/avatar" or "list/item#2/title".
 * A segment is a child's id or a slot's name; "#n" marks the nth copy of a repeated node.
 * Returns the node object from the screen file, or null.
 */
function findNode(screen, idPath) {
  let nodes = screen.body || [];
  let node = null;
  for (const raw of idPath.split('/')) {
    const id = raw.replace(/#\d+$/, '');
    const next = nodes.find(n => n && n.id === id);
    if (next) {
      node = next;
      nodes = next.children || [];
      continue;
    }
    // Not a child: a slot of the current node.
    if (node && node.slots && Array.isArray(node.slots[id])) {
      nodes = node.slots[id];
      continue;
    }
    return null;
  }
  return node;
}

module.exports = { listScreens, findNode };
