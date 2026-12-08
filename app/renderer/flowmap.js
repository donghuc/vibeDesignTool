// Flow mode's picture of a project's flow: where each screen's node sits and which lines join
// them. Worked out from the flow and the list of screens every time; nothing is stored.
// Used by the window (as plain functions) and by the tests (through module.exports).

const FLOW = { W: 200, H: 56, GAP_X: 64, GAP_Y: 24, GROUP_GAP: 72, LABEL: 28, LANE: 12 };

/**
 * screens: [{ key, title, state }] (plain screens, in project order). flow: { start, links }.
 * Returns { nodes, lines, start, width, height, groups } with positions in flow points.
 * Screens joined by links form a chain, and each chain is a band of its own, one under the
 * other: the start's chain first, then the others in project order. Inside a band, columns run
 * left to right by the shortest way from the band's first screen, and the screens of a column
 * are put in the order that makes the fewest lines cross. A line that would pass behind a node,
 * and every line that goes back, runs in a lane of its own above or below its band. Screens in
 * no link at all sit in a tray at the bottom. The same flow always gives the same picture.
 * A node's "reached" says whether playing from the start can get to it.
 */
function flowGraph(flow, screens) {
  const byKey = new Map(screens.map(s => [s.key, s]));
  const place = new Map(screens.map((s, i) => [s.key, i]));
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
  const out = new Map(), into = new Map(), beside = new Map();
  const add = (map, key, value) => { if (!map.has(key)) map.set(key, []); map.get(key).push(value); };
  for (const line of lines) {
    add(out, line.from, line.to); add(into, line.to, line.from);
    add(beside, line.from, line.to); add(beside, line.to, line.from);
  }
  const start = flow && byKey.has(flow.start) ? flow.start : (screens[0] ? screens[0].key : null);
  // What playing from the start can get to.
  const reached = new Set(start ? [start] : []);
  for (const queue = start ? [start] : []; queue.length;) {
    for (const next of out.get(queue.shift()) || []) if (!reached.has(next)) { reached.add(next); queue.push(next); }
  }
  // Chains: screens joined by links in either direction. The start is a chain even on its own.
  const chainOf = new Map();
  const chains = [];
  const grow = first => {
    const keys = [first];
    chainOf.set(first, chains.length);
    for (let i = 0; i < keys.length; i++) {
      for (const other of beside.get(keys[i]) || []) if (!chainOf.has(other)) { chainOf.set(other, chains.length); keys.push(other); }
    }
    chains.push(keys.sort((p, q) => place.get(p) - place.get(q)));
  };
  if (start) grow(start);
  for (const s of screens) if (!chainOf.has(s.key) && beside.has(s.key)) grow(s.key);
  const tray = screens.filter(s => !chainOf.has(s.key));

  const stepX = FLOW.W + FLOW.GAP_X, stepY = FLOW.H + FLOW.GAP_Y;
  const nodes = [];
  const groups = [];
  const at = new Map();
  let width = 1 * stepX - FLOW.GAP_X;
  let cursor = 0;

  chains.forEach((keys, index) => {
    const inChain = new Set(keys);
    const mine = lines.filter(l => inChain.has(l.from));
    // Columns: from the start (or the first screen nothing leads to), then from every screen
    // that leads into what is already placed, one column before the screen it leads to.
    const column = new Map();
    const walk = (first, c) => {
      column.set(first, c);
      for (const queue = [first]; queue.length;) {
        const key = queue.shift();
        for (const next of out.get(key) || []) if (!column.has(next)) { column.set(next, column.get(key) + 1); queue.push(next); }
      }
    };
    const firsts = [
      ...(inChain.has(start) ? [start] : []),
      ...keys.filter(key => !(into.get(key) || []).length),
      ...keys,
    ];
    for (const key of firsts) {
      if (column.has(key)) continue;
      const ahead = (out.get(key) || []).filter(next => column.has(next)).map(next => column.get(next));
      walk(key, ahead.length ? Math.max(0, Math.min(...ahead) - 1) : 0);
    }
    const columns = [];
    for (const key of keys) (columns[column.get(key)] = columns[column.get(key)] || []).push(key);
    for (let c = 0; c < columns.length; c++) columns[c] = columns[c] || [];
    // The start stays first in its column.
    if (inChain.has(start)) columns[0].sort((p, q) => (q === start) - (p === start));
    // Fewer crossings: a few passes that put each screen near the middle of the screens it is
    // joined to in the columns before it, then the columns after it.
    const spot = new Map();
    columns.forEach(col => col.forEach((key, r) => spot.set(key, r - (col.length - 1) / 2)));
    const joined = (key, earlier) => mine.concat(lines.filter(l => inChain.has(l.to) && !mine.includes(l)))
      .filter(l => l.from === key || l.to === key)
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
        columns[c].sort((p, q) => pull.get(p).at - pull.get(q).at || pull.get(p).was - pull.get(q).was);
        columns[c].forEach((key, r) => spot.set(key, r - (columns[c].length - 1) / 2));
      }
    }
    const tallest = Math.max(1, ...columns.map(col => col.length));
    const bandHeight = tallest * stepY - FLOW.GAP_Y;
    const band = [];
    columns.forEach((col, c) => col.forEach((key, r) => {
      const s = byKey.get(key);
      const node = { key, title: s.title, state: s.state, reached: reached.has(key), linked: true, start: key === start, band: index,
        x: c * stepX, y: (bandHeight - (col.length * stepY - FLOW.GAP_Y)) / 2 + r * stepY };
      band.push(node); at.set(key, node);
    }));
    width = Math.max(width, columns.length * stepX - FLOW.GAP_X);

    // The way each line runs. To the right, and nothing in the way: a curve from side to side.
    // In the way of a node, or going back: out into the gap beside the node, along a lane above
    // the band (to the right) or below it (back), and in from the left. The gaps between columns
    // and the lanes have no nodes in them, so no line is hidden.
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
        if (band.some(n => n !== a && n !== b && x > n.x - 6 && x < n.x + FLOW.W + 6 && y > n.y - 6 && y < n.y + FLOW.H + 6)) return true;
      }
      return false;
    };
    for (const line of mine) {
      const a = at.get(line.from), b = at.get(line.to);
      if (b.x > a.x && !blocked(a, b)) line.way = 'curve';
      else if (b.x === a.x) line.way = 'loop';
      else line.way = b.x > a.x ? 'top' : 'bottom';
    }
    // Lanes: lines that do not overlap share one; the shorter the line, the nearer to the nodes.
    const span = line => { const a = at.get(line.from), b = at.get(line.to); return [Math.min(a.x, b.x), Math.max(a.x, b.x) + FLOW.W]; };
    const lanesOf = way => {
      const ends = [];
      for (const line of mine.filter(l => l.way === way).sort((p, q) => (span(p)[1] - span(p)[0]) - (span(q)[1] - span(q)[0]))) {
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
    // A chain apart from the start's gets a name above it.
    if (index > 0) {
      cursor += FLOW.GROUP_GAP;
      groups.push({ x: 0, y: cursor, count: keys.length, kind: 'chain' });
      cursor += FLOW.LABEL;
    }
    const nodesTop = cursor + topRoom;
    for (const node of band) { node.y += nodesTop; nodes.push(node); }
    const nodesBottom = nodesTop + bandHeight;
    for (const line of mine) {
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
        const y = line.way === 'top' ? nodesTop - 16 - line.lane * FLOW.LANE : nodesBottom + 16 + line.lane * FLOW.LANE;
        const ay = a.y + FLOW.H / 2 + (line.way === 'top' ? -12 : 12), by = b.y + FLOW.H / 2 + (line.way === 'top' ? -12 : 12);
        const leave = a.x + FLOW.W + shift, back = b.x - shift;
        line.path = rounded([[a.x + FLOW.W, ay], [leave, ay], [leave, y], [back, y], [back, by], [b.x - 5, by]]);
        line.end = { x: b.x - 5, y: by, head: 'right' };
        line.mid = { x: (leave + back) / 2, y };
      }
    }
    cursor = nodesBottom + bottomRoom;
  });

  // Screens in no link: a tray of their own, in rows, with no lines.
  if (tray.length) {
    const perRow = Math.max(4, Math.floor((width + FLOW.GAP_X) / stepX));
    if (chains.length) cursor += FLOW.GROUP_GAP;
    groups.push({ x: 0, y: cursor, count: tray.length, kind: 'tray' });
    cursor += FLOW.LABEL;
    tray.forEach((s, i) => {
      const node = { key: s.key, title: s.title, state: s.state, reached: false, linked: false, start: false, band: -1,
        x: (i % perRow) * stepX, y: cursor + Math.floor(i / perRow) * stepY };
      nodes.push(node); at.set(s.key, node);
    });
    width = Math.max(width, Math.min(tray.length, perRow) * stepX - FLOW.GAP_X);
    cursor += Math.ceil(tray.length / perRow) * stepY - FLOW.GAP_Y;
  }
  return { nodes, lines, start, width, height: cursor, groups };
}

function rounded(points) {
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
