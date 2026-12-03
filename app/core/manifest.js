// The components a product can use, read from the manifests: foundation primitives, the
// design systems the product extends, then the product's own (which win on a name clash).
// The same order as tools/vdt uses.

const fs = require('node:fs');
const path = require('node:path');

function readJSON(file) {
  return JSON.parse(fs.readFileSync(file, 'utf8'));
}

/** { name: { props, overridable, events, description, source, primitive, layout } } */
function loadComponents(designSystemDir, productName) {
  const productFile = path.join(designSystemDir, 'products', productName, 'product.json');
  if (!fs.existsSync(productFile)) return {};
  const product = readJSON(productFile);
  const out = {};
  const add = (entry, source) => {
    out[entry.name] = {
      props: entry.props || {},
      overridable: entry.overridable || {},
      events: entry.events || [],
      description: entry.description || '',
      primitive: !!entry.primitive,
      layout: !!entry.layout,
      source,
    };
  };
  const addFolder = (dir, source) => {
    if (!fs.existsSync(dir)) return;
    for (const name of fs.readdirSync(dir).filter(n => n.endsWith('.json')).sort()) add(readJSON(path.join(dir, name)), source);
  };
  for (const layer of product.extends || []) {
    if (layer === 'foundation') {
      const file = path.join(designSystemDir, 'foundation', 'primitives.json');
      if (fs.existsSync(file)) for (const entry of readJSON(file).components) add(entry, 'foundation');
    } else {
      addFolder(path.join(designSystemDir, 'systems', layer, 'components'), layer);
    }
  }
  addFolder(path.join(designSystemDir, 'products', productName, 'components'), productName);
  return out;
}

module.exports = { loadComponents };
