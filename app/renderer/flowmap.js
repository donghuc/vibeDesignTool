// Flow mode's picture of a project's flow: where each screen's node sits and which lines join
// them. Worked out from the flow and the list of screens every time; nothing is stored.
// Used by the window (as plain functions) and by the tests (through module.exports).

const FLOW = { W: 200, H: 56, GAP_X: 64, GAP_Y: 24, GROUP_GAP: 72, LABEL: 28, LANE: 12 };

/**
 * screens: [{ key, title, state }] (plain screens, in project order). flow: { start, links }.
 * Returns { nodes, lines, start, width, height, group } with positions in flow points.
 * Columns run left to right by the shortest way from the start screen; inside a column the
 * screens are put in the order that makes the fewest lines cross. A line that would pass behind
 * a node, and every line that goes back, runs in a lane of its own above or below the nodes. Screens that cannot be reached from the start
 * sit in their own group underneath. The same flow always gives the same picture.
 */
function flowGraph(flow, screens) {
  const byKey = new Map(screens.map(s => [s.key, s]));
  // One line per pair and direction; links to screens that are gone are left out, as on the canvas.
  const pairs = new Map();
  for (const link of (flow && flow.links) || []) {
    if (!byKey.has(link.from) || !byKey.has(link.to)) continue;
    const id = link.from + '\n' + link.to;
    if (!pairs.has(id)) pairs.set(id, { id, from: link.from, to: link.to, links: [] });
    pairs.get(id).links.push(link);
  }
  const lines = [...pairs.values()];
  for (const line of lines) {
    // Dotted only when every link of the pair is one that goes on by itself.
    line.timed = line.links.every(l => String(l.on).startsWith('after:'));
  }
  const out = new Map();
  for (const line of lines) { if (!out.has(line.from)) out.set(line.from, []); out.get(line.from).push(line.to); }

  const start = flow && byKey.has(flow.start) ? flow.start : (screens[0] ? screens[0].key : null);
  const column = new Map();
  const columns = [];
  if (start) {
    column.set(start, 0);
    const queue = [start];
    while (queue.length) {
      const key = queue.shift();
      const c = column.get(key);
      (columns[c] = columns[c] || []).push(key);
      for (const next of out.get(key) || []) if (!column.has(next)) { column.set(next, c + 1); queue.push(next); }
    }
  }
  // Fewer crossings: a few passes that put each screen near the middle of the screens it is
  // joined to in the columns before it, then the columns after it.
  const spot = new Map();
  const setSpots = () => columns.forEach(keys => keys.forEach((key, r) => spot.set(key, r - (keys.length - 1) / 2)));
  setSpots();
  const joined = (key, earlier) => lines
    .filter(l => (l.from === key || l.to === key) && column.has(l.from) && column.has(l.to))
    .map(l => (l.from === key ? l.to : l.from))
    .filter(other => (earlier ? column.get(other) < column.get(key) : column.get(other) > column.get(key)));
  for (let pass = 0; pass < 4; pass++) {
    const earlier = pass % 2 === 0;
    const order = earlier ? columns.map((_c, i) => i) : columns.map((_c, i) => columns.length - 1 - i);
    for (const c of order) {
      const pull = new Map(columns[c].map((key, r) => {
        const others = joined(key, earlier);
        return [key, { at: others.length ? others.reduce((sum, o) => sum + spot.get(o), 0) / others.length : spot.get(key), was: r }];
      }));
      columns[c].sort((a, b) => pull.get(a).at - pull.get(b).at || pull.get(a).was - pull.get(b).was);
      columns[c].forEach((key, r) => spot.set(key, r - (columns[c].length - 1) / 2));
    }
  }
  const tallest = Math.max(1, ...columns.map(c => c.length));
  const stepX = FLOW.W + FLOW.GAP_X, stepY = FLOW.H + FLOW.GAP_Y;
  const mainHeight = tallest * stepY - FLOW.GAP_Y;
  const nodes = [];
  columns.forEach((keys, c) => keys.forEach((key, r) => {
    const s = byKey.get(key);
    nodes.push({ key, title: s.title, state: s.state, reached: true, start: key === start,
      x: c * stepX, y: (mainHeight - (keys.length * stepY - FLOW.GAP_Y)) / 2 + r * stepY });
  }));
  let width = Math.max(1, columns.length) * stepX - FLOW.GAP_X;
  let height = start ? mainHeight : 0;
  // The screens nothing leads to from the start: a group of their own, in rows.
  const rest = screens.filter(s => !column.has(s.key));
  let group = null;
  if (rest.length) {
    const perRow = Math.max(4, Math.floor((width + FLOW.GAP_X) / stepX));
    const top = height + (start ? FLOW.GROUP_GAP : 0);
    group = { x: 0, y: top, count: rest.length };
    rest.forEach((s, i) => nodes.push({ key: s.key, title: s.title, state: s.state, reached: false, start: false,
      x: (i % perRow) * stepX, y: top + FLOW.LABEL + Math.floor(i / perRow) * stepY }));
    width = Math.max(width, Math.min(rest.length, perRow) * stepX - FLOW.GAP_X);
    height = top + FLOW.LABEL + Math.ceil(rest.length / perRow) * stepY - FLOW.GAP_Y;
  }
  const at = new Map(nodes.map(n => [n.key, n]));
  // The way each line runs. To the right, and nothing in the way: a curve from side to side.
  // In the way of a node, or going back: out into the gap beside the node, along a lane above
  // the nodes (to the right) or below them (back, or from the unreached group), and in from the
  // left. The gaps between columns and the lanes have no nodes in them, so no line is hidden.
  const curve = (a, b) => {
    const x1 = a.x + FLOW.W, y1 = a.y + FLOW.H / 2, x2 = b.x - 5, y2 = b.y + FLOW.H / 2;
    const bend = Math.max(36, (x2 - x1) / 2);
    return { x1, y1, x2, y2, c1: [x1 + bend, y1], c2: [x2 - bend, y2] };
  };
  const blocked = (a, b) => {
    const c = curve(a, b);
    for (let i = 1; i < 24; i++) {
      const t = i / 24, u = 1 - t;
      const x = u * u * u * c.x1 + 3 * u * u * t * c.c1[0] + 3 * u * t * t * c.c2[0] + t * t * t * c.x2;
      const y = u * u * u * c.y1 + 3 * u * u * t * c.c1[1] + 3 * u * t * t * c.c2[1] + t * t * t * c.y2;
      if (nodes.some(n => n !== a && n !== b && x > n.x - 6 && x < n.x + FLOW.W + 6 && y > n.y - 6 && y < n.y + FLOW.H + 6)) return true;
    }
    return false;
  };
  for (const line of lines) {
    const a = at.get(line.from), b = at.get(line.to);
    if (a.reached !== b.reached && b.x !== a.x) line.way = 'bottom'; // from the unreached group: the lane between it and the flow
    else if (b.x > a.x && !blocked(a, b)) line.way = 'curve';
    else if (b.x === a.x) line.way = 'loop';
    else line.way = b.x > a.x && a.reached && b.reached ? 'top' : 'bottom';
  }
  // Lanes: lines that do not overlap share one; the shorter the line, the nearer to the nodes.
  const span = line => { const a = at.get(line.from), b = at.get(line.to); return [Math.min(a.x, b.x), Math.max(a.x, b.x) + FLOW.W]; };
  const lanesOf = way => {
    const ends = [];
    for (const line of lines.filter(l => l.way === way).sort((p, q) => (span(p)[1] - span(p)[0]) - (span(q)[1] - span(q)[0]))) {
      const [from, to] = span(line);
      let lane = ends.findIndex(taken => taken.every(([f, t]) => to < f || from > t));
      if (lane < 0) { lane = ends.length; ends.push([]); }
      ends[lane].push([from, to]);
      line.lane = lane;
    }
    return ends.length;
  };
  const top = lanesOf('top'), bottom = lanesOf('bottom');
  const topRoom = top ? top * FLOW.LANE + 16 : 0, bottomRoom = bottom ? bottom * FLOW.LANE + 16 : 0;
  // Make the room: everything moves down by the top lanes, the group by the bottom lanes too.
  for (const n of nodes) n.y += topRoom + (n.reached ? 0 : bottomRoom);
  if (group) group.y += topRoom + bottomRoom;
  height += topRoom + bottomRoom;
  const mainBottom = topRoom + (start ? mainHeight : 0);
  const rounded = points => {
    const pts = points.filter((p, i) => i === 0 || p[0] !== points[i - 1][0] || p[1] !== points[i - 1][1]);
    let d = `M ${pts[0][0]} ${pts[0][1]}`;
    for (let i = 1; i < pts.length - 1; i++) {
      const [px, py] = pts[i - 1], [x, y] = pts[i], [nx, ny] = pts[i + 1];
      const inLen = Math.hypot(x - px, y - py), outLen = Math.hypot(nx - x, ny - y);
      const r = Math.min(10, inLen / 2, outLen / 2);
      d += ` L ${x - (x - px) / inLen * r} ${y - (y - py) / inLen * r} Q ${x} ${y}, ${x + (nx - x) / outLen * r} ${y + (ny - y) / outLen * r}`;
    }
    const last = pts[pts.length - 1];
    return d + ` L ${last[0]} ${last[1]}`;
  };
  for (const line of lines) {
    const a = at.get(line.from), b = at.get(line.to);
    if (line.way === 'curve') {
      const c = curve(a, b);
      line.path = `M ${c.x1} ${c.y1} C ${c.c1[0]} ${c.c1[1]}, ${c.c2[0]} ${c.c2[1]}, ${c.x2} ${c.y2}`;
      line.end = { x: c.x2, y: c.y2, head: 'right' };
      line.mid = { x: (c.x1 + 3 * c.c1[0] + 3 * c.c2[0] + c.x2) / 8, y: (c.y1 + 3 * c.c1[1] + 3 * c.c2[1] + c.y2) / 8 };
    } else if (line.way === 'loop') {
      const down = b.y > a.y;
      const x1 = a.x + FLOW.W, y1 = a.y + FLOW.H / 2 + (down ? 10 : -10), x2 = b.x + FLOW.W + 5, y2 = b.y + FLOW.H / 2 + (down ? -10 : 10);
      line.path = `M ${x1} ${y1} C ${x1 + 44} ${y1}, ${x2 + 44} ${y2}, ${x2} ${y2}`;
      line.end = { x: x2, y: y2, head: 'left' };
      line.mid = { x: (x1 + x2) / 2 + 33, y: (y1 + y2) / 2 };
    } else {
      const shift = 12 + (line.lane % 5) * 7;
      const y = line.way === 'top' ? topRoom - 16 - line.lane * FLOW.LANE : mainBottom + 16 + line.lane * FLOW.LANE;
      const ay = a.y + FLOW.H / 2 + (line.way === 'top' ? -12 : 12), by = b.y + FLOW.H / 2 + (line.way === 'top' ? -12 : 12);
      const out = a.x + FLOW.W + shift, back = b.x - shift;
      line.path = rounded([[a.x + FLOW.W, ay], [out, ay], [out, y], [back, y], [back, by], [b.x - 5, by]]);
      line.end = { x: b.x - 5, y: by, head: 'right' };
      line.mid = { x: (out + back) / 2, y };
    }
  }
  return { nodes, lines, start, width, height, group };
}

/** The flow as Mermaid text: screens and directions only. */
function flowMermaid(graph) {
  const ids = new Map(graph.nodes.map((n, i) => [n.key, 'n' + (i + 1)]));
  const label = n => (n.title + ' · ' + n.state).replace(/"/g, '#quot;');
  const rows = ['flowchart LR'];
  for (const n of graph.nodes) rows.push(n.start ? `  ${ids.get(n.key)}(["${label(n)}"])` : `  ${ids.get(n.key)}["${label(n)}"]`);
  for (const line of graph.lines) rows.push(`  ${ids.get(line.from)} ${line.timed ? '-.->' : '-->'} ${ids.get(line.to)}`);
  return rows.join('\n') + '\n';
}

if (typeof module !== 'undefined') module.exports = { flowGraph, flowMermaid, FLOW };
