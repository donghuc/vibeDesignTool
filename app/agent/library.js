#!/usr/bin/env node
// The agent's way to the product's library of finished screens. Run by the agent, never by hand:
//   node library.js list <project folder> [words...]         library screens whose name holds every word
//   node library.js pull <project folder> [--copy] <names>   copy screens into the project (at most 10 a message)
// Only works while the app has a turn open for that project, and only for a project folder
// that holds a project.json. Everything it writes is inside that folder.

const fs = require('node:fs');
const path = require('node:path');
const pull = require('../core/pull');

const [command, projectDir, ...rest] = process.argv.slice(2);
const fail = message => { console.log(message); process.exit(1); };
if (!['list', 'pull'].includes(command) || !projectDir) fail('Usage: library.js list <project folder> [words...] | library.js pull <project folder> [--copy] <area/screen@state>...');

const dir = path.resolve(projectDir);
let data;
try { data = JSON.parse(fs.readFileSync(path.join(dir, 'project.json'), 'utf8')); } catch { fail('That folder is not a project.'); }
if (!data || typeof data.product !== 'string' || !/^[a-z0-9-]+$/.test(data.product)) fail('The project does not name a product.');
const project = { dir, product: data.product };
const libraryRoot = path.resolve(__dirname, '..', '..', 'design-system', 'products', data.product, 'screens');

if (command === 'list') {
  const found = pull.findInLibrary(libraryRoot, rest);
  const have = name => fs.existsSync(path.join(dir, 'screens', name + '.json'));
  console.log(`${found.length} library ${found.length === 1 ? 'screen' : 'screens'}${rest.length ? ' matching "' + rest.join(' ') + '"' : ''}:`);
  for (const s of found) console.log(s.name + (s.layoutFrom ? `  (same layout as @${s.layoutFrom})` : '') + (have(s.name) ? '  [already in the project]' : ''));
  if (found.length > pull.LIMIT) console.log(`\nMore than ${pull.LIMIT}: pull at most ${pull.LIMIT} in one message. Tell the designer how many match, which ${pull.LIMIT} you pulled or propose, and what is left.`);
  process.exit(0);
}

const copy = rest.includes('--copy');
const names = rest.filter(arg => arg !== '--copy');
if (!names.length) fail('Name at least one screen, as "list" prints them.');
try {
  const result = pull.pullMany(project, libraryRoot, names, { copy });
  if (result.pulled.length) console.log(`Pulled ${result.pulled.length}: ${result.pulled.join(', ')}`);
  if (result.skipped.length) console.log(`Already in the project, not pulled again: ${result.skipped.join(', ')} (pass --copy only if the designer asked for a second copy)`);
  if (result.unknown.length) console.log(`Not in the library: ${result.unknown.join(', ')} (use "list" to find the names)`);
  if (result.overLimit.length) console.log(`Not pulled, the limit of ${pull.LIMIT} screens per message is reached: ${result.overLimit.join(', ')}. Tell the designer these are left and that they can ask for them in the next message.`);
  if (!result.pulled.length && !result.skipped.length && !result.unknown.length && !result.overLimit.length) console.log('Nothing to pull.');
  process.exit(result.pulled.length || result.skipped.length ? 0 : 1);
} catch (error) {
  fail(error.message);
}
