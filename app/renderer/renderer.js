// The window: screen list, canvas with hover and selection, inspector, checks.

const POINT_WIDTH = 393; // the simulator screen in points; the screenshot is 3 pixels per point
const NOT_PROPS = new Set(['id', 'use', 'children', 'slots']);

const el = id => document.getElementById(id);
const state = { screens: [], file: null, screen: null, frames: {}, issues: [], selected: null };

function text(tag, value, className) {
  const node = document.createElement(tag);
  node.textContent = value;
  if (className) node.className = className;
  return node;
}

// ---------- screen list

async function loadScreens() {
  state.screens = await window.vdt.listScreens();
  const list = el('screen-list');
  list.replaceChildren();
  let product = null;
  for (const s of state.screens) {
    if (s.product !== product) {
      product = s.product;
      list.append(text('li', product, 'group'));
    }
    const item = document.createElement('li');
    item.className = 'screen';
    item.dataset.file = s.file;
    item.append(text('span', s.screen, 'name'), text('span', s.state, 'state'));
    item.addEventListener('click', () => openScreen(s.file));
    list.append(item);
  }
  if (state.screens.length && !state.file) openScreen(state.screens[0].file);
}

function openScreen(file) {
  state.file = file;
  state.selected = null;
  for (const item of document.querySelectorAll('#screen-list .screen')) item.classList.toggle('current', item.dataset.file === file);
  el('status').textContent = 'Rendering...';
  window.vdt.openScreen(file);
}

// ---------- canvas

function scale() {
  return el('shot').clientWidth / POINT_WIDTH;
}

function place(box, frame) {
  const k = scale();
  // Frames can reach outside the screen (a map picture, a sheet below the fold): show the visible part.
  const shot = el('shot');
  const left = Math.max(0, frame.x * k);
  const top = Math.max(0, frame.y * k);
  const right = Math.min(shot.clientWidth, (frame.x + frame.width) * k);
  const bottom = Math.min(shot.clientHeight, (frame.y + frame.height) * k);
  if (right <= left || bottom <= top) { box.hidden = true; return; }
  box.style.left = left + 'px';
  box.style.top = top + 'px';
  box.style.width = (right - left) + 'px';
  box.style.height = (bottom - top) + 'px';
  box.hidden = false;
}

function pointFromEvent(event) {
  const rect = el('shot').getBoundingClientRect();
  const k = scale();
  return { x: (event.clientX - rect.left) / k, y: (event.clientY - rect.top) / k };
}

el('device').addEventListener('mousemove', event => {
  const p = pointFromEvent(event);
  const id = hitTest(state.frames, p.x, p.y);
  if (id && id !== state.selected) place(el('hover'), state.frames[id]);
  else el('hover').hidden = true;
});
el('device').addEventListener('mouseleave', () => { el('hover').hidden = true; });
el('device').addEventListener('click', event => {
  const p = pointFromEvent(event);
  select(hitTest(state.frames, p.x, p.y));
});
window.addEventListener('resize', () => select(state.selected));

// ---------- inspector

function select(id) {
  state.selected = id && state.frames[id] ? id : null;
  el('hover').hidden = true;
  const crumbs = el('crumbs');
  const nodeBox = el('node');
  crumbs.replaceChildren();
  nodeBox.replaceChildren();
  if (!state.selected) {
    el('selected').hidden = true;
    nodeBox.append(text('p', 'Click a component on the canvas.', 'quiet'));
    showIssues();
    return;
  }
  const frame = state.frames[state.selected];
  const node = findNode(state.screen, state.selected);
  place(el('selected'), frame);
  el('selected-tag').textContent = node ? node.use : state.selected.split('/').pop();

  for (const ancestor of ancestors(state.frames, state.selected)) {
    const crumb = text('button', ancestor.split('/').pop(), ancestor === state.selected ? 'crumb current' : 'crumb');
    crumb.addEventListener('click', () => select(ancestor));
    crumbs.append(crumb);
  }

  nodeBox.append(text('h3', node ? node.use : 'Not in the screen file'));
  const table = document.createElement('table');
  const row = (key, value, className) => {
    const tr = document.createElement('tr');
    if (className) tr.className = className;
    tr.append(text('th', key), text('td', value));
    table.append(tr);
  };
  row('frame', `${round(frame.x)}, ${round(frame.y)}  ·  ${round(frame.width)} × ${round(frame.height)}`);
  if (node) {
    for (const [key, value] of Object.entries(node)) {
      if (NOT_PROPS.has(key)) continue;
      if (key === 'overrides') {
        for (const [name, v] of Object.entries(value || {})) row(name, show(v), 'override');
      } else if (key === 'on') {
        for (const [event, action] of Object.entries(value || {})) row('on ' + event, show(action));
      } else {
        row(key, show(value), isLiteral(key, value) ? 'literal' : '');
      }
    }
  }
  nodeBox.append(table);
  showIssues();
}

function round(n) { return Math.round(n * 10) / 10; }
function show(value) { return typeof value === 'string' ? value : JSON.stringify(value); }
function isLiteral(key, value) {
  return typeof value === 'string' && /^#[0-9a-fA-F]{6}$/.test(value);
}

// ---------- checks

function issueNode(issue) {
  // "sheet/first/status/weather/icon.size" -> "sheet/first/status/weather/icon"
  const lastSlash = issue.path.lastIndexOf('/');
  const dot = issue.path.indexOf('.', lastSlash + 1);
  return dot === -1 ? issue.path : issue.path.slice(0, dot);
}

function showIssues() {
  const list = el('issues');
  list.replaceChildren();
  const mine = state.selected
    ? state.issues.filter(i => issueNode(i) === state.selected || issueNode(i).startsWith(state.selected + '/'))
    : state.issues;
  if (!mine.length) {
    list.append(text('li', state.selected ? 'Nothing for this component.' : 'No errors or warnings.', 'quiet'));
    return;
  }
  for (const issue of mine) {
    const item = document.createElement('li');
    item.className = issue.level;
    item.append(text('span', issue.path || '(file)', 'path'), text('span', issue.message, 'message'));
    const target = issueNode(issue);
    if (state.frames[target]) item.addEventListener('click', () => select(target));
    list.append(item);
  }
}

// ---------- results from the Player

window.vdt.onRendered(result => {
  if (result.file !== state.file) return;
  state.screen = result.screen;
  state.frames = result.frames || {};
  state.issues = (result.validation && result.validation.issues) || [];
  const status = el('status');
  if (result.ok) {
    const shot = el('shot');
    shot.onload = () => select(state.selected);
    shot.src = 'file://' + encodeURI(result.image).replace(/#/g, '%23') + '?t=' + Date.now();
    el('device').classList.add('ready');
    el('empty').hidden = true;
    const v = result.validation || {};
    status.textContent = `${result.ms} ms  ·  ${v.errors || 0} errors  ·  ${v.warnings || 0} warnings` + (v.ran === false ? '  ·  validator did not run' : '');
    status.className = v.errors ? 'bad' : '';
  } else {
    status.textContent = result.readProblem ? 'The screen file is not valid JSON: ' + result.readProblem : result.message;
    status.className = 'bad';
    showIssues();
  }
});

select(null);
loadScreens();
