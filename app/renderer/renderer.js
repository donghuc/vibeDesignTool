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
  positions: {},                      // free placement: file -> { x, y } in canvas points
  corner: null,                       // the top-left of all frames at the last draw
  play: null,            // { file, history: [file] } while the prototype is being played
  adding: false,         // the library list in the last frame is open
  selected: null,        // { file, id }
  focusFile: null,       // the frame last clicked; the agent works on it when nothing is selected
  busy: false,
  refs: [],              // pictures attached to the message being written: { kind: 'image', path, name }
  zoom: 'fit',
  mode: 'canvas',        // 'canvas', or 'flow': the whole flow as small nodes, read-only
  flowZoom: 'fit',
  flowLine: null,        // the line picked in Flow mode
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

// Free placement. A plain screen sits where .vdt/positions.json says (canvas points); an option
// sits under the screen it belongs to, side by side with that screen's other options.
const SLOT = 453;      // a screen's width plus the room to the next one in a row
const STAGE_ROOM = 600; // empty room, in pixels, on every side of the frames
function placeOf(frame) {
  if (!frame.variantOf) {
    return state.positions[frame.file] || { x: state.frames.filter(f => !f.variantOf).indexOf(frame) * SLOT, y: 0 };
  }
  const origin = frameByKey(frame.variantOf);
  const siblings = state.frames.filter(f => f.variantOf === frame.variantOf);
  if (!origin) return { x: siblings.indexOf(frame) * SLOT, y: -1100 };
  const at = placeOf(origin);
  return { x: at.x + siblings.indexOf(frame) * SLOT, y: at.y + (origin.height || POINT_HEIGHT) + 90 };
}

// A frame's pictures are kept from one redraw to the next: the canvas is rebuilt on every
// selection, zoom step and finished render, and a new picture element would be decoded again
// each time, which shows as a flicker on a project with many screens.
function pictureOf(frame, src, used) {
  let img = frame.pictures && frame.pictures.get(src);
  if (!img) {
    img = make('img');
    img.decoding = 'async';
    img.draggable = false;
    img.src = src;
  }
  used.set(src, img);
  return img;
}
// Several things that each want a redraw in the same moment (renders arriving one after the
// other, a pinch) get one redraw, at the next frame of the display.
// While a mouse button is down the redraw waits for it to be let go: rebuilding the frames
// under a click that is half done makes the click land on the empty canvas instead, which
// used to drop the selection.
let drawWaiting = false, pressed = false, drawHeld = false;
function drawSoon() {
  if (drawWaiting) return;
  drawWaiting = true;
  requestAnimationFrame(() => {
    drawWaiting = false;
    if (pressed) { drawHeld = true; return; }
    drawCanvas();
  });
}
window.addEventListener('mousedown', () => { pressed = true; }, true);
window.addEventListener('mouseup', () => {
  pressed = false;
  // After the click that this press belongs to has been handled.
  if (drawHeld) setTimeout(() => { if (!pressed && drawHeld) { drawHeld = false; drawCanvas(); } }, 0);
}, true);

function drawCanvas() {
  const stage = el('stage');
  const k = scaleNow();
  // Where everything sits, and the top-left corner of it all. When a move changes that corner,
  // the view is shifted by the same amount so nothing jumps under the pointer.
  const places = new Map(state.frames.map(frame => [frame, placeOf(frame)]));
  const all = [...places.values()];
  const minX = all.length ? Math.min(...all.map(p => p.x)) : 0;
  const minY = all.length ? Math.min(...all.map(p => p.y)) : 0;
  const maxX = all.length ? Math.max(...all.map(p => p.x)) : -SLOT;
  const before = state.corner;
  const scroll = { left: stage.scrollLeft, top: stage.scrollTop };
  stage.replaceChildren();
  for (const frame of state.frames) {
    const figure = make('figure', 'frame');
    const place = places.get(frame);
    figure.style.left = STAGE_ROOM + (place.x - minX) * k + 'px';
    figure.style.top = STAGE_ROOM + (place.y - minY) * k + 'px';
    frame.figure = figure;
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
    caption.addEventListener('click', event => {
      // Shift or Cmd adds the screen to a group that is moved together.
      if ((event.shiftKey || event.metaKey) && !frame.variantOf) { toggleGroup(frame); return; }
      select(wholeScreen ? null : { file: frame.file, id: null });
    });
    if (wholeScreen) caption.classList.add('picked');
    if (group.has(frame.file)) figure.classList.add('grouped');
    caption.title = frame.variantOf ? 'Select this option. It moves with its screen.' : 'Click to select this screen. Drag to move it anywhere.';
    figure.append(caption);
    // Free placement: dragging a screen by its name moves it on the canvas; its options follow.
    if (!frame.variantOf) {
      caption.addEventListener('mousedown', event => {
        if (event.button !== 0 || pan.space || event.target.closest('button')) return;
        startMove(event, frame);
      });
    }

    const used = new Map();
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
        const img = pictureOf(frame, slice.image, used);
        img.alt = slice.from ? '' : frame.title + ', ' + frame.state;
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
      const img = pictureOf(frame, frame.image, used);
      img.alt = frame.title + ', ' + frame.state;
      img.style.height = '';
      img.style.top = '';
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
      // Shift or Cmd on the screen itself picks it for the group, like on its name.
      if (event.shiftKey || event.metaKey) {
        const plainFrame = frame.variantOf ? frameByKey(frame.variantOf) : frame;
        if (plainFrame) toggleGroup(plainFrame);
        return;
      }
      const p = point(event);
      const id = hitTest(frame.frames, p.x, p.y);
      select(id ? { file: frame.file, id } : null);
    });
    frame.pictures = used;
    frame.element = device;
    figure.append(device);
    stage.append(figure);
  }
  el('empty').hidden = !(state.project && !state.frames.length) || state.mode === 'flow';
  // Room to scroll on the far right and below, as on the left and above.
  const sizer = make('div', 'sizer');
  const bottom = Math.max(POINT_HEIGHT, ...state.frames.map(f => places.get(f).y - minY + (f.height || POINT_HEIGHT)));
  sizer.style.left = STAGE_ROOM * 2 + (maxX + SLOT * 2 - minX) * k + 'px';
  sizer.style.top = STAGE_ROOM * 2 + bottom * k + 'px';
  stage.append(sizer);
  state.corner = { x: minX, y: minY, k };
  if (before && before.k === k) {
    stage.scrollLeft = scroll.left + (before.x - minX) * k;
    stage.scrollTop = scroll.top + (before.y - minY) * k;
  }
  if (state.mode === 'canvas') {
    el('count').textContent = state.frames.length + (state.frames.length === 1 ? ' frame' : ' frames');
    el('zoom').textContent = Math.round(k * 100) + '%';
  }
  drawArrows(k);
}

// Free placement: a screen is being dragged by its name. The frame and its options move with
// the pointer and the arrows are redrawn; the new place is saved when the button is let go.
let move = null;
function startMove(event, frame) {
  // A screen that is in the group takes the whole group with it.
  const together = group.has(frame.file) && group.size > 1 ? state.frames.filter(f => group.has(f.file)) : [frame];
  const moving = together.flatMap(one => [one, ...state.frames.filter(f => f.variantOf === one.key)]).filter(f => f.figure);
  move = {
    frame, together, x: event.clientX, y: event.clientY, moved: false, waiting: false,
    figures: moving.map(f => ({ figure: f.figure, left: parseFloat(f.figure.style.left), top: parseFloat(f.figure.style.top) })),
  };
}
window.addEventListener('mousemove', event => {
  if (!move) return;
  const dx = event.clientX - move.x, dy = event.clientY - move.y;
  if (!move.moved && Math.abs(dx) + Math.abs(dy) <= 3) return;
  move.moved = true;
  for (const item of move.figures) {
    item.figure.classList.add('moving');
    item.figure.style.left = item.left + dx + 'px';
    item.figure.style.top = item.top + dy + 'px';
  }
  if (!move.waiting) {
    move.waiting = true;
    requestAnimationFrame(() => { if (move) { move.waiting = false; redrawArrows(); } });
  }
});
window.addEventListener('mouseup', async event => {
  if (!move) return;
  const done = move;
  move = null;
  if (!done.moved) return; // a plain click: the name selects the screen, as before
  pan.moved = true;        // and this drag must not also count as that click
  setTimeout(() => { pan.moved = false; }, 0); // (the click may never come: the name is redrawn)
  const k = scaleNow();
  const dx = (event.clientX - done.x) / k, dy = (event.clientY - done.y) / k;
  const places = done.together.map(frame => {
    const from = placeOf(frame);
    return { file: frame.file, x: Math.round(from.x + dx), y: Math.round(from.y + dy) };
  });
  for (const place of places) state.positions[place.file] = { x: place.x, y: place.y };
  drawCanvas();
  const result = await window.vdt.placeScreens(places); // one step for Undo, however many moved
  if (result.ok) el('undo').disabled = result.undoCount === 0;
});

// A group of screens, picked to be moved together: Shift-click (or Cmd-click) their names, or
// hold Shift and drag a box over them on the empty canvas. Dragging one of them moves all.
const group = new Set();
function showGroup() {
  drawCanvas();
  drawChip();
  drawSide();
  el('status').textContent = group.size > 1 ? `${group.size} screens picked. Drag one by its name to move them together.` : '';
  el('status').className = '';
}
function toggleGroup(frame) {
  const single = state.selected && !state.selected.id && frameOf(state.selected.file);
  if (!group.size && single && !single.variantOf && single !== frame) group.add(single.file);
  state.selected = null;
  if (group.has(frame.file)) group.delete(frame.file); else group.add(frame.file);
  showGroup();
}
let marquee = null;
function stagePoint(event) {
  const stage = el('stage'), rect = stage.getBoundingClientRect();
  return { x: event.clientX - rect.left + stage.scrollLeft, y: event.clientY - rect.top + stage.scrollTop };
}
function startMarquee(event) {
  const box = make('div', 'marquee');
  el('stage').append(box);
  marquee = { from: stagePoint(event), box, add: new Set(group) };
}
window.addEventListener('mousemove', event => {
  if (!marquee) return;
  const to = stagePoint(event), from = marquee.from;
  const left = Math.min(from.x, to.x), top = Math.min(from.y, to.y), width = Math.abs(to.x - from.x), height = Math.abs(to.y - from.y);
  Object.assign(marquee.box.style, { left: left + 'px', top: top + 'px', width: width + 'px', height: height + 'px' });
  marquee.rect = { left, top, right: left + width, bottom: top + height };
});
window.addEventListener('mouseup', () => {
  if (!marquee) return;
  const done = marquee;
  marquee = null;
  done.box.remove();
  pan.moved = true; // the click that follows must not clear what was just picked
  setTimeout(() => { pan.moved = false; }, 0);
  if (!done.rect) return;
  group.clear();
  for (const file of done.add) group.add(file);
  for (const frame of state.frames) {
    const f = frame.figure;
    if (frame.variantOf || !f) continue;
    const hit = f.offsetLeft < done.rect.right && f.offsetLeft + f.offsetWidth > done.rect.left && f.offsetTop < done.rect.bottom && f.offsetTop + f.offsetHeight > done.rect.top;
    if (hit) group.add(frame.file);
  }
  state.selected = null;
  showGroup();
});
function redrawArrows() {
  for (const old of el('stage').querySelectorAll('svg.arrows')) old.remove();
  drawArrows(scaleNow());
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

// Where a new frame goes: the middle of what the window shows now, moved to the right while
// another screen is in the way. In canvas points.
function freeSpot() {
  const plain = state.frames.filter(f => !f.variantOf);
  if (!plain.length) return { x: 0, y: 0 };
  const stage = el('stage');
  const corner = state.corner || { x: 0, y: 0, k: scaleNow() };
  let x = Math.round(corner.x + (stage.scrollLeft + stage.clientWidth / 2 - STAGE_ROOM) / corner.k - POINT_WIDTH / 2);
  const y = Math.round(corner.y + (stage.scrollTop + stage.clientHeight / 2 - STAGE_ROOM) / corner.k - POINT_HEIGHT / 2);
  const taken = plain.map(placeOf);
  while (taken.some(p => Math.abs(p.x - x) < SLOT - 20 && Math.abs(p.y - y) < 900)) x += SLOT;
  return { x, y };
}

// ---------- the library picker: a window over the canvas, with a search box

function openPicker() {
  if (!state.project || state.mode === 'flow') return;
  el('picker').hidden = false;
  el('picker-title').textContent = words(state.project.product) + ' library';
  el('picker-search').value = '';
  drawPicker();
  el('picker-search').focus();
  loadThumbs();
}
function closePicker() { el('picker').hidden = true; window.vdt.stopThumbs(); }

// Thumbnails: the ones already made come back at once, the others one by one while the picker is open.
const thumbs = new Map();
async function loadThumbs() {
  const known = await window.vdt.getThumbs(state.library.map(item => item.file));
  for (const [file, picture] of Object.entries(known || {})) thumbs.set(file, picture);
  if (!el('picker').hidden) drawPicker();
}
window.vdt.onThumb(({ file, picture }) => {
  thumbs.set(file, picture);
  const img = el('picker-list').querySelector(`img[data-file="${CSS.escape(file)}"]`);
  if (img) { img.src = pictureURL(picture); img.classList.add('ready'); }
});
const pictureURL = file => 'file://' + encodeURI(file).replace(/#/g, '%23');

// Matching, as in app/core/picker.js (tested there; keep the two in step). A Figma link or node id
// finds the screens built from that frame; otherwise every word typed must appear in the title,
// flow, tags, notes or file name.
function figmaNode(text) {
  const s = String(text || '');
  const link = s.match(/node-id=(\d+)(?:-|:|%3A)(\d+)/i);
  if (link) return `${link[1]}:${link[2]}`;
  const bare = s.trim().match(/^(\d+)[-:](\d+)$/);
  return bare ? `${bare[1]}:${bare[2]}` : null;
}
function pickerMatches(query) {
  const node = figmaNode(query);
  if (node) return state.library.filter(e => e.figma === node);
  const terms = String(query || '').toLowerCase().split(/\s+/).filter(Boolean);
  return state.library.filter(e => terms.every(t => e.search.includes(t)));
}

/** Flows folded in the picker. */
const foldedAreas = new Set();
function pickerChip(text, kind) {
  return make('span', 'chip' + (kind ? ' ' + kind : ''), text);
}
function pickerRow(item) {
  const row = make('button', 'picker-row');
  const img = document.createElement('img');
  img.className = 'thumb';
  img.alt = '';
  img.dataset.file = item.file;
  if (thumbs.has(item.file)) { img.src = pictureURL(thumbs.get(item.file)); img.classList.add('ready'); }
  const text = make('span', 'text');
  text.append(make('span', 'title', item.title));
  const chips = make('span', 'chips');
  for (const tag of item.tags.slice(0, 4)) chips.append(pickerChip(tag));
  if (item.status === 'not-ready') chips.append(pickerChip('Not Ready', 'warn'));
  if (chips.childNodes.length) text.append(chips);
  row.title = item.note;
  row.append(img, text, make('span', 'key', `${item.screen}@${item.state}`));
  row.addEventListener('click', () => pickScreen(item));
  return row;
}
function drawPicker() {
  const list = el('picker-list');
  list.replaceChildren();
  const query = el('picker-search').value;
  const searching = query.trim().length > 0;
  const byFigma = figmaNode(query);
  const matches = pickerMatches(query);
  el('picker-count').textContent = matches.length === state.library.length
    ? `${matches.length} screens`
    : `${matches.length} of ${state.library.length} screens`;
  if (!matches.length) {
    list.append(make('p', 'quiet', !state.library.length ? 'The library has no screens yet.'
      : byFigma ? 'No screen is built from that Figma frame yet.' : 'No screen matches.'));
    return;
  }
  let first = true;
  const mark = row => { if (first) { row.classList.add('first'); first = false; } return row; };
  if (byFigma) {
    list.append(make('h4', '', 'Built from this Figma frame'));
    for (const item of matches) list.append(mark(pickerRow(item)));
    return;
  }
  // Grouped by flow (usually the Figma page or section). A group can be folded by a click on its
  // heading; folded groups are remembered while the app is open. While searching every group with
  // a match is shown open.
  const flows = new Map();
  for (const item of matches) {
    if (!flows.has(item.flow)) flows.set(item.flow, []);
    flows.get(item.flow).push(item);
  }
  for (const [flow, items] of [...flows].sort((a, b) => a[0].localeCompare(b[0]))) {
    const folded = !searching && foldedAreas.has(flow);
    const heading = make('button', 'picker-group');
    heading.setAttribute('aria-expanded', String(!folded));
    heading.append(make('span', 'chevron', folded ? '▸' : '▾'), make('span', 'name', flow));
    if (items.every(i => i.status === 'not-ready')) heading.append(pickerChip('Not Ready', 'warn'));
    heading.append(make('span', 'count', String(items.length)));
    heading.addEventListener('click', () => {
      if (searching) return;
      if (foldedAreas.has(flow)) foldedAreas.delete(flow); else foldedAreas.add(flow);
      drawPicker();
    });
    list.append(heading);
    if (folded) continue;
    for (const item of items) list.append(mark(pickerRow(item)));
  }
}
async function pickScreen(item) {
  if (!state.frames.length) state.homed = false; // the first screen: bring it into view
  const result = await window.vdt.pullScreen(item.file, freeSpot());
  if (!result.ok) { el('picker-count').textContent = result.problem; return; }
  el('undo').disabled = result.undoCount === 0;
  closePicker();
}
el('new-frame').addEventListener('click', openPicker);
el('first-screen').addEventListener('click', openPicker);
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
  if (group.size) { group.clear(); el('status').textContent = ''; }
  state.selected = selection;
  state.flowLine = null;
  if (selection) state.focusFile = selection.file;
  if (state.mode === 'flow') drawFlow(); else drawCanvas();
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
  if (state.mode === 'flow') { drawFlowSide(); return; }
  fillSide();
  const chosen = state.selected && frameOf(state.selected.file);
  side.hidden = !(chosen || state.showDiff);
  if (side.hidden) return;
  const close = iconButton('x-mark', 'Close');
  close.id = 'side-close';
  close.addEventListener('click', () => {
    if (state.selected) { select(null); return; }
    state.showDiff = false;
    el('toggle-diff').setAttribute('aria-pressed', 'false');
    drawCanvas();
    drawSide();
  });
  side.prepend(close);
  if (chosen && state.showDiff) {
    // Came here from the audit list, or will want it: a way back to it, and to the frame.
    const nav = make('div', 'side-nav');
    const back = make('button', 'link');
    back.append(icon('arrow-left', 16), make('span', '', 'All differences'));
    back.addEventListener('click', () => select(null));
    const go = iconButton('eye', 'Show this frame on the canvas');
    go.addEventListener('click', () => panTo(chosen));
    nav.append(back, go);
    side.prepend(nav);
  }
}
function fillSide() {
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
    if (!frame.variantOf) drawTimed(side, frame);
    const remove = make('button', 'ghost danger', frame.variantOf ? 'Remove this option' : 'Remove screen');
    remove.addEventListener('click', () => removeScreen(frame));
    remove.title = 'Or press Delete. Undo brings it back.';
    side.append(remove);
    if (state.showDiff) drawDifferences(side, null);
    return;
  }
  if (!frame || !node) {
    const head = make('div', 'head');
    head.append(make('h2', '', 'Audit'), make('span', 'quiet', 'Every screen against Figma and the library'));
    side.append(head);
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
  else side.append(make('p', 'quiet', 'Edit through chat.'));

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

// Moves the view so a frame is in the middle of the window.
function panTo(frame) {
  const figure = frame && frame.figure;
  if (!figure) return;
  const stage = el('stage');
  stage.scrollTo({
    left: figure.offsetLeft - (stage.clientWidth - figure.offsetWidth) / 2,
    top: figure.offsetTop - Math.max(24, (stage.clientHeight - figure.offsetHeight) / 2),
    behavior: 'smooth',
  });
}

function drawDifferences(side, id) {
  const box = make('div', 'differences');
  const chosen = state.selected && frameOf(state.selected.file);
  const groups = [];
  for (const frame of state.frames) {
    if (chosen && frame !== chosen) continue;
    const list = [];
    for (const issue of frame.issues) {
      const target = issueNode(issue);
      if (id && target !== id && !target.startsWith(id + '/')) continue;
      list.push({ issue, target });
    }
    if (list.length) groups.push({ frame, list });
  }
  const total = groups.reduce((sum, g) => sum + g.list.length, 0);
  box.append(make('h3', '', total ? `Differences · ${total}` : 'Differences'));
  if (!total) box.append(make('p', 'quiet', id ? 'None for this selection.' : 'None.'));
  for (const { frame, list } of groups) {
    if (!chosen) {
      // The list of every screen: a line per screen, with a button that goes to its frame.
      const line = make('div', 'difference-screen');
      line.append(make('span', 'title', frameLabel(frame)), make('span', 'count', String(list.length)));
      const go = iconButton('eye', 'Show this frame on the canvas');
      go.addEventListener('click', () => panTo(frame));
      line.append(go);
      box.append(line);
    }
    for (const { issue, target } of list) {
      const item = make('button', 'difference ' + issue.level);
      item.append(make('span', 'where', componentLabel(frame, target)), make('span', 'what', plain(issue)));
      if (frame.frames[target]) item.addEventListener('click', () => select({ file: frame.file, id: target }));
      box.append(item);
    }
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

// ---------- icons, menus, the chat fold

function icon(name, size) {
  const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
  svg.setAttribute('viewBox', '0 0 24 24');
  svg.setAttribute('width', size);
  svg.setAttribute('height', size);
  svg.setAttribute('fill', 'none');
  svg.setAttribute('class', 'icon');
  svg.setAttribute('aria-hidden', 'true');
  svg.innerHTML = window.ICONS[name] || '';
  return svg;
}
function setIcon(button, name) {
  const old = button.querySelector(':scope > .icon');
  if (old) old.remove();
  button.dataset.icon = name;
  button.prepend(icon(name, button.classList.contains('tool') && !button.classList.contains('small') ? 20 : 16));
}
function iconButton(name, label) {
  const button = make('button', 'iconbtn');
  button.setAttribute('aria-label', label);
  button.title = label;
  setIcon(button, name);
  return button;
}
for (const button of document.querySelectorAll('button[data-icon]')) setIcon(button, button.dataset.icon);

const MENUS = [['project-menu-open', 'project-menu'], ['export', 'export-menu']];
function closeMenus() {
  let closed = false;
  for (const [, menu] of MENUS) { if (!el(menu).hidden) closed = true; el(menu).hidden = true; }
  return closed;
}
for (const [opener, menu] of MENUS) {
  el(opener).addEventListener('click', event => {
    event.stopPropagation();
    const open = el(menu).hidden;
    closeMenus();
    el(menu).hidden = !open;
  });
}
window.addEventListener('click', event => { if (!event.target.closest('.menu')) closeMenus(); });

function foldChat(closed) {
  document.body.classList.toggle('chat-closed', closed);
  const label = closed ? 'Show chat' : 'Hide chat';
  setIcon(el('chat-toggle'), closed ? 'panel-left-open' : 'panel-left-close');
  el('chat-toggle').dataset.tip = label;
  el('chat-toggle').setAttribute('aria-label', label);
  try { localStorage.setItem('vdt.chat', closed ? 'closed' : 'open'); } catch { /* not remembered then */ }
  if (state.zoom === 'fit' && state.project) drawCanvas();
}
el('chat-toggle').addEventListener('click', () => foldChat(!document.body.classList.contains('chat-closed')));
try { if (localStorage.getItem('vdt.chat') === 'closed') foldChat(true); } catch { /* starts open */ }

// The project's own menu: rename, debug view, delete.
el('project-rename').addEventListener('click', () => {
  closeMenus();
  if (!state.project) return;
  el('new-form').hidden = true;
  el('rename-form').hidden = false;
  el('rename-name').value = state.project.name;
  el('rename-name').select();
});
el('rename-cancel').addEventListener('click', () => { el('rename-form').hidden = true; });
el('rename-form').addEventListener('submit', async event => {
  event.preventDefault();
  const result = await window.vdt.renameProject(el('rename-name').value);
  if (!result.ok) { el('status').textContent = result.problem; el('status').className = 'bad'; return; }
  el('rename-form').hidden = true;
  load();
});
el('project-delete').addEventListener('click', async () => {
  closeMenus();
  const result = await window.vdt.deleteProject();
  if (result.cancelled) return;
  if (!result.ok) { el('status').textContent = result.problem; el('status').className = 'bad'; return; }
  await load();
  el('status').textContent = `Moved "${result.name}" to the Trash.`;
  el('status').className = '';
});
el('toggle-debug').addEventListener('click', closeMenus);

// ---------- Flow mode: the whole flow at a glance, read-only

const FLOW_ROOM = 400; // empty room, in pixels, on every side of the flow
let flowDrawn = null;  // the graph last drawn
function plainScreens() { return state.frames.filter(f => !f.variantOf).map(f => ({ key: f.key, title: f.title, state: f.state })); }
function flowScale(graph) {
  if (state.flowZoom !== 'fit') return state.flowZoom;
  const box = el('flow');
  const k = Math.min(1, (box.clientWidth - 96) / Math.max(1, graph.width), (box.clientHeight - 176) / Math.max(1, graph.height));
  return Math.max(0.75, k); // smaller than this the names cannot be read; the rest is reached by panning
}
function drawFlow() {
  const box = el('flow');
  const graph = flowGraph(state.flow, plainScreens());
  flowDrawn = graph;
  const k = flowScale(graph);
  const scroll = { left: box.scrollLeft, top: box.scrollTop };
  const NS = 'http://www.w3.org/2000/svg';
  const size = make('div', 'flow-size');
  size.style.width = FLOW_ROOM * 2 + graph.width * k + 'px';
  size.style.height = FLOW_ROOM * 2 + graph.height * k + 'px';
  const inner = make('div', 'flow-inner');
  inner.style.left = FLOW_ROOM + 'px';
  inner.style.top = FLOW_ROOM + 'px';
  inner.style.width = graph.width + 'px';
  inner.style.height = graph.height + 'px';
  inner.style.transform = `scale(${k})`;
  const svg = document.createElementNS(NS, 'svg');
  svg.setAttribute('class', 'arrows flow-lines');
  svg.setAttribute('width', graph.width);
  svg.setAttribute('height', graph.height);
  const picked = state.selected && frameOf(state.selected.file);
  const pickedKey = picked ? (picked.variantOf || picked.key) : null;
  for (const line of graph.lines) {
    const lit = line.id === state.flowLine || (pickedKey && (line.from === pickedKey || line.to === pickedKey));
    const g = document.createElementNS(NS, 'g');
    g.setAttribute('class', 'flow-line' + (lit ? ' lit' : '') + (pickedKey || state.flowLine ? ' among' : ''));
    const hit = document.createElementNS(NS, 'path'); // a wide, unseen path: the line is thin to click
    hit.setAttribute('d', line.path);
    hit.setAttribute('class', 'hit');
    const path = document.createElementNS(NS, 'path');
    path.setAttribute('d', line.path);
    if (line.timed) path.setAttribute('class', 'timed');
    const head = document.createElementNS(NS, 'path');
    const { x, y, head: way } = line.end;
    head.setAttribute('d', way === 'right' ? `M ${x + 5} ${y} l -9 -5 l 0 10 z` : `M ${x - 5} ${y} l 9 -5 l 0 10 z`);
    g.dataset.from = line.from;
    g.dataset.to = line.to;
    head.setAttribute('class', 'head');
    g.append(hit, path, head);
    if (line.links.length > 1) {
      const dot = document.createElementNS(NS, 'circle');
      dot.setAttribute('cx', line.mid.x); dot.setAttribute('cy', line.mid.y); dot.setAttribute('r', 9);
      dot.setAttribute('class', 'count');
      const text = document.createElementNS(NS, 'text');
      text.setAttribute('x', line.mid.x); text.setAttribute('y', line.mid.y + 3.5);
      text.textContent = line.links.length;
      g.append(dot, text);
    }
    g.addEventListener('click', event => {
      event.stopPropagation();
      state.selected = null;
      state.flowLine = line.id;
      drawFlow(); drawChip(); drawSide();
    });
    svg.append(g);
  }
  inner.append(svg);
  for (const group of graph.groups) {
    const text = group.kind === 'tray'
      ? `In no link · ${group.count}`
      : `Separate flow · ${group.count} ${group.count === 1 ? 'screen' : 'screens'} · not reached from the start`;
    const label = make('div', 'flow-group', text);
    label.style.left = group.x + 'px';
    label.style.top = group.y + 'px';
    inner.append(label);
  }
  for (const node of graph.nodes) {
    const item = make('button', 'flow-node' + (node.key === pickedKey ? ' picked' : '') + (node.linked ? '' : ' unreached'));
    item.style.left = node.x + 'px';
    item.style.top = node.y + 'px';
    item.title = node.title + ' · ' + node.state;
    const name = make('span', 'title', node.title.split(' / ').slice(1).join(' / ') || node.title);
    const second = make('span', 'state', node.state);
    if (node.start) second.prepend(make('span', 'badge', 'Start'));
    item.append(name, second);
    const frame = frameByKey(node.key);
    item.addEventListener('click', event => { event.stopPropagation(); if (flowPan.moved) return; select(node.key === pickedKey ? null : { file: frame.file, id: null }); });
    item.addEventListener('dblclick', event => { event.stopPropagation(); openInCanvas(frame); });
    // Pointing at a node brings out its own lines and lets the others fade.
    item.addEventListener('mouseenter', () => {
      svg.classList.add('pointing');
      for (const g of svg.querySelectorAll('.flow-line')) g.classList.toggle('hot', g.dataset.from === node.key || g.dataset.to === node.key);
    });
    item.addEventListener('mouseleave', () => svg.classList.remove('pointing'));
    inner.append(item);
  }
  if (!graph.nodes.length) inner.append(make('p', 'quiet flow-empty', 'No screens yet. Add one in Canvas mode.'));
  size.append(inner);
  box.replaceChildren(size);
  box.scrollLeft = scroll.left;
  box.scrollTop = scroll.top;
  const links = graph.lines.reduce((sum, line) => sum + line.links.length, 0);
  el('count').textContent = `${graph.nodes.length} ${graph.nodes.length === 1 ? 'screen' : 'screens'} · ${links} ${links === 1 ? 'connection' : 'connections'}`;
  el('zoom').textContent = Math.round(k * 100) + '%';
}
// Fit: the whole flow in the middle when it fits; otherwise the start screen at the left.
function flowHome() {
  const box = el('flow'), graph = flowDrawn;
  if (!graph) return;
  const k = flowScale(graph);
  const w = graph.width * k, h = graph.height * k;
  box.scrollLeft = w <= box.clientWidth - 96 ? FLOW_ROOM - (box.clientWidth - w) / 2 : FLOW_ROOM - 48;
  box.scrollTop = h <= box.clientHeight - 176 ? FLOW_ROOM - (box.clientHeight - 80 - h) / 2 : FLOW_ROOM - 48;
}
function flowZoomTo(scale, px, py) {
  const box = el('flow');
  if (!flowDrawn) return;
  const before = flowScale(flowDrawn);
  const next = Math.max(0.25, Math.min(2, scale));
  if (Math.abs(next - before) < 0.001) return;
  if (px === undefined) { px = box.clientWidth / 2; py = box.clientHeight / 2; }
  const x = (box.scrollLeft + px - FLOW_ROOM) / before, y = (box.scrollTop + py - FLOW_ROOM) / before;
  state.flowZoom = next;
  drawFlow();
  box.scrollLeft = x * next + FLOW_ROOM - px;
  box.scrollTop = y * next + FLOW_ROOM - py;
}
function flowStep(direction) {
  if (!flowDrawn) return;
  const now = flowScale(flowDrawn);
  const options = direction > 0 ? ZOOMS.filter(z => z > now + 0.001) : ZOOMS.filter(z => z < now - 0.001).reverse();
  if (options.length) flowZoomTo(options[0]);
}
let flowPinch = null;
el('flow').addEventListener('wheel', event => {
  if (!(event.ctrlKey || event.metaKey)) return;
  event.preventDefault();
  const rect = el('flow').getBoundingClientRect();
  const first = !flowPinch;
  flowPinch = { delta: (flowPinch ? flowPinch.delta : 0) + event.deltaY, x: event.clientX - rect.left, y: event.clientY - rect.top };
  if (first) requestAnimationFrame(() => {
    const now = flowPinch;
    flowPinch = null;
    if (flowDrawn) flowZoomTo(flowScale(flowDrawn) * Math.exp(-now.delta * 0.01), now.x, now.y);
  });
}, { passive: false });
// Moving around: drag the empty part, or hold Space and drag anywhere.
const flowPan = { from: null, moved: false };
el('flow').addEventListener('mousedown', event => {
  const onEmpty = !event.target.closest('.flow-node, .flow-line');
  if (!(pan.space || event.button === 1 || (event.button === 0 && onEmpty))) return;
  event.preventDefault();
  flowPan.from = { x: event.clientX, y: event.clientY, left: el('flow').scrollLeft, top: el('flow').scrollTop };
  flowPan.moved = false;
  el('flow').classList.add('panning');
});
window.addEventListener('mousemove', event => {
  if (!flowPan.from) return;
  const dx = event.clientX - flowPan.from.x, dy = event.clientY - flowPan.from.y;
  if (Math.abs(dx) + Math.abs(dy) > 3) flowPan.moved = true;
  el('flow').scrollLeft = flowPan.from.left - dx;
  el('flow').scrollTop = flowPan.from.top - dy;
});
window.addEventListener('mouseup', () => {
  if (!flowPan.from) return;
  flowPan.from = null;
  el('flow').classList.remove('panning');
  setTimeout(() => { flowPan.moved = false; }, 0);
});
el('flow').addEventListener('click', () => { if (!flowPan.moved && (state.selected || state.flowLine)) select(null); });

// The panel in Flow mode: the links of the line that was clicked. Read-only.
function drawFlowSide() {
  const side = el('side');
  side.replaceChildren();
  const line = flowDrawn && flowDrawn.lines.find(l => l.id === state.flowLine);
  side.hidden = !line;
  if (!line) return;
  const from = frameByKey(line.from), to = frameByKey(line.to);
  const close = iconButton('x-mark', 'Close');
  close.id = 'side-close';
  close.addEventListener('click', () => select(null));
  const head = make('div', 'head');
  head.append(make('h2', '', line.links.length === 1 ? 'Connection' : `${line.links.length} connections`),
    make('span', 'quiet', `${frameLabel(from)} → ${frameLabel(to)}`));
  side.append(close, head);
  const list = make('div', 'flow-links');
  for (const link of line.links) {
    const row = make('div', 'flow-link');
    if (String(link.on).startsWith('after:')) {
      row.append(make('span', 'what', `Goes on after ${Number(link.on.slice(6))} s`), make('span', 'where', 'By itself'));
    } else {
      // The component that sends it, when the screen has been drawn; the trigger's name otherwise.
      const sender = from.screen ? emitters(from.screen).find(e => e.event === link.on) : null;
      const node = sender && findNode(from.screen, sender.id);
      row.append(make('span', 'what', node ? `${words(node.use)} · ${selectionHint(from, node)}` : words(String(link.on))), make('span', 'where', 'Tap'));
    }
    list.append(row);
  }
  side.append(list);
}

function setMode(mode, quiet) {
  if (state.mode === mode) return;
  state.mode = mode;
  document.body.classList.toggle('flow-mode', mode === 'flow');
  el('mode-canvas').setAttribute('aria-pressed', String(mode === 'canvas'));
  el('mode-flow').setAttribute('aria-pressed', String(mode === 'flow'));
  el('flow').hidden = mode !== 'flow';
  state.flowLine = null;
  if (mode === 'flow') {
    // Audit and the group are Canvas things; a picked component or option becomes its screen.
    state.showDiff = false;
    el('toggle-diff').setAttribute('aria-pressed', 'false');
    group.clear();
    const picked = state.selected && frameOf(state.selected.file);
    const screen = picked && (picked.variantOf ? frameByKey(picked.variantOf) : picked);
    state.selected = screen ? { file: screen.file, id: null } : null;
    state.flowZoom = 'fit';
    drawFlow();
    flowHome();
    const node = el('flow').querySelector('.flow-node.picked');
    if (node) node.scrollIntoView({ block: 'nearest', inline: 'nearest' });
  }
  if (quiet) return;
  drawCanvas(); // the canvas underneath kept its zoom and place; this only brings the selection up to date
  drawChip();
  drawSide();
}
// From a node to its frame: Canvas mode, the frame selected and in the middle.
function openInCanvas(frame) {
  if (!frame) return;
  setMode('canvas');
  select({ file: frame.file, id: null });
  panTo(frame);
}
el('mode-canvas').addEventListener('click', () => setMode('canvas'));
el('mode-flow').addEventListener('click', () => { if (state.project) setMode('flow'); });

el('export-mermaid').addEventListener('click', async () => {
  closeMenus();
  const graph = flowGraph(state.flow, plainScreens());
  await window.vdt.copyText(flowMermaid(graph));
  el('status').textContent = 'Flow copied as Mermaid text.';
  el('status').className = '';
});

// ---------- wiring

function toggle(button, key) {
  button.addEventListener('click', () => {
    if (key === 'showDiff' && state.mode === 'flow') return;
    state[key] = !state[key];
    button.setAttribute('aria-pressed', String(state[key]));
    drawCanvas();
    drawSide();
  });
}
toggle(el('toggle-diff'), 'showDiff');

// Light or dark for every screen of the project; the Player draws them again in that mode.
function drawAppearance() {
  const button = el('toggle-dark');
  const dark = state.appearance === 'dark';
  button.hidden = !state.darkAvailable;
  button.setAttribute('aria-pressed', dark ? 'true' : 'false');
  button.dataset.tip = dark ? 'Light mode' : 'Dark mode';
  button.setAttribute('aria-label', button.dataset.tip);
  setIcon(button, dark ? 'sun' : 'moon');
}
// The switch is instant: each frame keeps its pictures in both modes (frame.modes), drawn in the
// background, and only swaps them. A frame with no picture in the new mode yet keeps its old one
// until the Player has drawn it.
function showMode(frame, mode) {
  const pictures = frame.modes && frame.modes[mode];
  if (!pictures) return false;
  Object.assign(frame, pictures);
  return true;
}
el('toggle-dark').addEventListener('click', async () => {
  const next = state.appearance === 'dark' ? 'light' : 'dark';
  state.appearance = next;
  drawAppearance();
  for (const frame of state.frames || []) showMode(frame, next);
  drawSoon();
  if (state.play && state.play.file) drawPlay(false);
  const answer = await window.vdt.setAppearance(next);
  if (answer && answer.ok && answer.appearance !== next) {
    state.appearance = answer.appearance;
    drawAppearance();
    for (const frame of state.frames || []) showMode(frame, answer.appearance);
    drawSoon();
  }
});
toggle(el('toggle-debug'), 'debug');

el('zoom-fit').addEventListener('click', () => {
  if (state.mode === 'flow') { state.flowZoom = 'fit'; drawFlow(); flowHome(); return; }
  state.zoom = 'fit'; drawCanvas(); homeView();
});
function step(direction) {
  if (state.mode === 'flow') { flowStep(direction); return; }
  const now = scaleNow();
  const options = direction > 0 ? ZOOMS.filter(z => z > now + 0.001) : ZOOMS.filter(z => z < now - 0.001).reverse();
  if (options.length) { state.zoom = options[0]; drawCanvas(); }
}
el('zoom-in').addEventListener('click', () => step(1));
el('zoom').addEventListener('click', () => { if (state.mode === 'flow') flowZoomTo(1); else zoomTo(1); });
el('zoom-out').addEventListener('click', () => step(-1));

// The canvas has empty room on every side of the frames, so they can be dragged to the middle
// of the window or anywhere else. These are that room's left and top widths.
function stageRoom() {
  return { left: STAGE_ROOM, top: STAGE_ROOM };
}
// Puts the flow's first screen (or the first frame) near the top-left of the window, as when a
// project is opened.
function homeView() {
  const first = frameByKey(state.flow.start) || state.frames[0];
  const figure = first && first.figure;
  el('stage').scrollLeft = (figure ? figure.offsetLeft : STAGE_ROOM) - 40;
  el('stage').scrollTop = (figure ? figure.offsetTop : STAGE_ROOM) - 24;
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
  if (state.mode === 'flow') {
    if (action === 'fit') { state.flowZoom = 'fit'; drawFlow(); flowHome(); }
    else if (action === 'actual') flowZoomTo(1);
    else flowStep(action === 'in' ? 1 : -1);
    return;
  }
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
  const first = !pinch;
  pinch = { delta: (pinch ? pinch.delta : 0) + event.deltaY, x: event.clientX - rect.left, y: event.clientY - rect.top };
  if (first) requestAnimationFrame(() => {
    const now = pinch;
    pinch = null;
    zoomTo(scaleNow() * Math.exp(-now.delta * 0.01), now.x, now.y);
  });
}, { passive: false });
let pinch = null;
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
  if (event.shiftKey && event.button === 0 && onEmpty && !pan.space) { event.preventDefault(); startMarquee(event); return; }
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
window.addEventListener('resize', () => { if (state.zoom === 'fit') drawCanvas(); if (state.mode === 'flow' && state.flowZoom === 'fit') { drawFlow(); flowHome(); } });

el('chip-clear').addEventListener('click', () => select(null));
// A click on the empty canvas clears the selection. Not with Shift or Cmd held: that is someone
// picking screens for a group who missed one.
el('stage').addEventListener('click', event => { if (event.target === el('stage') && !event.shiftKey && !event.metaKey) select(null); });

async function undo() {
  if (state.mode === 'flow') return; // it would undo things Flow mode does not show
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
  // An empty project can still be talked to: the agent can pull screens from the library.
  if (!frame && !state.project) return;
  const node = frame && state.selected && state.selected.id ? findNode(frame.screen, state.selected.id) : null;
  const selection = node ? { id: state.selected.id, use: node.use, hint: selectionHint(frame, node) } : null;
  const wholeScreen = frame && state.selected && !state.selected.id && frameOf(state.selected.file) === frame;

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
  el('stop').disabled = false;
  el('stop').lastChild.textContent = 'Stop';
  state.stopping = false;
  document.body.classList.add('agent-busy');

  const result = await window.vdt.sendToAgent({ text, file: frame ? frame.file : null, selection, agentName: el('agent').value, references, at: state.mode === 'flow' ? null : freeSpot() });
  if (!state.frames.length) state.homed = false; // screens pulled into an empty project: bring them into view

  state.busy = false;
  state.activity = null;
  state.activityKind = null;
  el('send').hidden = false;
  el('stop').hidden = true;
  document.body.classList.remove('agent-busy');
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

// The agent's answer, laid out for reading: paragraphs, lists, bold, and a table as one block
// per row (the chat is too narrow for columns). Built from text nodes only, never as HTML.
function inlineText(target, text) {
  for (const part of String(text).split(/(\*\*[^*]+\*\*|`[^`]+`)/)) {
    if (!part) continue;
    if (/^\*\*[^*]+\*\*$/.test(part)) target.append(make('strong', '', part.slice(2, -2)));
    else if (/^`[^`]+`$/.test(part)) target.append(make('code', '', part.slice(1, -1)));
    else target.append(document.createTextNode(part));
  }
  return target;
}
function richText(text) {
  const box = make('div', 'rich');
  const lines = String(text).split('\n');
  let list = null;
  let para = null;
  const cellsOf = line => line.trim().replace(/^\||\|$/g, '').split('|').map(cell => cell.trim());
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i].trim();
    if (!line) { list = null; para = null; continue; }
    if (/^\|.*\|$/.test(line)) {
      list = null; para = null;
      if (/^\|[\s:|-]+\|$/.test(line)) continue;                       // the line under the header
      if (lines[i + 1] && /^\|[\s:|-]+\|$/.test(lines[i + 1].trim())) continue; // the header itself
      const cells = cellsOf(line).filter(Boolean);
      const row = make('div', 'rich-row');
      const short = cells.length > 1 && cells[0].length <= 3;          // a number or a letter in front
      if (short) row.append(make('span', 'rich-key', cells[0]));
      const rest = make('div', 'rich-cells');
      (short ? cells.slice(1) : cells).forEach((cell, index) => rest.append(inlineText(make('div', index ? 'rich-sub' : 'rich-main'), cell)));
      row.append(rest);
      box.append(row);
      continue;
    }
    const heading = line.match(/^#{1,4}\s+(.*)$/);
    if (heading) { list = null; para = null; box.append(inlineText(make('div', 'rich-head'), heading[1])); continue; }
    const item = line.match(/^(?:[-*•]|\d+[.)])\s+(.*)$/);
    if (item) {
      const ordered = /^\d/.test(line);
      if (!list || list.tagName !== (ordered ? 'OL' : 'UL')) { list = make(ordered ? 'ol' : 'ul', 'rich-list'); box.append(list); }
      list.append(inlineText(make('li'), item[1]));
      para = null;
      continue;
    }
    list = null;
    if (para) { para.append(document.createTextNode(' ')); inlineText(para, line); }
    else { para = inlineText(make('p'), line); box.append(para); }
  }
  return box;
}

// `live` is true for the answer that has just arrived: only that one can be undone from the chat.
function agentBubble(entry, reply, live) {
  reply.replaceChildren();
  if (entry.text) reply.append(richText(entry.text));
  if (entry.problem) reply.append(make('span', 'problem', entry.problem));
  // Blocked attempts are noise for a designer when the turn still succeeded; they are in the turn log.
  if (entry.denied && (state.debug || entry.problem)) reply.append(make('span', 'quiet', `${entry.denied} blocked ${entry.denied === 1 ? 'attempt' : 'attempts'} (see the turn log).`));
  for (const change of entry.changed || []) {
    const row = make('div', 'change');
    row.append(make('span', 'grow', change.option ? 'Option: ' + change.option : change.screen.split('/').map(words).join(' / ') + ' · ' + change.state));
    row.append(make('span', change.isNew ? 'badge new' : 'badge', change.pulled ? 'Pulled' : change.isNew ? 'New' : 'Changed'));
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
  if (!state.activity || state.activityKind === kind || state.stopping) return;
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
// Stopping takes a moment (the agent ends its step cleanly): say so at once.
el('stop').addEventListener('click', () => {
  if (el('stop').disabled) return;
  el('stop').disabled = true;
  el('stop').lastChild.textContent = 'Stopping…';
  if (state.activity) { state.activityKind = 'stopping'; state.activity.textContent = 'Stopping…'; }
  state.stopping = true;
  window.vdt.stopAgent();
});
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
  if ((event.key === 'Delete' || event.key === 'Backspace') && !typing && !state.play && state.mode === 'canvas' && state.selected && !state.selected.id) {
    const frame = frameOf(state.selected.file);
    if (frame) { event.preventDefault(); removeScreen(frame); }
  }
  if (event.key === 'Escape' && closeMenus()) return;
  if (event.key === 'Enter' && !typing && !state.play && state.mode === 'flow' && state.selected && el('picker').hidden && el('brief').hidden) { openInCanvas(frameOf(state.selected.file)); return; }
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
    const url = file => 'file://' + encodeURI(file).replace(/#/g, '%23') + '?t=' + Date.now();
    const pictures = {
      frames: result.frames || {},
      image: url(result.image),
      height: result.height || POINT_HEIGHT,
      slices: (result.slices || []).map(slice => ({ ...slice, image: url(slice.image) })),
    };
    const mode = result.mode || state.appearance;
    // A screen drawn again because it changed: its picture in the other mode is stale until the
    // background draws it again. Drawn only for a mode switch: the other picture still holds.
    if (!frame.modes || (mode === state.appearance && !['appearance', 'other mode', 'export', 'player restarted'].includes(result.reason))) frame.modes = {};
    frame.modes[mode] = pictures;
    if (mode !== state.appearance) {
      // The other mode, drawn in the background: kept for the switch, nothing on screen changes.
      return;
    }
    Object.assign(frame, pictures);
    frame.message = null;
    const status = el('status');
    const errors = frame.issues.filter(i => i.level === 'error').length;
    status.textContent = errors ? `${frame.title}: ${errors} ${errors === 1 ? 'problem' : 'problems'} in the file` : '';
    status.className = errors ? 'bad' : '';
  } else {
    frame.message = result.readProblem ? 'This screen file cannot be read: ' + result.readProblem : result.message;
  }
  if (state.selected && state.selected.file === frame.file && state.selected.id && !frame.frames[state.selected.id]) state.selected = null;
  drawSoon();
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
  state.positions = data.positions || {};
  state.appearance = data.appearance || 'light';
  state.darkAvailable = !!data.darkAvailable;
  drawAppearance();
  if (switched) { state.corner = null; group.clear(); if (state.mode === 'flow') setMode('canvas', true); }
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
  for (const id of ['project-menu-open', 'export', 'new-frame', 'toggle-diff', 'brief-open', 'play-open', 'mode-canvas', 'mode-flow']) el(id).disabled = !data.project;
  if (!data.project) showNewForm(true);
  drawCanvas();
  if (switched || !state.homed) { homeView(); state.homed = true; }
  if (state.mode === 'flow') drawFlow(); // the flow may have changed while it is being looked at
  drawChip();
  drawSide();
}

function showNewForm(show) {
  el('new-form').hidden = !show;
  if (show) el('rename-form').hidden = true;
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

// Export opens a list of what can be exported. One kind for now; more will be added here.
el('export-handoff').addEventListener('click', async () => {
  const button = el('export');
  closeMenus();
  button.disabled = true;
  el('status').textContent = 'Exporting…';
  el('status').className = '';
  const result = await window.vdt.exportProject();
  button.disabled = false;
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
  // A live play still running in the simulator ends with the old one: the canvas waits on it.
  if (state.play && state.play.live) window.vdt.stopLive();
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
      const next = frameByKey(timed.to);
      if (!state.play || state.play.file !== from || !next) return; // the target went away after a reload
      state.play.file = next.file;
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
  // Keep "live": without it, closing Play would leave the simulator playing and the canvas waiting.
  state.play = { file: first, history: [], live: state.play.live };
  drawPlay(true);
});
window.vdt.onCanvasChanged(load);
load();
