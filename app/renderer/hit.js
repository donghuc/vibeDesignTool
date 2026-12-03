// The same rules as app/core/hittest.js and app/core/screens.js, for the window (no require here).
// Keep the two in step; app/test/core.test.js checks the core versions.

function hitTest(frames, x, y) {
  let best = null;
  for (const [id, f] of Object.entries(frames)) {
    if (!(f.width > 0 && f.height > 0)) continue;
    if (x < f.x || y < f.y || x > f.x + f.width || y > f.y + f.height) continue;
    const area = f.width * f.height;
    const depth = id.split('/').length;
    if (!best || area < best.area - 0.01 || (Math.abs(area - best.area) <= 0.01 && depth > best.depth)) best = { id, area, depth };
  }
  return best ? best.id : null;
}

function ancestors(frames, id) {
  const parts = id.split('/');
  const out = [];
  for (let i = 1; i <= parts.length; i++) {
    const candidate = parts.slice(0, i).join('/');
    if (frames[candidate]) out.push(candidate);
  }
  return out;
}

function findNode(screen, idPath) {
  let nodes = (screen && screen.body) || [];
  let node = null;
  for (const raw of idPath.split('/')) {
    const id = raw.replace(/#\d+$/, '');
    const next = nodes.find(n => n && n.id === id);
    if (next) { node = next; nodes = next.children || []; continue; }
    if (node && node.slots && Array.isArray(node.slots[id])) { nodes = node.slots[id]; continue; }
    return null;
  }
  return node;
}

// The same rule as app/core/flows.js: every node of a screen that emits an event.
function emitters(screen) {
  const out = [];
  const walk = (nodes, prefix) => {
    for (const node of nodes || []) {
      if (!node || typeof node !== 'object' || !node.id) continue;
      const id = prefix ? prefix + '/' + node.id : node.id;
      if (node.each) continue;
      for (const [trigger, action] of Object.entries(node.on || {})) {
        if (action && typeof action.emit === 'string') out.push({ id, trigger, event: action.emit });
      }
      walk(node.children, id);
      for (const [slot, content] of Object.entries(node.slots || {})) walk(content, id + '/' + slot);
    }
  };
  walk(screen && screen.body, '');
  return out;
}
