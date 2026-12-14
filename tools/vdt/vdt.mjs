#!/usr/bin/env node
// vdt: the command the agent and the app use for local checks.
//
//   node tools/vdt/vdt.mjs validate <screen.json> [more.json ...] [--json] [--design-system <dir>]
//   node tools/vdt/vdt.mjs sync <screen.json or folder> [more ...]
//
// `sync` copies the layout (body and background) into every state that says "layoutFrom".
//
// Checks a screen file against the product's component manifest. Exit code 0 when there
// are no errors (warnings are allowed), 1 when there are errors, 2 for a usage problem.

import { readFileSync, readdirSync, existsSync, writeFileSync, statSync } from 'node:fs';
import { dirname, join, resolve, basename } from 'node:path';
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

// A product's token names come from its own generated file (what the Player reads too). The
// token generator's output is the fallback for a product that has none yet.
const tokenSets = new Map();
function loadTokens(product) {
  if (tokenSets.has(product)) return tokenSets.get(product);
  const set = readTokens(product);
  tokenSets.set(product, set);
  return set;
}
function readTokens(product) {
  const own = product ? join(REPO, 'design-system', 'products', product, 'generated', 'tokens-light.json') : null;
  const file = own && existsSync(own) ? own : join(REPO, 'tools', 'token-generator', 'out', 'resolved-kinsense-light.json');
  if (!existsSync(file)) return null;
  const t = readJSON(file);
  const known = new Set();
  for (const k of Object.keys(t.spacing || {})) known.add('spacing.' + k);
  for (const k of Object.keys(t.radius || {})) known.add('radius.' + k);
  for (const k of Object.keys(t.textStyles || {})) known.add('typography.' + k);
  for (const k of Object.keys(t.sem || {})) known.add(k);
  for (const k of Object.keys(t.ramps || {})) known.add(k);
  for (const k of Object.keys(t.palette || {})) known.add(k);
  for (const k of Object.keys(t.comp || {})) known.add(k);
  return known;
}

const PLACEHOLDER = /\{([^}]+)\}/g;
const RESERVED = new Set(['id', 'use', 'each', 'when', 'children', 'slots', 'on', 'overrides', 'x', 'y', 'bottom']);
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

// A state that says "layoutFrom": "<state>" shares the layout of that sibling state: the file
// "<same name>@<state>.json" in the same folder. Returns that file's path.
function layoutSource(file, screen) {
  const name = basename(file).replace(/\.json$/, '');
  const at = name.indexOf('@');
  const stem = at === -1 ? name : name.slice(0, at);
  return join(dirname(file), `${stem}@${screen.layoutFrom}.json`);
}
const sameJSON = (a, b) => JSON.stringify(a === undefined ? null : a) === JSON.stringify(b === undefined ? null : b);
// The body a "layoutFrom" state must have: the source state's body, then the state's own
// top-level nodes (the ids listed in "adds": a dialog, a sheet, a message on top), in their order.
function sharedBody(base, screen) {
  const adds = Array.isArray(screen.adds) ? screen.adds : [];
  const own = (Array.isArray(screen.body) ? screen.body : []).filter(node => node && adds.includes(node.id));
  return [...(base.body || []), ...own];
}

function validateScreen(file, dsDir) {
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
  // How people find the screen in the app's picker (added 2026-12-14): a readable title, the
  // flow it belongs to (usually the Figma page or section), a few tags, and Figma's own status.
  for (const key of ['title', 'flow']) {
    if (screen[key] !== undefined && (typeof screen[key] !== 'string' || !screen[key].trim())) error(key, 'must be a non-empty text');
  }
  if (screen.tags !== undefined && (!Array.isArray(screen.tags) || screen.tags.some(t => typeof t !== 'string' || !t.trim()))) error('tags', 'must be a list of texts');
  if (screen.source && screen.source.file !== undefined && (typeof screen.source.file !== 'string' || !/^[0-9A-Za-z]{22,128}$/.test(screen.source.file))) error('source.file', 'must be a Figma file key');
  if (screen.source && screen.source.status !== undefined && !['ready', 'not-ready'].includes(screen.source.status)) error('source.status', 'must be "ready" or "not-ready"');
  // Light / dark and the system bars: a misspelt value (or key) used to pass and draw light.
  for (const key of ['appearance', 'systemBars']) {
    if (screen[key] !== undefined && !['light', 'dark'].includes(screen[key])) error(key, `must be "light" or "dark", found "${screen[key]}"`);
  }
  const knownKeys = new Set(['schema', 'screen', 'state', 'product', 'platform', 'mode', 'body', 'source', 'data', 'background',
    'layoutFrom', 'adds', 'title', 'flow', 'tags', 'appearance', 'systemBars', 'variantOf', 'note']);
  for (const key of Object.keys(screen)) if (!knownKeys.has(key)) warn(key, 'unknown top-level key (see docs/formats.md, section 3)');
  if (issues.some(i => i.level === 'error')) return issues;
  const tokens = loadTokens(screen.product);

  const loaded = loadRegistry(dsDir, screen.product);
  if (!loaded) {
    error('product', `unknown product "${screen.product}"`);
    return issues;
  }
  const { product, registry } = loaded;
  const icons = loadIcons(dsDir, product);
  if (!(product.platforms || []).includes(screen.platform)) error('platform', `product "${screen.product}" does not list platform "${screen.platform}"`);

  const freestyle = screen.mode === 'freestyle';

  // Shared layout: the body and background must be the same as the state it names.
  if (screen.adds !== undefined && screen.layoutFrom === undefined) error('adds', '"adds" is only for a state with "layoutFrom"');
  if (screen.layoutFrom !== undefined) {
    const source = typeof screen.layoutFrom === 'string' ? layoutSource(file, screen) : null;
    if (!source) error('layoutFrom', 'must be the name of another state of this screen');
    else if (screen.layoutFrom === screen.state) error('layoutFrom', 'a state cannot take its layout from itself');
    else if (!existsSync(source)) error('layoutFrom', `there is no state "${screen.layoutFrom}" of this screen in the same folder`);
    else {
      let base = null;
      try { base = readJSON(source); } catch { error('layoutFrom', `the state "${screen.layoutFrom}" is not valid JSON`); }
      if (base && base.layoutFrom !== undefined) error('layoutFrom', `"${screen.layoutFrom}" takes its own layout from "${base.layoutFrom}"; name that state instead`);
      else if (base) {
        const adds = screen.adds;
        if (adds !== undefined && (!Array.isArray(adds) || adds.some(id => typeof id !== 'string'))) error('adds', 'must be a list of ids of top-level nodes');
        else {
          const baseIds = new Set((base.body || []).map(node => node && node.id));
          const bodyIds = new Set((screen.body || []).map(node => node && node.id));
          for (const id of adds || []) {
            if (baseIds.has(id)) error('adds', `"${id}" is already a node of state "${screen.layoutFrom}"; give this state's own node another id`);
            else if (!bodyIds.has(id)) error('adds', `there is no top-level node "${id}" in this file`);
          }
          if (!sameJSON(sharedBody(base, screen), screen.body) || !sameJSON(base.background, screen.background)) {
            error('layoutFrom', `the layout differs from state "${screen.layoutFrom}". A state that shares a layout may differ only in "data" and in its own top-level nodes listed in "adds", which come after the shared ones. Change the layout in "${screen.layoutFrom}" (the app copies it here), list a new top-level node in "adds", or remove "layoutFrom" to make this state stand on its own`);
          }
        }
      }
    }
  }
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
    // "token@80": the token at 80% (a veil or tint that follows light and dark).
    const at = value.match(/^(.+)@(\d{1,3})$/);
    if (at) {
      if (Number(at[2]) > 100) error(path, `"${value}": the percentage after @ must be 0 to 100`);
      value = at[1];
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
        // true, false, or one placeholder that names a true/false value in the data.
        if (typeof value === 'string' && /^\{[^}]+\}$/.test(value)) {
          checkText(path, value, item);
          const parts = value.slice(1, -1).split('.');
          const found = parts[0] === 'item' ? (item ? lookup(item, parts.slice(1)) : undefined) : lookup(data, parts);
          if (found !== undefined && typeof found !== 'boolean') error(path, `"${value}" must be true or false in the data`);
        } else if (typeof value !== 'boolean') error(path, 'must be true or false, or a placeholder such as "{chosen.english}"');
        break;
      case 'number':
        // A number, or one placeholder that names a number in the data.
        if (typeof value === 'string' && /^\{[^}]+\}$/.test(value)) {
          checkText(path, value, item);
          const parts = value.slice(1, -1).split('.');
          const found = parts[0] === 'item' ? (item ? lookup(item, parts.slice(1)) : undefined) : lookup(data, parts);
          if (found !== undefined && typeof found !== 'number') error(path, `"${value}" must be a number in the data`);
        } else if (typeof value !== 'number') error(path, 'must be a number, or a placeholder such as "{scroll}"');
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
        // A token, a number, or one placeholder that names a number in the data.
        if (typeof value === 'string' && /^\{[^{}]+\}$/.test(value)) {
          checkText(path, value, item);
          const parts = value.slice(1, -1).split('.');
          const found = parts[0] === 'item' ? (item ? lookup(item, parts.slice(1)) : undefined) : lookup(data, parts);
          if (found !== undefined && typeof found !== 'number') error(path, `"${value}" must be a number in the data`);
        } else if (typeof value === 'string' && !/^(spacing|radius)\./.test(value)) error(path, `"${value}" is not a spacing or radius token`);
        else checkToken(path, value, {});
        break;
      case 'token':
        // A token, or one placeholder that names a token (or a literal colour) in the data.
        if (typeof value === 'string' && /^\{[^{}]+\}$/.test(value)) checkText(path, value, item);
        else checkToken(path, value, def);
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

      // "when": a path in the data (or "item.<key>" inside a repeat); the node is drawn only when
      // the value there is true, a list with items, or text that is not empty.
      if (node.when !== undefined) {
        if (typeof node.when !== 'string' || node.when === '') error(`${path}.when`, 'must be a path in the data, such as "addPlace" or "item.note"');
        else {
          const parts = node.when.split('.');
          if (parts[0] === 'item') { if (itemFor === undefined) error(`${path}.when`, `"${node.when}" is used outside a repeated node`); }
          else if (lookup(data, parts) === undefined) error(`${path}.when`, `"${node.when}" is not in the screen's data`);
        }
      }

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
      if (node.bottom !== undefined && node.y !== undefined) error(`${path}.bottom`, 'give "y" or "bottom", not both');
      for (const key of ['x', 'y', 'bottom']) {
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

// Copies body and background from the named state into every state that says "layoutFrom".
function syncLayouts(targets) {
  const files = [];
  for (const target of targets) {
    if (statSync(target).isDirectory()) for (const name of readdirSync(target)) { if (name.endsWith('.json')) files.push(join(target, name)); }
    else files.push(target);
  }
  let changed = 0;
  for (const file of files) {
    let screen;
    try { screen = readJSON(file); } catch { continue; }
    if (typeof screen.layoutFrom !== 'string') continue;
    const source = layoutSource(file, screen);
    if (!existsSync(source)) { console.log(`skip ${file}: no state "${screen.layoutFrom}"`); continue; }
    const base = readJSON(source);
    const body = sharedBody(base, screen);
    if (sameJSON(body, screen.body) && sameJSON(base.background, screen.background)) continue;
    screen.body = body;
    if (base.background === undefined) delete screen.background; else screen.background = base.background;
    writeFileSync(file, JSON.stringify(screen, null, 2) + '\n');
    console.log(`synced ${file} from "${screen.layoutFrom}"`);
    changed++;
  }
  console.log(`${changed} file${changed === 1 ? '' : 's'} changed`);
}

function main() {
  const args = process.argv.slice(2);
  const command = args.shift();
  if (command === 'sync') {
    if (!args.length) { console.error('vdt sync: give at least one screen file or folder'); process.exit(2); }
    syncLayouts(args);
    process.exit(0);
  }
  if (command !== 'validate') {
    console.error('usage: vdt validate <screen.json> [more.json ...] [--json] [--design-system <dir>]\n       vdt sync <screen.json or folder> [more ...]');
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

  const results = files.map(file => ({ file, issues: validateScreen(file, dsDir) }));
  const tokens = [...tokenSets.values()].every(Boolean); // false when a product's token names could not be read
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
