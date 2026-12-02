// Spike S2: read-only layer tree of one Figma frame, run through the Figma MCP's
// use_figma tool. Replace NODE_ID. Instances are treated as leaves here; use
// extract-inside-instance.js to look inside one (for example a sheet with a slot).
//
// For each layer: type, size, auto-layout settings, which fields are bound to variables,
// and for instances the component, variant, properties and overridden fields.

const NODE_ID = '27673:113341';
const root = await figma.getNodeByIdAsync(NODE_ID);
if (!root) return { error: 'node not found' };
let count = 0;
async function describe(n, depth) {
  count++;
  const o = { id: n.id, name: n.name, type: n.type, w: Math.round(n.width), h: Math.round(n.height) };
  if ('layoutMode' in n) {
    o.layout = n.layoutMode === 'NONE' ? 'none' : { mode: n.layoutMode, gap: n.itemSpacing, pad: [n.paddingTop, n.paddingRight, n.paddingBottom, n.paddingLeft] };
  }
  if (n.boundVariables) {
    const keys = Object.keys(n.boundVariables);
    if (keys.length) o.bound = keys;
  }
  if (n.type === 'TEXT') {
    o.text = n.characters.slice(0, 40);
    const sid = n.textStyleId;
    if (typeof sid === 'string' && sid) {
      const st = await figma.getStyleByIdAsync(sid);
      o.textStyle = st ? st.name : null;
    } else {
      o.textStyle = null;
    }
  }
  if (n.type === 'INSTANCE') {
    const main = await n.getMainComponentAsync();
    if (main) {
      const parent = main.parent;
      const set = parent && parent.type === 'COMPONENT_SET' ? parent : null;
      o.component = set ? set.name : main.name;
      o.variant = set ? main.name : null;
      o.remote = main.remote;
      o.key = (set || main).key;
    } else {
      o.component = null;
    }
    const props = n.componentProperties;
    o.props = {};
    for (const k of Object.keys(props)) o.props[k.split('#')[0]] = props[k].value;
    const ov = n.overrides || [];
    o.overrideCount = ov.length;
    o.overriddenFields = [...new Set(ov.flatMap(x => x.overriddenFields))].slice(0, 14);
    return o;
  }
  if ('children' in n && depth < 8) {
    o.children = [];
    for (const c of n.children) {
      if (c.visible === false) continue;
      o.children.push(await describe(c, depth + 1));
    }
  }
  return o;
}
const tree = await describe(root, 0);
const json = JSON.stringify(tree);
return { nodes: count, bytes: json.length, tree: json.length < 45000 ? tree : null };
