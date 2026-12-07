// Flows: where a tap leads. A screen only emits named events ("on": { "tap": { "emit": "openMember" } });
// the project's flow file says which screen each event leads to. See docs/formats.md, section 4.
//
//   <project>/flows/main.json
//   { "schema": 1, "flow": "main", "product": "kinsense", "start": "home/map-view@caregiver.default",
//     "links": [ { "from": "<screen>@<state>", "on": "<event>", "to": "<screen>@<state>", "transition": "push" } ] }

const fs = require('node:fs');
const path = require('node:path');

const flowFile = project => path.join(project.dir, 'flows', 'main.json');
const screenKey = screen => `${screen.screen}@${screen.state}`;

function readFlow(project) {
  try {
    const data = JSON.parse(fs.readFileSync(flowFile(project), 'utf8'));
    return { start: data.start || null, links: Array.isArray(data.links) ? data.links.filter(l => l && l.from && l.on && l.to) : [] };
  } catch {
    return { start: null, links: [] };
  }
}

function writeFlow(project, flow) {
  const file = flowFile(project);
  const before = fs.existsSync(file) ? fs.readFileSync(file, 'utf8') : null;
  fs.mkdirSync(path.dirname(file), { recursive: true });
  const data = { schema: 1, flow: 'main', product: project.product, start: flow.start, links: flow.links };
  fs.writeFileSync(file, JSON.stringify(data, null, 2) + '\n');
  return { file, before };
}

/** Sets, changes or (with `to` null) removes where an event of a screen leads. Returns { file, before } for undo. */
function setLink(project, from, on, to) {
  const flow = readFlow(project);
  const links = flow.links.filter(l => !(l.from === from && l.on === on));
  if (to) links.push({ from, on, to, transition: 'push' });
  return writeFlow(project, { start: flow.start, links });
}

/**
 * A screen that goes on by itself: a link whose event is "after:<seconds>" (docs/formats.md,
 * section 4). One per screen; `to` null or no seconds removes it. Returns { file, before } for undo.
 */
const isTimed = link => typeof link.on === 'string' && link.on.startsWith('after:');
const secondsOf = link => Number(link.on.slice('after:'.length));
function setTimed(project, from, seconds, to) {
  const flow = readFlow(project);
  const links = flow.links.filter(l => !(l.from === from && isTimed(l)));
  const s = Number(seconds);
  if (to && Number.isFinite(s) && s > 0) links.push({ from, on: `after:${s}`, to, transition: 'push' });
  return writeFlow(project, { start: flow.start, links });
}

function setStart(project, key) {
  const flow = readFlow(project);
  return writeFlow(project, { start: key, links: flow.links });
}

/**
 * Every node of a screen that emits an event: [{ id, trigger, event }], where `id` is the id
 * path the Player uses for the node's frame. Repeated nodes ("each") are skipped for now.
 */
function emitters(screen) {
  const out = [];
  const walk = (nodes, prefix) => {
    for (const node of nodes || []) {
      if (!node || typeof node !== 'object' || !node.id) continue;
      const id = prefix ? `${prefix}/${node.id}` : node.id;
      if (node.each) continue;
      for (const [trigger, action] of Object.entries(node.on || {})) {
        if (action && typeof action.emit === 'string') out.push({ id, trigger, event: action.emit });
      }
      walk(node.children, id);
      for (const [slot, content] of Object.entries(node.slots || {})) walk(content, `${id}/${slot}`);
    }
  };
  walk(screen && screen.body, '');
  return out;
}

/**
 * What a designer would call a node: its own text if it has one, else the first text found
 * inside it, else its id. Placeholders are filled from the screen's sample data.
 */
function nodeLabel(screen, node) {
  const fill = value => String(value).replace(/\{([^{}]+)\}/g, (whole, key) => {
    let v = screen && screen.data;
    for (const part of key.split('.')) v = v === null || typeof v !== 'object' ? undefined : (Array.isArray(v) ? v[Number(part)] : v[part]);
    return v === undefined || typeof v === 'object' ? whole : String(v);
  });
  const own = n => ['label', 'title', 'text', 'value'].map(k => n[k]).find(v => typeof v === 'string' && v);
  const search = n => {
    if (!n || typeof n !== 'object') return null;
    const found = own(n);
    if (found) return found;
    for (const child of [...(n.children || []), ...Object.values(n.slots || {}).flat()]) {
      const inner = search(child);
      if (inner) return inner;
    }
    return null;
  };
  const text = search(node);
  return text ? fill(text) : (node && node.id) || '';
}

module.exports = { flowFile, screenKey, readFlow, setLink, setTimed, isTimed, secondsOf, setStart, emitters, nodeLabel };
