// Spike S2: read-only look inside one instance (for example ds-sheet), descending through
// slots and nested instances. Icons and other instances up to 32 x 32 are not opened.
// Replace NODE_ID. Compact keys: n name, t type, w/h size, l layout, c component,
// v variant, k children.

const NODE_ID = '27673:113438';
const root = await figma.getNodeByIdAsync(NODE_ID);
if (!root) return { error: 'node not found' };
let count = 0;
let capped = false;
async function describe(n, depth) {
  count++;
  const o = { n: n.name, t: n.type, w: Math.round(n.width), h: Math.round(n.height) };
  if ('layoutMode' in n && n.layoutMode !== 'NONE') o.l = n.layoutMode[0] + ' gap' + n.itemSpacing + ' pad' + [n.paddingTop, n.paddingRight, n.paddingBottom, n.paddingLeft].join(',');
  if (n.type === 'TEXT') {
    o.text = n.characters.slice(0, 32);
    const sid = n.textStyleId;
    if (typeof sid === 'string' && sid) { const st = await figma.getStyleByIdAsync(sid); o.style = st ? st.name : null; }
    return o;
  }
  let isInstance = false;
  if (n.type === 'INSTANCE') {
    isInstance = true;
    const main = await n.getMainComponentAsync();
    if (main) {
      const parent = main.parent;
      const set = parent && parent.type === 'COMPONENT_SET' ? parent : null;
      o.c = set ? set.name : main.name;
      if (set) o.v = main.name;
      o.remote = main.remote;
    }
  }
  if (n.type === 'VECTOR' || n.type === 'BOOLEAN_OPERATION' || n.type === 'ELLIPSE' || n.type === 'RECTANGLE' || n.type === 'LINE') return o;
  if (isInstance && (n.width <= 32 && n.height <= 32)) return o;
  if ('children' in n && depth < 9) {
    if (count > 260) { capped = true; return o; }
    const kids = [];
    for (const c of n.children) {
      if (c.visible === false) continue;
      kids.push(await describe(c, depth + 1));
    }
    if (kids.length) o.k = kids;
  }
  return o;
}
const tree = await describe(root, 0);
const json = JSON.stringify(tree);
return { nodes: count, capped, bytes: json.length, tree: json.length < 30000 ? tree : null };
