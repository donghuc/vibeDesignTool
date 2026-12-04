#!/usr/bin/env node
// vdt: the command the agent and the app use for local checks.
//
//   node tools/vdt/vdt.mjs validate <screen.json> [more.json ...] [--json] [--design-system <dir>]
//
// Checks a screen file against the product's component manifest. Exit code 0 when there
// are no errors (warnings are allowed), 1 when there are errors, 2 for a usage problem.

import { readFileSync, readdirSync, existsSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));
const REPO = resolve(HERE, '..', '..');

function readJSON(path) {
  return JSON.parse(readFileSync(path, 'utf8'));
}

function loadRegistry(dsDir, productName) {
  const productPath = join(dsDir, 'products', productName, 'product.json');
  if (!existsSync(productPath)) return null;
  const product = readJSON(productPath);
  const registry = new Map();
  const add = (entry, source) => registry.set(entry.name, { ...entry, source });
  for (const layer of product.extends || []) {
    if (layer === 'foundation') {
      const file = join(dsDir, 'foundation', 'primitives.json');
      if (existsSync(file)) for (const entry of readJSON(file).components) add(entry, 'foundation');
    } else {
      const dir = join(dsDir, 'systems', layer, 'components');
      if (existsSync(dir)) for (const f of readdirSync(dir).filter(n => n.endsWith('.json'))) add(readJSON(join(dir, f)), layer);
    }
  }
  // A product's own components come last, so they take the place of a global one with the same name.
  const own = join(dsDir, 'products', productName, 'components');
  if (existsSync(own)) for (const f of readdirSync(own).filter(n => n.endsWith('.json'))) add(readJSON(join(own, f)), productName);
  return { product, registry };
}

// The product's icon sources, in order; later sources win. Null when no pack has been built.
function loadIcons(dsDir, product) {
  const names = new Set();
  let found = false;
  for (const source of product.icons || []) {
    const file = join(dsDir, source, 'icons.json');
    if (!existsSync(file)) continue;
    found = true;
    for (const name of Object.keys(readJSON(file).icons || {})) names.add(name);
  }
  return found ? names : null;
}

function loadTokens() {
  const file = join(REPO, 'tools', 'token-generator', 'out', 'resolved-kinsense-light.json');
  if (!existsSync(file)) return null;
  const t = readJSON(file);
  const known = new Set();
  for (const k of Object.keys(t.spacing || {})) known.add('spacing.' + k);
  for (const k of Object.keys(t.radius || {})) known.add('radius.' + k);
  for (const k of Object.keys(t.textStyles || {})) known.add('typography.' + k);
  for (const k of Object.keys(t.sem || {})) known.add(k);
  for (const k of Object.keys(t.ramps || {})) known.add(k);
  return known;
}

const PLACEHOLDER = /\{([^}]+)\}/g;
const RESERVED = new Set(['id', 'use', 'each', 'children', 'slots', 'on', 'overrides', 'x', 'y']);
const ACTIONS = new Set(['present', 'dismiss', 'set', 'toggle', 'emit']);

function lookup(data, path) {
  let value = data;
  for (const part of path) {
    if (Array.isArray(value)) {
      if (part === 'count') return value.length;
      value = value[Number(part)];
    } else if (value && typeof value === 'object') {
      value = value[part];
    } else {
      return undefined;
    }
  }
  return value;
}

function validateScreen(file, dsDir, tokens) {
  const issues = [];
  const error = (path, message) => issues.push({ level: 'error', path, message });
  const warn = (path, message) => issues.push({ level: 'warning', path, message });

  let screen;
  try {
    screen = readJSON(file);
  } catch (e) {
    error('', `not valid JSON: ${e.message}`);
    return issues;
  }

  for (const key of ['schema', 'screen', 'state', 'product', 'platform', 'mode', 'body']) {
    if (screen[key] === undefined) error(key, 'missing');
  }
  if (screen.mode !== undefined && !['system', 'freestyle'].includes(screen.mode)) error('mode', `must be "system" or "freestyle", found "${screen.mode}"`);
  if (screen.body !== undefined && !Array.isArray(screen.body)) error('body', 'must be a list of nodes');
  if (issues.some(i => i.level === 'error')) return issues;

  const loaded = loadRegistry(dsDir, screen.product);
  if (!loaded) {
    error('product', `unknown product "${screen.product}"`);
    return issues;
  }
  const { product, registry } = loaded;
  const icons = loadIcons(dsDir, product);
  if (!(product.platforms || []).includes(screen.platform)) error('platform', `product "${screen.product}" does not list platform "${screen.platform}"`);

  const freestyle = screen.mode === 'freestyle';
  const productOverridesPath = join(dsDir, 'products', screen.product, 'overrides', 'components.json');

  const data = screen.data || {};
  const seenIds = new Set();

  function checkText(path, value, item) {
    for (const match of String(value).matchAll(PLACEHOLDER)) {
      const parts = match[1].split('.');
      if (parts[0] === 'item') {
        if (item === undefined) error(path, `"{${match[1]}}" is used outside a repeated node`);
        else if (item !== null && lookup(item, parts.slice(1)) === undefined) warn(path, `"{${match[1]}}" is not in every item of the list`);
      } else if (lookup(data, parts) === undefined) {
        error(path, `"{${match[1]}}" is not in the screen's data`);
      }
    }
  }

  function checkToken(path, value, def) {
    if (typeof value === 'number') {
      if (!freestyle) warn(path, `literal ${value}; use a token in system mode`);
      return;
    }
    if (typeof value !== 'string') { error(path, 'must be a token name or a number'); return; }
    if (/^#[0-9a-fA-F]{3,8}$/.test(value)) {
      if (!freestyle) warn(path, `literal colour ${value}; use a token in system mode`);
      return;
    }
    if (def.group && !value.startsWith(def.group + '.')) error(path, `"${value}" is not a ${def.group} token`);
    else if (tokens && !tokens.has(value)) error(path, `unknown token "${value}"`);
  }

  function checkProp(path, name, value, def, item) {
    switch (def.type) {
      case 'text':
        if (typeof value !== 'string' && typeof value !== 'number') error(path, 'must be text');
        else checkText(path, value, item);
        break;
      case 'boolean':
        if (typeof value !== 'boolean') error(path, 'must be true or false');
        break;
      case 'number':
        if (typeof value !== 'number') error(path, 'must be a number');
        break;
      case 'enum':
        if (typeof value === 'string' && value.includes('{')) checkText(path, value, item);
        else if (!def.values.includes(value)) error(path, `"${value}" is not one of: ${def.values.join(', ')}`);
        break;
      case 'icon':
      case 'image':
        if (typeof value !== 'string' || value === '') error(path, `must be the name of an ${def.type}`);
        else {
          checkText(path, value, item);
          if (def.type === 'icon' && icons && !value.includes('{') && !icons.has(value)) error(path, `icon "${value}" is not in the product's icon sources`);
        }
        break;
      case 'length':
        if (typeof value === 'string' && !/^(spacing|radius)\./.test(value)) error(path, `"${value}" is not a spacing or radius token`);
        else checkToken(path, value, {});
        break;
      case 'token':
        checkToken(path, value, def);
        break;
      default:
        error(path, `manifest uses unknown prop type "${def.type}"`);
    }
  }

  // What sits behind the screen: a top-to-bottom fade. Optional.
  if (screen.background !== undefined) {
    const bg = screen.background;
    if (!bg || typeof bg !== 'object' || Array.isArray(bg)) error('background', 'must be an object with "top", and optionally "bottom" and "end"');
    else {
      for (const key of Object.keys(bg)) if (!['top', 'bottom', 'end'].includes(key)) error(`background.${key}`, 'unknown key (use "top", "bottom", "end")');
      if (bg.top === undefined) error('background.top', 'missing');
      for (const key of ['top', 'bottom']) if (bg[key] !== undefined) checkToken(`background.${key}`, bg[key], {});
      if (bg.end !== undefined && (typeof bg.end !== 'number' || bg.end <= 0 || bg.end > 1)) error('background.end', 'must be a number above 0 and up to 1');
    }
  }

  function checkNodes(nodes, parentPath, item, allowed, slotName, parentUse) {
    if (!Array.isArray(nodes)) { error(parentPath, 'must be a list of nodes'); return; }
    nodes.forEach((node, index) => {
      const here = `${parentPath}[${index}]`;
      if (!node || typeof node !== 'object') { error(here, 'must be a node'); return; }
      if (typeof node.id !== 'string' || node.id === '') error(here, 'node has no id');
      if (typeof node.use !== 'string') { error(here, 'node has no "use"'); return; }
      const path = node.id ? `${parentPath ? parentPath + '/' : ''}${node.id}` : here;
      if (node.id) {
        if (seenIds.has(path)) error(path, 'duplicate id among siblings');
        seenIds.add(path);
      }

      const entry = registry.get(node.use);
      if (!entry) { error(path, `unknown component "${node.use}" for product "${screen.product}"`); return; }
      if (entry.platforms && !entry.platforms.includes(screen.platform)) error(path, `"${node.use}" is not available on ${screen.platform}`);
      if (entry.primitive && !entry.layout && !freestyle) warn(path, `"${node.use}" is a primitive: not in the design system`);
      if (allowed && !allowed.includes(node.use)) error(path, `slot "${slotName}" does not accept "${node.use}" (accepts: ${allowed.join(', ')})`);

      let nodeItem = item;
      if (node.each !== undefined) {
        const list = lookup(data, String(node.each).split('.'));
        if (!Array.isArray(list)) error(path, `"each": "${node.each}" is not a list in the screen's data`);
        nodeItem = Array.isArray(list) && list.length ? list[0] : null;
        if (Array.isArray(list)) {
          // Check placeholders against every item, not only the first.
          nodeItem = { __all: list };
        }
      }
      const itemFor = nodeItem && nodeItem.__all ? mergeItems(nodeItem.__all) : nodeItem;

      const props = entry.props || {};
      for (const [name, value] of Object.entries(node)) {
        if (RESERVED.has(name)) continue;
        if (!props[name]) { error(`${path}.${name}`, `"${node.use}" has no prop "${name}"`); continue; }
        checkProp(`${path}.${name}`, name, value, props[name], itemFor);
      }
      for (const [name, def] of Object.entries(props)) {
        if (def.required && node[name] === undefined) error(path, `"${node.use}" needs "${name}"`);
      }

      // Placement: x and y belong to a child of "Free"; a top-level Sheet may carry y (where its top sits).
      for (const key of ['x', 'y']) {
        if (node[key] === undefined) continue;
        const ok = parentUse === 'Free' || parentUse === 'Overlay' || (parentUse === undefined && parentPath === '' && node.use === 'Sheet' && key === 'y');
        if (!ok) error(`${path}.${key}`, `"${key}" is only for a child of "Free"`);
        else if (typeof node[key] !== 'number') error(`${path}.${key}`, 'must be a number of points');
      }
      // Instance overrides: values the design changes on this one instance. Allowed, and flagged as drift.
      if (node.overrides !== undefined) {
        if (!node.overrides || typeof node.overrides !== 'object' || Array.isArray(node.overrides)) error(`${path}.overrides`, 'must be an object');
        else for (const [name, value] of Object.entries(node.overrides)) {
          const def = (entry.overridable || {})[name];
          if (!def) { error(`${path}.overrides.${name}`, `"${node.use}" cannot override "${name}"`); continue; }
          checkProp(`${path}.overrides.${name}`, name, value, def, itemFor);
          if (!freestyle) warn(`${path}.overrides.${name}`, `instance override: differs from the "${node.use}" component`);
        }
      }

      if (node.on !== undefined) {
        for (const [event, action] of Object.entries(node.on)) {
          if (!(entry.events || []).includes(event)) error(`${path}.on.${event}`, `"${node.use}" has no event "${event}"`);
          const kinds = Object.keys(action || {});
          if (kinds.length !== 1 || !ACTIONS.has(kinds[0])) error(`${path}.on.${event}`, `action must be one of: ${[...ACTIONS].join(', ')}`);
        }
      }

      if (node.children !== undefined) {
        if (!entry.children) error(path, `"${node.use}" does not take children`);
        else checkNodes(node.children, path, itemFor, undefined, undefined, node.use);
      }
      if (node.slots !== undefined) {
        for (const [slot, content] of Object.entries(node.slots)) {
          const slotDef = (entry.slots || {})[slot];
          if (!slotDef) { error(`${path}.slots.${slot}`, `"${node.use}" has no slot "${slot}"`); continue; }
          checkNodes(content, `${path}/${slot}`, itemFor, slotDef.accepts, slot);
        }
      }
    });
  }

  // For placeholder checks: a key counts as present if any item has it; a warning if not all do.
  function mergeItems(list) {
    const merged = {};
    for (const entry of list) if (entry && typeof entry === 'object') Object.assign(merged, entry);
    return merged;
  }

  checkNodes(screen.body, '', undefined);

  // The product's own values for library components: every key must be one the component allows.
  if (existsSync(productOverridesPath)) {
    const file = readJSON(productOverridesPath).component || {};
    for (const [component, values] of Object.entries(file)) {
      const entry = registry.get(component);
      if (!entry) { error(`product overrides/${component}`, `unknown component "${component}"`); continue; }
      for (const [name, value] of Object.entries(values || {})) {
        const def = (entry.overridable || {})[name];
        if (!def) { error(`product overrides/${component}.${name}`, `"${component}" cannot override "${name}"`); continue; }
        const before = issues.length;
        checkProp(`product overrides/${component}.${name}`, name, value, def, undefined);
        // Literal values are expected in a product's override file; only errors are kept.
        for (let i = issues.length - 1; i >= before; i--) if (issues[i].level === 'warning') issues.splice(i, 1);
      }
    }
  }
  return issues;
}

function main() {
  const args = process.argv.slice(2);
  const command = args.shift();
  if (command !== 'validate') {
    console.error('usage: vdt validate <screen.json> [more.json ...] [--json] [--design-system <dir>]');
    process.exit(2);
  }
  const asJSON = args.includes('--json');
  let dsDir = join(REPO, 'design-system');
  const files = [];
  for (let i = 0; i < args.length; i++) {
    if (args[i] === '--json') continue;
    if (args[i] === '--design-system') { dsDir = resolve(args[++i]); continue; }
    files.push(args[i]);
  }
  if (!files.length) { console.error('vdt validate: give at least one screen file'); process.exit(2); }

  const tokens = loadTokens();
  const results = files.map(file => ({ file, issues: validateScreen(file, dsDir, tokens) }));
  const errors = results.reduce((n, r) => n + r.issues.filter(i => i.level === 'error').length, 0);
  const warnings = results.reduce((n, r) => n + r.issues.filter(i => i.level === 'warning').length, 0);

  if (asJSON) {
    console.log(JSON.stringify({ ok: errors === 0, errors, warnings, results }, null, 2));
  } else {
    for (const r of results) {
      const e = r.issues.filter(i => i.level === 'error').length;
      const wn = r.issues.filter(i => i.level === 'warning').length;
      console.log(`${e === 0 ? 'ok  ' : 'FAIL'} ${r.file}  (${e} errors, ${wn} warnings)`);
      for (const i of r.issues) console.log(`  ${i.level.padEnd(7)} ${i.path || '(file)'}: ${i.message}`);
    }
    if (!tokens) console.log('note: token names were not checked (run the token generator first)');
  }
  process.exit(errors === 0 ? 0 : 1);
}

main();
