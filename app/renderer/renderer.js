// The window: a canvas of frames (one per screen file), selection, and the selection pane.
// By default the pane speaks in design terms. Differences from Figma and the library, and the
// raw view of the file, are behind the two toggles in the bottom bar.

const POINT_WIDTH = 393;   // the simulator screen in points
const POINT_HEIGHT = 852;
const NEW_PROJECT = '__new__';
const ZOOMS = [0.25, 0.4, 0.5, 0.6, 0.75, 1, 1.5, 2];
const RAW_SKIP = new Set(['id', 'use', 'children', 'slots']);

const el = id => document.getElementById(id);
const state = {
  frames: [],            // { file, product, title, state, image, frames, screen, issues, ok, message, ms }
  components: {},        // product -> name -> manifest entry
  project: null,         // { slug, name, product }
  library: [],           // screens of the product's library that can be pulled in
  flow: { start: null, links: [] },   // where each screen's events lead
  play: null,            // { file, history: [file] } while the prototype is being played
  adding: false,         // the library list in the last frame is open
  selected: null,        // { file, id }
  focusFile: null,       // the frame last clicked; the agent works on it when nothing is selected
  busy: false,
  refs: [],              // pictures attached to the message being written: { kind: 'image', path, name }
  zoom: 'fit',
  showDiff: false,
  debug: false,
};

function make(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
}

function words(name) {
  // "leadIcon" -> "Lead icon", "ListItem" -> "List item", "White-Primary" stays
  const spaced = name.replace(/([a-z])([A-Z])/g, '$1 $2').toLowerCase();
  return spaced.charAt(0).toUpperCase() + spaced.slice(1);
}

function frameOf(file) { return state.frames.find(f => f.file === file); }
function frameByKey(key) { return state.frames.find(f => f.key === key); }
// A screen that goes on by itself: its link whose event is "after:<seconds>".
function timedFor(frame) {
  const link = state.flow.links.find(l => l.from === frame.key && String(l.on).startsWith('after:') && frameByKey(l.to));
  return link ? { to: link.to, seconds: Number(link.on.slice(6)) } : null;
}
function linkFor(frame, event) { return state.flow.links.find(l => l.from === frame.key && l.on === event && frameByKey(l.to)); }
function frameLabel(frame) { return frame.title + ' · ' + frame.state; }

function shown(screen, value) {
  if (typeof value !== 'string' || !screen) return value;
  return value.replace(/\{([^{}]+)\}/g, (whole, key) => {
    let v = screen.data;
    for (const part of key.split('.')) v = v === null || typeof v !== 'object' ? undefined : (Array.isArray(v) ? v[Number(part)] : v[part]);
    return v === undefined || typeof v === 'object' ? whole : String(v);
  });
}

function editable(screen, value) {
  if (typeof value !== 'string') return true;
  const whole = value.match(/^\{([^{}]+)\}$/);
  if (whole) return !whole[1].startsWith('item.');
  return !value.includes('{');
}

// ---------- canvas

function scaleNow() {
  if (state.zoom !== 'fit') return state.zoom;
  const room = el('stage').clientHeight - 96;
  return Math.max(0.3, Math.min(1, room / POINT_HEIGHT));
}

function drawCanvas() {
  const stage = el('stage');
  const k = scaleNow();
  stage.replaceChildren();
  for (const frame of state.frames) {
    const figure = make('figure', 'frame');
    const caption = make('figcaption');
    const options = state.frames.filter(f => f.variantOf === frame.key);
    if (frame.variantOf) {
      // An option: an alternative to another frame, to compare and keep or drop.
      figure.classList.add('option');
      const number = state.frames.filter(f => f.variantOf === frame.variantOf).indexOf(frame) + 1;
      caption.append(make('span', 'title', 'Option ' + number), make('span', 'state', frame.note));
      const keep = make('button', 'keep', 'Keep');
      keep.addEventListener('click', async event => {
        event.stopPropagation();
        const result = await window.vdt.keepOption(frame.file);
        if (result.ok) el('undo').disabled = result.undoCount === 0;
        else { el('status').textContent = result.problem; el('status').className = 'bad'; }
      });
      caption.append(keep);
    } else {
      caption.append(make('span', 'title', frame.title), make('span', 'state', frame.state));
      if (state.flow.start === frame.key) caption.append(make('span', 'badge', 'Start'));
      const timed = timedFor(frame);
      if (timed) caption.append(make('span', 'badge', `Goes on after ${timed.seconds} s`));
      if (options.length) {
        const drop = make('button', 'link', 'Discard options');
        drop.addEventListener('click', async event => {
          event.stopPropagation();
          const result = await window.vdt.discardOptions(frame.key);
          if (result.ok) el('undo').disabled = result.undoCount === 0;
        });
        caption.append(drop);
      }
    }
    // Clicking the name selects the whole screen: the next message is about this screen.
    const wholeScreen = state.selected && state.selected.file === frame.file && !state.selected.id;
    caption.addEventListener('click', () => select(wholeScreen ? null : { file: frame.file, id: null }));
    if (wholeScreen) caption.classList.add('picked');
    caption.title = frame.variantOf ? 'Select this option' : 'Click to select this screen. Drag to move it.';
    figure.append(caption);
    // Dragging a screen by its name onto another screen puts it before or after that one.
    if (!frame.variantOf) {
      caption.draggable = true;
      caption.addEventListener('dragstart', event => {
        state.dragFile = frame.file;
        event.dataTransfer.effectAllowed = 'move';
        event.dataTransfer.setData('text/plain', frame.title);
        figure.classList.add('dragging');
      });
      caption.addEventListener('dragend', () => {
        state.dragFile = null;
        for (const node of document.querySelectorAll('.frame.drop-before, .frame.drop-after, .frame.dragging')) node.classList.remove('drop-before', 'drop-after', 'dragging');
      });
      const side = event => {
        const rect = figure.getBoundingClientRect();
        return event.clientX > rect.left + rect.width / 2;
      };
      figure.addEventListener('dragover', event => {
        if (!state.dragFile || state.dragFile === frame.file) return;
        event.preventDefault();
        const after = side(event);
        figure.classList.toggle('drop-after', after);
        figure.classList.toggle('drop-before', !after);
      });
      figure.addEventListener('dragleave', () => figure.classList.remove('drop-before', 'drop-after'));
      figure.addEventListener('drop', async event => {
        if (!state.dragFile || state.dragFile === frame.file) return;
        event.preventDefault();
        const file = state.dragFile;
        state.dragFile = null;
        await window.vdt.moveScreen({ file, target: frame.file, after: side(event) });
      });
    }

    const device = make('div', 'device');
    device.style.width = POINT_WIDTH * k + 'px';
    caption.style.width = POINT_WIDTH * k + 'px';
    const tall = frame.height || POINT_HEIGHT;
    device.style.height = tall * k + 'px';
    device.style.borderRadius = 30 * k + 'px';
    if (frame.image && frame.slices && frame.slices.length > 1) {
      // A screen longer than the display: pictures taken further down, one under the other.
      for (const slice of frame.slices) {
        const part = make('div', 'slice');
        part.style.top = slice.from * k + 'px';
        part.style.height = (slice.to - slice.from) * k + 'px';
        const img = make('img');
        img.src = slice.image;
        img.alt = slice.from ? '' : frame.title + ', ' + frame.state;
        img.draggable = false;
        img.style.height = POINT_HEIGHT * k + 'px';
        img.style.top = -slice.srcY * k + 'px';
        part.append(img);
        device.append(part);
      }
      const fold = make('div', 'fold');
      fold.style.top = POINT_HEIGHT * k + 'px';
      fold.append(make('span', '', 'Bottom of the display'));
      device.append(fold);
    } else if (frame.image) {
      const img = make('img');
      img.src = frame.image;
      img.alt = frame.title + ', ' + frame.state;
      img.draggable = false;
      device.append(img);
    } else {
      device.append(make('p', 'waiting', frame.message || 'Rendering…'));
      if (frame.message) device.classList.add('failed');
    }
    const hover = make('div', 'outline hover');
    hover.hidden = true;
    device.append(hover);
    if (wholeScreen) device.classList.add('active');

    if (state.showDiff) {
      for (const id of new Set(frame.issues.map(issueNode))) {
        const f = frame.frames[id];
        if (!f) continue;
        const dot = make('span', 'dot');
        dot.style.left = Math.max(2, Math.min(POINT_WIDTH - 12, f.x + 4)) * k + 'px';
        dot.style.top = Math.max(2, Math.min(tall - 12, f.y + 4)) * k + 'px';
        device.append(dot);
      }
    }
    if (state.selected && state.selected.file === frame.file && frame.frames[state.selected.id]) {
      const box = make('div', 'outline selected');
      placeBox(box, frame.frames[state.selected.id], k, tall);
      box.append(make('span', 'tag', componentLabel(frame, state.selected.id)));
      device.append(box);
      device.classList.add('active');
    }

    const point = event => {
      const rect = device.getBoundingClientRect();
      return { x: (event.clientX - rect.left) / k, y: (event.clientY - rect.top) / k };
    };
    device.addEventListener('mousemove', event => {
      const p = point(event);
      const id = hitTest(frame.frames, p.x, p.y);
      const isSelected = state.selected && state.selected.file === frame.file && state.selected.id === id;
      if (id && !isSelected) { placeBox(hover, frame.frames[id], k, tall); hover.hidden = false; } else hover.hidden = true;
    });
    device.addEventListener('mouseleave', () => { hover.hidden = true; });
    device.addEventListener('click', event => {
      const p = point(event);
      const id = hitTest(frame.frames, p.x, p.y);
      select(id ? { file: frame.file, id } : null);
    });
    frame.element = device;
    figure.append(device);
    stage.append(figure);
  }
  if (state.project) stage.append(addFrame(k));
  el('count').textContent = state.frames.length + (state.frames.length === 1 ? ' frame' : ' frames');
  el('zoom').textContent = Math.round(k * 100) + '%';
  drawArrows(k);
}

// One arrow per link: from the component that sends the event to the frame it leads to.
function drawArrows(k) {
  const stage = el('stage');
  const NS = 'http://www.w3.org/2000/svg';
  const svg = document.createElementNS(NS, 'svg');
  svg.setAttribute('class', 'arrows');
  svg.setAttribute('width', stage.scrollWidth);
  svg.setAttribute('height', stage.scrollHeight);
  const origin = stage.getBoundingClientRect();
  const at = rect => ({ x: rect.left - origin.left + stage.scrollLeft, y: rect.top - origin.top + stage.scrollTop });
  for (const link of state.flow.links) {
    const from = frameByKey(link.from);
    const to = frameByKey(link.to);
    if (!from || !to || !from.element || !to.element) continue;
    // A timed link has no component to start from: its arrow leaves from the top of the screen.
    const isTimed = String(link.on).startsWith('after:');
    const source = isTimed
      ? { f: { x: 0, y: 40, width: POINT_WIDTH, height: 40 } }
      : emitters(from.screen).map(e => ({ ...e, f: from.frames[e.id] })).find(e => e.event === link.on && e.f);
    if (!source) continue;
    const a = at(from.element.getBoundingClientRect());
    const b = at(to.element.getBoundingClientRect());
    const f = source.f;
    const right = b.x >= a.x;
    const cx = Math.max(0, Math.min(POINT_WIDTH, f.x + f.width / 2));
    const cy = Math.max(0, Math.min(POINT_HEIGHT, f.y + f.height / 2));
    const x1 = a.x + (right ? Math.min(POINT_WIDTH, f.x + f.width) : Math.max(0, f.x)) * k;
    const y1 = a.y + cy * k;
    const x2 = right ? b.x - 6 : b.x + POINT_WIDTH * k + 6;
    const y2 = b.y + Math.min(POINT_HEIGHT * k - 40, Math.max(40, cy * k));
    const bend = Math.max(40, Math.abs(x2 - x1) / 2) * (right ? 1 : -1);
    const path = document.createElementNS(NS, 'path');
    if (isTimed) path.setAttribute('class', 'timed');
    path.setAttribute('d', `M ${x1} ${y1} C ${x1 + bend} ${y1}, ${x2 - bend} ${y2}, ${x2} ${y2}`);
    const dot = document.createElementNS(NS, 'circle');
    dot.setAttribute('cx', a.x + cx * k);
    dot.setAttribute('cy', y1);
    dot.setAttribute('r', 4);
    const head = document.createElementNS(NS, 'path');
    const s = right ? -1 : 1;
    head.setAttribute('d', `M ${x2} ${y2} l ${8 * s} -5 l 0 10 z`);
    head.setAttribute('class', 'head');
    svg.append(path, dot, head);
  }
  stage.append(svg);
}

// The last slot on the canvas: bring in a screen from the product's library.
function addFrame(k) {
  const figure = make('figure', 'frame');
  figure.append(make('figcaption', '', '\u00a0'));
  const slot = make('div', 'device add');
  slot.style.width = POINT_WIDTH * k + 'px';
  slot.style.height = POINT_HEIGHT * k + 'px';
  slot.style.borderRadius = 30 * k + 'px';
  const open = make('button', 'add-open');
  open.append(make('span', 'plus', '+'));
  // At a small zoom there is only room for the plus.
  if (k >= 0.5) open.append(make('span', '', 'Add a screen'), make('span', 'quiet', 'From the ' + words(state.project.product) + ' library'));
  open.title = 'Add a screen from the library';
  open.addEventListener('click', openPicker);
  slot.append(open);
  figure.append(slot);
  return figure;
}

// ---------- the library picker: a window over the canvas, with a search box

function openPicker() {
  el('picker').hidden = false;
  el('picker-title').textContent = words(state.project.product) + ' library';
  el('picker-search').value = '';
  drawPicker();
  el('picker-search').focus();
}
function closePicker() { el('picker').hidden = true; }
/** Areas folded in the picker. */
const foldedAreas = new Set();
function drawPicker() {
  const list = el('picker-list');
  list.replaceChildren();
  const terms = el('picker-search').value.toLowerCase().split(/\s+/).filter(Boolean);
  const label = item => item.screen.split('/').map(words).join(' / ');
  const matches = state.library.filter(item => {
    const text = (label(item) + ' ' + item.screen + ' ' + item.state).toLowerCase();
    return terms.every(term => text.includes(term));
  });
  el('picker-count').textContent = matches.length === state.library.length
    ? `${matches.length} screens`
    : `${matches.length} of ${state.library.length} screens`;
  if (!matches.length) { list.append(make('p', 'quiet', state.library.length ? 'No screen matches.' : 'The library has no screens yet.')); return; }
  // Grouped by area, the first part of a screen's name.
  const areas = new Map();
  for (const item of matches) {
    const area = item.screen.split('/')[0];
    if (!areas.has(area)) areas.set(area, []);
    areas.get(area).push(item);
  }
  // A group can be folded by a click on its heading; folded groups are remembered while the app
  // is open. While searching every group with a match is shown open.
  let first = true;
  for (const [area, items] of areas) {
    const folded = !terms.length && foldedAreas.has(area);
    const heading = make('button', 'picker-group');
    heading.setAttribute('aria-expanded', String(!folded));
    heading.append(make('span', 'chevron', folded ? '▸' : '▾'), make('span', 'name', words(area)), make('span', 'count', String(items.length)));
    heading.addEventListener('click', () => {
      if (terms.length) return;
      if (foldedAreas.has(area)) foldedAreas.delete(area); else foldedAreas.add(area);
      drawPicker();
    });
    list.append(heading);
    if (folded) continue;
    for (const item of items) {
      const row = make('button', 'picker-row');
      const name = item.screen.split('/').slice(1).map(words).join(' / ') || words(item.screen);
      row.append(make('span', 'title', name), make('span', 'state', item.state));
      if (first) { row.classList.add('first'); first = false; }
      row.addEventListener('click', () => pickScreen(item));
      list.append(row);
    }
  }
}
async function pickScreen(item) {
  const result = await window.vdt.pullScreen(item.file);
  if (!result.ok) { el('picker-count').textContent = result.problem; return; }
  el('undo').disabled = result.undoCount === 0;
  closePicker();
}
el('picker-search').addEventListener('input', drawPicker);
el('picker-search').addEventListener('keydown', event => {
  // Enter adds the first match.
  if (event.key === 'Enter') { const first = el('picker-list').querySelector('.picker-row'); if (first) first.click(); }
});
el('picker-close').addEventListener('click', closePicker);
el('picker').addEventListener('click', event => { if (event.target === el('picker')) closePicker(); });

function placeBox(box, f, k, maxHeight = POINT_HEIGHT) {
  // Frames can reach outside the screen (a map picture, a sheet below the fold): show the visible part.
  const left = Math.max(0, f.x), top = Math.max(0, f.y);
  const right = Math.min(POINT_WIDTH, f.x + f.width), bottom = Math.min(maxHeight, f.y + f.height);
  box.style.left = left * k + 'px';
  box.style.top = top * k + 'px';
  box.style.width = Math.max(0, right - left) * k + 'px';
  box.style.height = Math.max(0, bottom - top) * k + 'px';
}

// ---------- selection

function componentLabel(frame, id) {
  const node = findNode(frame.screen, id);
  return node ? words(node.use) : id.split('/').pop();
}

function selectionHint(frame, node) {
  for (const key of ['label', 'title', 'text', 'value', 'initials']) {
    if (typeof node[key] === 'string' && node[key]) return String(shown(frame.screen, node[key])).slice(0, 28);
  }
  return node.id;
}

function select(selection) {
  state.selected = selection;
  if (selection) state.focusFile = selection.file;
  drawCanvas();
  drawChip();
  drawSide();
}

function drawChip() {
  const chip = el('chip');
  const frame = state.selected && frameOf(state.selected.file);
  const node = frame && state.selected.id && findNode(frame.screen, state.selected.id);
  if (frame && !state.selected.id) { el('chip-text').textContent = 'Screen · ' + frameLabel(frame); chip.hidden = false; return; }
  if (!node) { chip.hidden = true; return; }
  el('chip-text').textContent = words(node.use) + ' · ' + selectionHint(frame, node);
  chip.hidden = false;
}

// Takes a screen (and its options) out of the project. Undo restores it.
async function removeScreen(frame) {
  const result = await window.vdt.removeScreen(frame.file);
  const status = el('status');
  if (!result.ok) { status.textContent = result.problem; status.className = 'bad'; return; }
  el('undo').disabled = result.undoCount === 0;
  status.textContent = `Removed ${frame.title} · ${frame.state}` + (result.removed > 1 ? ` and its ${result.removed - 1} ${result.removed === 2 ? 'option' : 'options'}` : '') + '. Undo brings it back.';
  status.className = '';
  select(null);
}

// ---------- selection pane

function sourceLine(entry) {
  if (!entry) return 'Not a known component';
  if (entry.primitive) return 'Basic element';
  if (entry.source === 'headless') return 'From the Headless library';
  return 'A ' + words(entry.source) + ' component';
}

function drawSide() {
  const side = el('side');
  side.replaceChildren();
  const frame = state.selected && frameOf(state.selected.file);
  const node = frame && state.selected.id && findNode(frame.screen, state.selected.id);
  if (frame && !state.selected.id) {
    // The whole screen is selected.
    const head = make('div', 'head');
    head.append(make('h2', '', 'Screen'), make('span', 'quiet', frame.variantOf ? 'An option' : 'In this project'));
    side.append(head);
    side.append(make('p', '', frame.title));
    side.append(make('p', 'quiet', frame.variantOf ? frame.note : frame.state));
    if (frame.height > POINT_HEIGHT) side.append(make('p', 'quiet', `${Math.round(frame.height)} pt long; the display shows the first ${POINT_HEIGHT}.`));
    side.append(make('p', 'quiet', 'Your next message is about this screen.'));
    if (!frame.variantOf) drawTimed(side, frame);
    const remove = make('button', 'ghost danger', frame.variantOf ? 'Remove this option' : 'Remove screen');
    remove.addEventListener('click', () => removeScreen(frame));
    side.append(remove);
    side.append(make('p', 'quiet', 'Or press Delete. Undo brings it back.'));
    if (state.showDiff) drawDifferences(side, null);
    return;
  }
  if (!frame || !node) {
    side.append(make('p', 'quiet', 'Nothing selected.'));
    if (state.showDiff) drawDifferences(side, null);
    return;
  }
  const entry = (state.components[frame.product] || {})[node.use];

  const head = make('div', 'head');
  head.append(make('h2', '', words(node.use)), make('span', 'quiet', sourceLine(entry)));
  side.append(head);

  const crumbs = make('nav', 'crumbs');
  for (const ancestor of ancestors(frame.frames, state.selected.id)) {
    const crumb = make('button', ancestor === state.selected.id ? 'crumb current' : 'crumb', componentLabel(frame, ancestor));
    crumb.addEventListener('click', () => select({ file: frame.file, id: ancestor }));
    crumbs.append(crumb);
  }
  if (crumbs.children.length > 1) side.append(crumbs);

  const fields = make('div', 'fields');
  for (const [name, def] of Object.entries((entry && entry.props) || {})) {
    const field = fieldFor(frame, node, name, def);
    if (field) fields.append(field);
  }
  if (fields.children.length) side.append(fields);
  else side.append(make('p', 'quiet', 'Nothing to edit directly here. Ask for the change in chat.'));

  drawLinks(side, frame, node);
  if (state.showDiff) drawDifferences(side, state.selected.id);
  if (state.debug) drawRaw(side, frame, node);
}

// A screen that goes on by itself after a while (a preview, a loading box, a success screen).
function drawTimed(side, frame) {
  const timed = timedFor(frame);
  const box = make('div', 'fields links');
  const label = make('label', 'field');
  label.append(make('span', 'name', 'By itself, go to'));
  const select = make('select');
  const none = make('option', '', 'Nowhere (waits for a tap)');
  none.value = '';
  select.append(none);
  for (const other of state.frames) {
    if (other.file === frame.file || other.variantOf) continue;
    const option = make('option', '', frameLabel(other));
    option.value = other.key;
    select.append(option);
  }
  select.value = timed ? timed.to : '';
  const after = make('label', 'field');
  after.append(make('span', 'name', 'After (seconds)'));
  const seconds = make('input');
  seconds.type = 'number';
  seconds.min = '0.1';
  seconds.step = '0.1';
  seconds.value = timed ? timed.seconds : 2;
  seconds.disabled = !select.value;
  const save = async () => {
    const result = await window.vdt.setTimed({ from: frame.key, seconds: Number(seconds.value) || 2, to: select.value || null });
    if (result.ok) el('undo').disabled = result.undoCount === 0;
  };
  select.addEventListener('change', save);
  seconds.addEventListener('change', save);
  seconds.addEventListener('keydown', event => { if (event.key === 'Enter') seconds.blur(); });
  label.append(select);
  after.append(seconds);
  box.append(label, after);
  side.append(box);
}

// Where a tap on the selected component leads. Only for components that already send an event.
function drawLinks(side, frame, node) {
  const sends = Object.entries(node.on || {}).filter(([, action]) => action && typeof action.emit === 'string');
  if (!sends.length) return;
  const box = make('div', 'fields links');
  for (const [trigger, action] of sends) {
    const label = make('label', 'field');
    label.append(make('span', 'name', trigger === 'tap' ? 'When tapped, go to' : words(trigger) + ': go to'));
    const select = make('select');
    const none = make('option', '', 'Nothing yet');
    none.value = '';
    select.append(none);
    for (const other of state.frames) {
      if (other.file === frame.file) continue;
      const option = make('option', '', frameLabel(other));
      option.value = other.key;
      select.append(option);
    }
    const link = linkFor(frame, action.emit);
    select.value = link ? link.to : '';
    select.addEventListener('change', async () => {
      const result = await window.vdt.setLink({ from: frame.key, on: action.emit, to: select.value || null });
      if (result.ok) el('undo').disabled = result.undoCount === 0;
    });
    label.append(select);
    box.append(label);
  }
  side.append(box);
}

function fieldFor(frame, node, name, def) {
  const value = node[name];
  const label = make('label', 'field');
  label.append(make('span', 'name', words(name)));
  const commit = v => edit(frame.file, state.selected.id, name, v);

  if (def.type === 'text') {
    if (value === undefined && !def.required) return null;
    const input = make('input');
    input.value = shown(frame.screen, value) || '';
    if (!editable(frame.screen, value)) { input.disabled = true; input.title = 'Edit this through chat for now.'; }
    input.addEventListener('change', () => commit(input.value));
    input.addEventListener('keydown', event => { if (event.key === 'Enter') input.blur(); });
    label.append(input);
    return label;
  }
  if (def.type === 'enum' && Array.isArray(def.values) && def.values.length > 1) {
    const select = make('select');
    for (const option of def.values) {
      const o = make('option', '', option);
      o.value = option;
      select.append(o);
    }
    select.value = value !== undefined ? value : (def.default !== undefined ? def.default : def.values[0]);
    select.addEventListener('change', () => commit(select.value));
    label.append(select);
    return label;
  }
  if (def.type === 'boolean') {
    label.classList.add('check');
    const box = make('input');
    box.type = 'checkbox';
    box.checked = value !== undefined ? value === true : def.default === true;
    box.addEventListener('change', () => commit(box.checked));
    label.prepend(box);
    return label;
  }
  if ((def.type === 'icon' || def.type === 'image') && value !== undefined) {
    label.append(make('span', 'readonly', String(shown(frame.screen, value))));
    return label;
  }
  return null;
}

async function edit(file, idPath, prop, value) {
  const result = await window.vdt.editNode({ file, idPath, prop, value });
  if (!result.ok) { el('status').textContent = result.problem; el('status').className = 'bad'; return; }
  el('undo').disabled = result.undoCount === 0;
}

// ---------- differences (off by default) and the raw view (debug)

function issueNode(issue) {
  // "sheet/first/status/weather/icon.size" -> "sheet/first/status/weather/icon"
  const lastSlash = issue.path.lastIndexOf('/');
  const dot = issue.path.indexOf('.', lastSlash + 1);
  return dot === -1 ? issue.path : issue.path.slice(0, dot);
}

function plain(issue) {
  const m = issue.message;
  if (/instance override/.test(m)) return 'Changed on this one instance; the library component is different.';
  if (/is a primitive/.test(m)) return 'Built from a basic element, not a design system component.';
  const colour = m.match(/literal colour (#\w+)/);
  if (colour) return 'Uses the fixed colour ' + colour[1] + ' instead of a token.';
  const literal = m.match(/^literal ([\d.]+)/);
  if (literal) return 'Uses the fixed size ' + literal[1] + ' instead of a token.';
  return m;
}

function drawDifferences(side, id) {
  const box = make('div', 'differences');
  box.append(make('h3', '', 'Differences'));
  const list = [];
  for (const frame of state.frames) {
    if (state.selected && frame.file !== state.selected.file) continue;
    for (const issue of frame.issues) {
      const target = issueNode(issue);
      if (id && target !== id && !target.startsWith(id + '/')) continue;
      list.push({ frame, issue, target });
    }
  }
  if (!list.length) box.append(make('p', 'quiet', id ? 'None for this selection.' : 'None.'));
  for (const { frame, issue, target } of list.slice(0, 40)) {
    const item = make('button', 'difference ' + issue.level);
    item.append(make('span', 'where', componentLabel(frame, target)), make('span', 'what', plain(issue)));
    if (frame.frames[target]) item.addEventListener('click', () => select({ file: frame.file, id: target }));
    box.append(item);
  }
  side.append(box);
}

function drawRaw(side, frame, node) {
  const box = make('div', 'raw');
  box.append(make('h3', '', 'Debug'));
  const table = make('table');
  const row = (key, value) => {
    const tr = make('tr');
    tr.append(make('th', '', key), make('td', '', typeof value === 'string' ? value : JSON.stringify(value)));
    table.append(tr);
  };
  const f = frame.frames[state.selected.id];
  const r = n => Math.round(n * 10) / 10;
  row('id', state.selected.id);
  row('frame', `${r(f.x)}, ${r(f.y)} · ${r(f.width)} × ${r(f.height)}`);
  for (const [key, value] of Object.entries(node)) if (!RAW_SKIP.has(key)) row(key, value);
  row('render', frame.ms + ' ms');
  box.append(table);
  side.append(box);
}

// ---------- wiring

function toggle(button, key) {
  button.addEventListener('click', () => {
    state[key] = !state[key];
    button.setAttribute('aria-pressed', String(state[key]));
    drawCanvas();
    drawSide();
  });
}
toggle(el('toggle-diff'), 'showDiff');
toggle(el('toggle-debug'), 'debug');

el('zoom-fit').addEventListener('click', () => { state.zoom = 'fit'; drawCanvas(); homeView(); });
function step(direction) {
  const now = scaleNow();
  const options = direction > 0 ? ZOOMS.filter(z => z > now + 0.001) : ZOOMS.filter(z => z < now - 0.001).reverse();
  if (options.length) { state.zoom = options[0]; drawCanvas(); }
}
el('zoom-in').addEventListener('click', () => step(1));
el('zoom-out').addEventListener('click', () => step(-1));

// The canvas has empty room on every side of the frames, so they can be dragged to the middle
// of the window or anywhere else. These are that room's left and top widths.
function stageRoom() {
  const first = el('stage').querySelector('.frame');
  return first ? { left: first.offsetLeft, top: first.offsetTop } : { left: 0, top: 0 };
}
// Puts the first frame near the top-left of the window, as when a project is opened.
function homeView() {
  const room = stageRoom();
  el('stage').scrollLeft = room.left - 40;
  el('stage').scrollTop = room.top - 24;
}

// Zoom to a scale, keeping the point under (px, py) of the stage where it is.
function zoomTo(scale, px, py) {
  const stage = el('stage');
  const before = scaleNow();
  const next = Math.max(0.1, Math.min(3, scale));
  if (Math.abs(next - before) < 0.001) return;
  if (px === undefined) { px = stage.clientWidth / 2; py = stage.clientHeight / 2; }
  // The empty room around the frames does not scale, so it is left out of the sum.
  const room = stageRoom();
  const x = (stage.scrollLeft + px - room.left) / before, y = (stage.scrollTop + py - room.top) / before;
  state.zoom = next;
  drawCanvas();
  stage.scrollLeft = x * next + room.left - px;
  stage.scrollTop = y * next + room.top - py;
}
// Cmd/Ctrl + and - step through the zoom levels, 0 fits, 1 is 100%.
window.vdt.onCanvasZoom(action => {
  if (state.play) return;
  if (action === 'fit') { state.zoom = 'fit'; drawCanvas(); homeView(); }
  else if (action === 'actual') zoomTo(1);
  else {
    const now = scaleNow();
    const options = action === 'in' ? ZOOMS.filter(z => z > now + 0.001) : ZOOMS.filter(z => z < now - 0.001).reverse();
    if (options.length) zoomTo(options[0]);
  }
});
// Pinch, or the wheel with Cmd/Ctrl held, zooms around the pointer. The plain wheel or a
// two-finger swipe moves the canvas (the stage scrolls).
el('stage').addEventListener('wheel', event => {
  if (!(event.ctrlKey || event.metaKey)) return;
  event.preventDefault();
  const rect = el('stage').getBoundingClientRect();
  zoomTo(scaleNow() * Math.exp(-event.deltaY * 0.01), event.clientX - rect.left, event.clientY - rect.top);
}, { passive: false });
// Moving around by dragging: hold Space and drag anywhere, or drag the empty canvas, or drag
// with the middle button.
const pan = { space: false, from: null, moved: false };
window.addEventListener('keydown', event => {
  const typing = ['INPUT', 'TEXTAREA', 'SELECT'].includes(document.activeElement && document.activeElement.tagName);
  if (event.code === 'Space' && !typing && !state.play) { pan.space = true; el('stage').classList.add('pannable'); event.preventDefault(); }
});
window.addEventListener('keyup', event => {
  if (event.code === 'Space') { pan.space = false; el('stage').classList.remove('pannable'); }
});
el('stage').addEventListener('mousedown', event => {
  const onEmpty = event.target === el('stage') || event.target.classList.contains('frame');
  if (!(pan.space || event.button === 1 || (event.button === 0 && onEmpty))) return;
  event.preventDefault();
  pan.from = { x: event.clientX, y: event.clientY, left: el('stage').scrollLeft, top: el('stage').scrollTop };
  pan.moved = false;
  el('stage').classList.add('panning');
});
window.addEventListener('mousemove', event => {
  if (!pan.from) return;
  const dx = event.clientX - pan.from.x, dy = event.clientY - pan.from.y;
  if (Math.abs(dx) + Math.abs(dy) > 3) pan.moved = true;
  el('stage').scrollLeft = pan.from.left - dx;
  el('stage').scrollTop = pan.from.top - dy;
});
window.addEventListener('mouseup', () => {
  if (!pan.from) return;
  pan.from = null;
  el('stage').classList.remove('panning');
});
// A drag must not also count as a click that selects or clears the selection.
el('stage').addEventListener('click', event => {
  if (pan.moved || pan.space) { event.stopPropagation(); event.preventDefault(); pan.moved = false; }
}, true);
window.addEventListener('resize', () => { if (state.zoom === 'fit') drawCanvas(); });

el('chip-clear').addEventListener('click', () => select(null));
el('stage').addEventListener('click', event => { if (event.target === el('stage')) select(null); });

async function undo() {
  const result = await window.vdt.undo();
  el('undo').disabled = result.undoCount === 0;
}

// ---------- chat

function addMessage(node) {
  const hello = el('hello');
  if (hello) hello.remove();
  el('messages').append(node);
  el('messages').scrollTop = el('messages').scrollHeight;
  return node;
}

// Files (pictures, Markdown, text, PDF) are attached with the + button; a picture can also be
// pasted. A Figma link is simply pasted into the message. Mobbin is reached by asking the agent.
function drawRefs() {
  const box = el('refs');
  box.replaceChildren();
  for (const ref of state.refs) {
    const chip = make('span', 'ref', ref.name);
    const remove = make('button', '', '×');
    remove.setAttribute('aria-label', 'Remove ' + ref.name);
    remove.addEventListener('click', () => { state.refs = state.refs.filter(r => r !== ref); drawRefs(); });
    chip.append(remove);
    box.append(chip);
  }
}
el('add-ref').addEventListener('click', async () => {
  state.refs.push(...await window.vdt.pickReferences());
  drawRefs();
  el('prompt').focus();
});
el('prompt').addEventListener('paste', async event => {
  for (const item of event.clipboardData.items) {
    if (!item.type.startsWith('image/')) continue;
    event.preventDefault();
    const file = item.getAsFile();
    const saved = await window.vdt.pasteReference({ name: file.name || 'pasted.png', bytes: await file.arrayBuffer() });
    if (saved) { state.refs.push(saved); drawRefs(); }
  }
});

function linksIn(text) {
  const out = [];
  for (const url of new Set(text.match(/https?:\/\/[^\s)]+/g) || [])) {
    out.push({ kind: /figma\.com/.test(url) ? 'figma' : 'link', url });
  }
  return out;
}

async function send() {
  const text = el('prompt').value.trim();
  if (!text || state.busy) return;
  const frame = (state.selected && frameOf(state.selected.file)) || frameOf(state.focusFile) || state.frames[0];
  if (!frame) return;
  const node = state.selected && state.selected.id ? findNode(frame.screen, state.selected.id) : null;
  const selection = node ? { id: state.selected.id, use: node.use, hint: selectionHint(frame, node) } : null;
  const wholeScreen = state.selected && !state.selected.id && frameOf(state.selected.file) === frame;

  const references = [...state.refs, ...linksIn(text)];
  const mineEntry = { role: 'user', text, chip: selection ? words(node.use) + ' · ' + selection.hint : (wholeScreen ? 'Screen · ' + frameLabel(frame) : null), refs: state.refs.map(ref => ref.name) };
  addMessage(userBubble(mineEntry));
  window.vdt.appendChat(mineEntry);
  el('prompt').value = '';
  sizePrompt();
  state.refs = [];
  drawRefs();

  const reply = addMessage(make('div', 'bubble theirs'));
  // While the agent works: a small shape that keeps changing, and a line on what it is doing.
  const line = make('span', 'working');
  const label = make('span', '', '');
  line.append(make('span', 'morph'), label);
  reply.append(line);
  state.busy = true;
  state.activity = label;
  showActivity('Thinking…');
  el('send').hidden = true;
  el('stop').hidden = false;

  const result = await window.vdt.sendToAgent({ text, file: frame.file, selection, agentName: el('agent').value, references });

  state.busy = false;
  state.activity = null;
  state.activityKind = null;
  el('send').hidden = false;
  el('stop').hidden = true;
  const entry = { role: 'agent', text: result.text || '', problem: result.ok ? null : (result.problem || 'The agent could not finish.'), denied: result.denied || 0, changed: result.changed || [] };
  window.vdt.appendChat(entry);
  agentBubble(entry, reply, true);
  if (result.undoCount !== undefined) el('undo').disabled = result.undoCount === 0;
  el('messages').scrollTop = el('messages').scrollHeight;
}

function userBubble(entry) {
  const mine = make('div', 'bubble mine');
  if (entry.chip) mine.append(make('span', 'chip', entry.chip));
  for (const name of entry.refs || []) mine.append(make('span', 'chip', name));
  mine.append(make('span', '', entry.text));
  return mine;
}

// `live` is true for the answer that has just arrived: only that one can be undone from the chat.
function agentBubble(entry, reply, live) {
  reply.replaceChildren();
  if (entry.text) reply.append(make('span', '', entry.text));
  if (entry.problem) reply.append(make('span', 'problem', entry.problem));
  // Blocked attempts are noise for a designer when the turn still succeeded; they are in the turn log.
  if (entry.denied && (state.debug || entry.problem)) reply.append(make('span', 'quiet', `${entry.denied} blocked ${entry.denied === 1 ? 'attempt' : 'attempts'} (see the turn log).`));
  for (const change of entry.changed || []) {
    const row = make('div', 'change');
    row.append(make('span', 'grow', change.option ? 'Option: ' + change.option : change.screen.split('/').map(words).join(' / ') + ' · ' + change.state));
    row.append(make('span', change.isNew ? 'badge new' : 'badge', change.isNew ? 'New' : 'Changed'));
    reply.append(row);
  }
  if (live && (entry.changed || []).length) {
    const undoTurn = make('button', 'link', 'Undo');
    undoTurn.addEventListener('click', async () => { await undo(); undoTurn.disabled = true; undoTurn.textContent = 'Undone'; });
    for (const earlier of document.querySelectorAll('#messages .undo-turn')) earlier.remove();
    undoTurn.classList.add('undo-turn');
    reply.append(undoTurn);
  }
  return reply;
}

// What the agent reports it is doing, said the way a designer would. The wording changes only
// when the kind of work changes, so the line does not flicker between phrases.
const ACTIVITY_WORDS = {
  'Thinking…': ['Sketching ideas…', 'Sharpening pencils…', 'Staring at the artboard…'],
  'Reading…': ['Flipping through the library…', 'Studying the design system…', 'Reading the component specs…'],
  'Editing the screen…': ['Pushing pixels…', 'Nudging things into place…', 'Laying out the screen…'],
  'Checking the result…': ['Measuring twice…', 'Checking it against the system…'],
  'Looking at the result…': ['Stepping back for a look…', 'Squinting at the result…'],
  'Improving the result…': ['One more pass…', 'Tidying the details…'],
  'Fixing a problem in the result…': ['Fixing a wobble…', 'Straightening something out…'],
  'Working…': ['Working on it…', 'Moving layers around…'],
};
function showActivity(kind) {
  if (!state.activity || state.activityKind === kind) return;
  state.activityKind = kind;
  const words = ACTIVITY_WORDS[kind];
  state.activity.textContent = words ? words[Math.floor(Math.random() * words.length)] : kind;
}

// The prompt box grows with what is typed.
function sizePrompt() {
  const box = el('prompt');
  box.style.height = 'auto';
  box.style.height = box.scrollHeight + 'px';
}
el('prompt').addEventListener('input', sizePrompt);
el('send').addEventListener('click', send);
el('stop').addEventListener('click', () => window.vdt.stopAgent());
el('prompt').addEventListener('keydown', event => {
  if (event.key === 'Enter' && !event.shiftKey) { event.preventDefault(); send(); }
});
window.vdt.onAgentEvent(event => {
  if (state.activity && event.kind === 'activity') showActivity(event.text);
});
el('undo').addEventListener('click', undo);
window.addEventListener('keydown', event => {
  const typing = ['INPUT', 'TEXTAREA', 'SELECT'].includes(document.activeElement && document.activeElement.tagName);
  if ((event.metaKey || event.ctrlKey) && event.key === 'z' && !typing) { event.preventDefault(); undo(); }
  if ((event.key === 'Delete' || event.key === 'Backspace') && !typing && !state.play && state.selected && !state.selected.id) {
    const frame = frameOf(state.selected.file);
    if (frame) { event.preventDefault(); removeScreen(frame); }
  }
  if (event.key === 'Escape' && !el('picker').hidden) { closePicker(); return; }
  if (event.key === 'Escape') { if (!el('brief').hidden) closeBrief(); else if (state.play) playClose(); else select(null); }
  if (state.play && event.key === 'ArrowLeft' && state.play.history.length) playGo(state.play.history.pop(), true);
});

window.vdt.onFrameRendered(result => {
  const frame = frameOf(result.file);
  if (!frame) return;
  frame.ok = result.ok;
  frame.ms = result.ms;
  frame.screen = result.screen || frame.screen;
  frame.issues = (result.validation && result.validation.issues) || [];
  if (result.ok) {
    frame.frames = result.frames || {};
    const url = file => 'file://' + encodeURI(file).replace(/#/g, '%23') + '?t=' + Date.now();
    frame.image = url(result.image);
    frame.height = result.height || POINT_HEIGHT;
    frame.slices = (result.slices || []).map(slice => ({ ...slice, image: url(slice.image) }));
    frame.message = null;
    const status = el('status');
    const errors = frame.issues.filter(i => i.level === 'error').length;
    status.textContent = errors ? `${frame.title}: ${errors} ${errors === 1 ? 'problem' : 'problems'} in the file` : '';
    status.className = errors ? 'bad' : '';
  } else {
    frame.message = result.readProblem ? 'This screen file cannot be read: ' + result.readProblem : result.message;
  }
  if (state.selected && state.selected.file === frame.file && state.selected.id && !frame.frames[state.selected.id]) state.selected = null;
  drawCanvas();
  drawChip();
  if (state.play && state.play.file === frame.file) drawPlay(false);
  // Keep what the user is typing: redraw the pane only when no field in it has focus.
  if (!el('side').contains(document.activeElement)) drawSide();
});

async function load() {
  const data = await window.vdt.loadCanvas();
  const switched = (state.project && state.project.slug) !== (data.project && data.project.slug);
  state.project = data.project;
  state.components = data.components;
  state.library = data.library;
  state.flow = data.flow || { start: null, links: [] };
  const old = new Map(switched ? [] : state.frames.map(f => [f.file, f]));
  // Frames already on the canvas keep their picture until the new render arrives.
  for (const s of data.screens) {
    const kept = old.get(s.file);
    if (kept) Object.assign(kept, { key: s.screen + '@' + s.state, variantOf: s.variantOf, note: s.note, state: s.state });
  }
  state.frames = data.screens.map(s => old.get(s.file) || ({
    file: s.file, key: s.screen + '@' + s.state, variantOf: s.variantOf, note: s.note, product: s.product, title: s.screen.split('/').map(words).join(' / '), state: s.state,
    image: null, height: POINT_HEIGHT, slices: [], frames: {}, screen: null, issues: [], ok: false, message: null, ms: 0,
  }));
  if (state.selected && !frameOf(state.selected.file)) state.selected = null;
  if (switched) {
    state.selected = null;
    state.focusFile = null;
    state.adding = false;
    el('messages').replaceChildren();
    const history = data.project ? await window.vdt.getChat() : [];
    if (!history.length) {
      el('messages').append(make('p', 'quiet', data.project
        ? 'Click anything on a screen to select it, then say what should change.'
        : 'Create a project to start.'));
      el('messages').firstChild.id = 'hello';
    }
    for (const entry of history) {
      el('messages').append(entry.role === 'user' ? userBubble(entry) : agentBubble(entry, make('div', 'bubble theirs'), false));
    }
    el('messages').scrollTop = el('messages').scrollHeight;
  }

  const picker = el('project-select');
  picker.replaceChildren();
  for (const p of data.projects) {
    const option = make('option', '', p.name);
    option.value = p.slug;
    picker.append(option);
  }
  if (data.projects.length) {
    const divider = make('option', '', '──────────');
    divider.disabled = true;
    const create = make('option', '', 'New project…');
    create.value = NEW_PROJECT;
    picker.append(divider, create);
  }
  picker.hidden = !data.projects.length;
  if (data.project) picker.value = data.project.slug;
  const products = el('new-product');
  products.replaceChildren();
  for (const name of data.products) {
    const option = make('option', '', words(name));
    option.value = name;
    products.append(option);
  }
  el('product').textContent = data.project ? data.project.productName : '';
  el('undo').disabled = !data.undoCount;
  el('prompt').disabled = !data.project;
  if (!data.project) showNewForm(true);
  drawCanvas();
  if (switched || !state.homed) { homeView(); state.homed = true; }
  drawChip();
  drawSide();
}

function showNewForm(show) {
  el('new-form').hidden = !show;
  if (show) el('new-name').focus();
  else if (state.project) el('project-select').value = state.project.slug;
}
el('new-cancel').addEventListener('click', () => showNewForm(false));
el('new-form').addEventListener('submit', async event => {
  event.preventDefault();
  const result = await window.vdt.createProject({ name: el('new-name').value, product: el('new-product').value });
  if (!result.ok) { el('status').textContent = result.problem; el('status').className = 'bad'; return; }
  el('new-name').value = '';
  showNewForm(false);
  load();
});
el('project-select').addEventListener('change', async () => {
  const chosen = el('project-select').value;
  if (chosen === NEW_PROJECT) { showNewForm(true); return; }
  // Hide the form without letting it put the list back on the project that is open now.
  el('new-form').hidden = true;
  await window.vdt.openProject(chosen);
  load();
});
window.vdt.onLibraryChanged(load);

// ---------- hand-off: pictures and a PDF sheet in the project's export folder

el('export').addEventListener('click', async () => {
  const button = el('export');
  button.disabled = true;
  button.textContent = 'Exporting…';
  const result = await window.vdt.exportProject();
  button.disabled = false;
  button.textContent = 'Hand off';
  el('status').textContent = result.ok ? `Exported ${result.count} ${result.count === 1 ? 'screen' : 'screens'} and a PDF` : result.problem;
  el('status').className = result.ok ? '' : 'bad';
});

// ---------- brief: what the agent knows about this project and its product

el('brief-open').addEventListener('click', async () => {
  const data = await window.vdt.getBrief();
  el('brief-text').value = data.project;
  el('brief-product').hidden = !data.product;
  el('brief-product').querySelector('summary').textContent = 'About ' + words(data.productName) + ' (shared by every project, kept with the design system)';
  el('brief-product-text').textContent = data.product;
  el('brief').hidden = false;
  el('brief-text').focus();
});
async function closeBrief() {
  await window.vdt.setBrief(el('brief-text').value);
  el('brief').hidden = true;
}
el('brief-close').addEventListener('click', closeBrief);
el('brief').addEventListener('click', event => { if (event.target === el('brief')) closeBrief(); });

// ---------- play: click through the prototype

let playTimer = null;
function playStart(file) {
  const first = frameOf(file) || frameByKey(state.flow.start) || state.frames[0];
  if (!first) return;
  state.play = { file: first.file, history: [] };
  el('play').hidden = false;
  drawPlay(true);
}

function playGo(file, back) {
  if (!back) state.play.history.push(state.play.file);
  state.play.file = file;
  drawPlay(true);
}

function drawPlay(animate) {
  const frame = frameOf(state.play.file);
  // A screen with a timed link goes on by itself, and is not kept to go back to.
  clearTimeout(playTimer);
  const timed = frame && timedFor(frame);
  if (timed) {
    const from = state.play.file;
    playTimer = setTimeout(() => {
      if (!state.play || state.play.file !== from) return;
      state.play.file = frameByKey(timed.to).file;
      drawPlay(true);
    }, timed.seconds * 1000);
  }
  const device = el('play-device');
  const k = Math.max(0.3, Math.min(1, (el('play-stage').clientHeight - 48) / POINT_HEIGHT));
  device.style.width = POINT_WIDTH * k + 'px';
  device.style.height = POINT_HEIGHT * k + 'px';
  device.style.borderRadius = 30 * k + 'px';
  device.replaceChildren();
  device.scrollTop = 0;
  if (!frame || !frame.image) { device.append(make('p', 'waiting', 'This screen has not been drawn yet.')); return; }
  // The page is as long as the screen's content; the device shows one display's worth and scrolls.
  const tall = frame.height || POINT_HEIGHT;
  const page = make('div', 'page');
  page.style.height = tall * k + 'px';
  if (animate) page.classList.add('enter');
  const slices = frame.slices && frame.slices.length > 1 ? frame.slices : [{ image: frame.image, from: 0, to: POINT_HEIGHT, srcY: 0 }];
  for (const slice of slices) {
    const part = make('div', 'slice');
    part.style.top = slice.from * k + 'px';
    part.style.height = (slice.to - slice.from) * k + 'px';
    const img = make('img');
    img.src = slice.image;
    img.alt = slice.from ? '' : frameLabel(frame);
    img.draggable = false;
    img.style.height = POINT_HEIGHT * k + 'px';
    img.style.top = -slice.srcY * k + 'px';
    part.append(img);
    page.append(part);
  }
  device.append(page);
  el('play-title').textContent = frameLabel(frame) + (tall > POINT_HEIGHT ? ' · scrolls' : '');
  el('play-back').disabled = !state.play.history.length;

  const live = emitters(frame.screen)
    .map(e => ({ ...e, f: frame.frames[e.id], link: linkFor(frame, e.event) }))
    .filter(e => e.f && e.link);
  // Scrolling is done here, not left to the browser: the wheel or a two-finger swipe moves the
  // page, and so does dragging it up and down like a phone screen.
  const maxScroll = () => Math.max(0, page.offsetHeight - device.clientHeight);
  device.onwheel = event => {
    if (!maxScroll()) return;
    event.preventDefault();
    device.scrollTop = Math.max(0, Math.min(maxScroll(), device.scrollTop + event.deltaY));
  };
  let drag = null;
  let dragged = false;
  device.onmousedown = event => { drag = { y: event.clientY, top: device.scrollTop }; dragged = false; };
  device.onmousemove = event => {
    if (!drag || !(event.buttons & 1)) { drag = null; return; }
    if (Math.abs(event.clientY - drag.y) > 4) dragged = true;
    if (dragged) device.scrollTop = Math.max(0, Math.min(maxScroll(), drag.top - (event.clientY - drag.y)));
  };
  device.onmouseup = () => { drag = null; };
  device.onmouseleave = () => { drag = null; };
  device.onclick = event => {
    if (dragged) { dragged = false; return; } // the end of a drag is not a tap
    const rect = page.getBoundingClientRect();
    const x = (event.clientX - rect.left) / k, y = (event.clientY - rect.top) / k;
    // The innermost linked component under the pointer wins.
    const hit = live
      .filter(e => x >= e.f.x && y >= e.f.y && x <= e.f.x + e.f.width && y <= e.f.y + e.f.height)
      .sort((a, b) => a.f.width * a.f.height - b.f.width * b.f.height)[0];
    if (hit) { playGo(frameByKey(hit.link.to).file); return; }
    // Nothing here leads anywhere: show what does, briefly.
    for (const e of live) {
      const spot = make('div', 'hotspot');
      placeBox(spot, e.f, k, tall);
      page.append(spot);
      setTimeout(() => spot.remove(), 600);
    }
  };
}

function playClose() {
  clearTimeout(playTimer);
  if (state.play && state.play.live) window.vdt.stopLive();
  state.play = null;
  el('play').hidden = true;
  el('play-note').textContent = '';
  el('play-live').textContent = 'Run live';
}
// Live play: the Player itself shows the flow in the Simulator window, from the screen Play is on.
el('play-live').addEventListener('click', async () => {
  if (!state.play) return;
  if (state.play.live) {
    await window.vdt.stopLive();
    state.play.live = false;
    el('play-live').textContent = 'Run live';
    el('play-note').textContent = '';
    return;
  }
  const frame = frameOf(state.play.file);
  el('play-note').textContent = 'Starting…';
  const result = await window.vdt.playLive(frame ? frame.key : null);
  if (!state.play) { if (result.ok) window.vdt.stopLive(); return; }
  if (!result.ok) { el('play-note').textContent = result.problem || 'The simulator could not start the flow.'; return; }
  state.play.live = true;
  el('play-live').textContent = 'Stop';
  el('play-note').textContent = result.windowShown
    ? 'Running on the simulated iPhone, in Xcode\'s Device Hub window. The canvas is paused until you stop or close.'
    : 'Running, but the simulated iPhone\'s window could not be opened. ' + (result.detail || '');
});
el('play-open').addEventListener('click', () => playStart(state.selected ? state.selected.file : state.focusFile));
el('play-close').addEventListener('click', playClose);
el('play-back').addEventListener('click', () => { if (state.play.history.length) playGo(state.play.history.pop(), true); });
el('play-restart').addEventListener('click', () => {
  const first = state.play.history[0] || state.play.file;
  state.play = { file: first, history: [] };
  drawPlay(true);
});
window.vdt.onCanvasChanged(load);
load();
