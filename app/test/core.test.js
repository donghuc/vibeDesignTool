// Checks for the parts with no Electron in them. Run: node app/test/core.test.js (from the repo).

const assert = require('node:assert');
const fs = require('node:fs');
const path = require('node:path');
const { hitTest, ancestors } = require('../core/hittest');
const { listScreens, findNode } = require('../core/screens');
const { validate } = require('../core/validate');

const repo = path.resolve(__dirname, '..', '..');
const screenFile = path.join(repo, 'design-system/products/kinsense/screens/home/map-view@caregiver.default.json');
const screen = JSON.parse(fs.readFileSync(screenFile, 'utf8'));

// Frames as the Player reported them for this screen on 2026-12-03 (a few of them).
const frames = {
  'map': { x: 0, y: 0, width: 393, height: 852 },
  'map/image': { x: -618, y: -15, width: 1025, height: 865 },
  'map/pin1': { x: 71, y: 168, width: 56, height: 75 },
  'map/profile': { x: 12, y: 44, width: 48, height: 48 },
  'sheet': { x: 0, y: 404, width: 393, height: 600.2 },
  'sheet/first': { x: 16, y: 556, width: 361, height: 128 },
  'sheet/first/row': { x: 32, y: 612, width: 329, height: 56 },
  'sheet/first/row/lead/avatar': { x: 32, y: 612, width: 56, height: 56 },
};

assert.strictEqual(hitTest(frames, 40, 630), 'sheet/first/row/lead/avatar');
assert.strictEqual(hitTest(frames, 200, 630), 'sheet/first/row');
assert.strictEqual(hitTest(frames, 200, 560), 'sheet/first');
assert.strictEqual(hitTest(frames, 90, 200), 'map/pin1');
assert.strictEqual(hitTest(frames, 30, 60), 'map/profile');
assert.strictEqual(hitTest(frames, 300, 300), 'map');            // the map layer is smaller than the picture
assert.strictEqual(hitTest(frames, 200, 500), 'sheet');
assert.strictEqual(hitTest(frames, 500, 500), null);
assert.deepStrictEqual(ancestors(frames, 'sheet/first/row/lead/avatar'), ['sheet', 'sheet/first', 'sheet/first/row', 'sheet/first/row/lead/avatar']);

assert.strictEqual(findNode(screen, 'sheet/first/row/lead/avatar').use, 'Avatar');
assert.strictEqual(findNode(screen, 'sheet/first/row').use, 'ListItem');
assert.strictEqual(findNode(screen, 'map/pin1').use, 'MapPin');
assert.strictEqual(findNode(screen, 'sheet/invite/content/code/field').use, 'InputInline');
assert.strictEqual(findNode(screen, 'sheet/nope'), null);
assert.strictEqual(findNode({ body: [{ id: 'list', use: 'Stack', children: [{ id: 'item', use: 'Card', each: 'xs' }] }] }, 'list/item#2').use, 'Card');

const { loadComponents } = require('../core/manifest');
const { shownValue, editTarget, setProp } = require('../core/edit');
const components = loadComponents(path.join(repo, 'design-system'), 'kinsense');
assert.strictEqual(components.Button.source, 'headless');
assert.strictEqual(components.MapPin.source, 'kinsense');
assert.strictEqual(components.Stack.primitive, true);
assert.ok(components.Button.props.type.values.includes('White-Primary'));

const copy = JSON.parse(JSON.stringify(screen));
assert.strictEqual(shownValue(copy, '{members.0.name}'), copy.data.members[0].name);
assert.deepStrictEqual(editTarget(copy, 'sheet/first/row', 'title'), { kind: 'data', path: ['members', '0', 'name'] });
setProp(copy, 'sheet/first/row', 'title', 'Mum');
assert.strictEqual(copy.data.members[0].name, 'Mum');
assert.strictEqual(findNode(copy, 'sheet/first/row').title, '{members.0.name}');   // the placeholder stays
assert.deepStrictEqual(editTarget(copy, 'sheet/actions/upgrade', 'label'), { kind: 'node' });
setProp(copy, 'sheet/actions/upgrade', 'label', 'Go Pro');
assert.strictEqual(findNode(copy, 'sheet/actions/upgrade').label, 'Go Pro');
setProp(copy, 'sheet/actions/upgrade', 'type', 'Primary');
assert.strictEqual(findNode(copy, 'sheet/actions/upgrade').type, 'Primary');
assert.strictEqual(editTarget(copy, 'sheet/nope', 'label').kind, 'none');

const agent = require('../core/agent-claude');
const args = agent.buildArgs({ prompt: 'hi', rules: 'R', repoDir: '/r', cwd: '/p/x', resume: 'abc' });
assert.deepStrictEqual(args.slice(0, 2), ['-p', 'hi']);
assert.strictEqual(args[args.indexOf('--allowedTools') + 1], 'Read,Grep,Glob,Edit(//p/x/screens/**),Edit(//p/x/flows/**),Bash(node /r/tools/vdt/vdt.mjs validate *),Bash(node /r/app/agent/library.js list /p/x *),Bash(node /r/app/agent/library.js list /p/x),Bash(node /r/app/agent/library.js pull /p/x *),mcp__claude_ai_Figma__get_*,mcp__claude_ai_Figma__create_session,mcp__figma__get_*,mcp__figma__create_session,mcp__Figma__get_*,mcp__Figma__create_session,mcp__mobbin__*,mcp__Mobbin__*');
assert.strictEqual(args[args.indexOf('--add-dir') + 1], '/r');
assert.strictEqual(args[args.indexOf('--permission-mode') + 1], 'dontAsk');
assert.deepStrictEqual(args.slice(-2), ['--resume', 'abc']);
assert.ok(!agent.buildArgs({ prompt: 'hi', rules: 'R', repoDir: '/r', cwd: '/p/x' }).includes('--resume'));
assert.ok(agent.buildPrompt({ text: 'Make it a pill', product: 'kinsense', screenFile: 'a.json', selection: { id: 'sheet/x', use: 'Button', hint: 'Upgrade' } }).includes('Selected node: sheet/x (Button, "Upgrade")'));
assert.deepStrictEqual(agent.readLine('{"type":"system","subtype":"init","session_id":"s1","mcp_servers":[{"name":"claude.ai Figma","status":"pending"}]}'), { kind: 'session', id: 's1', servers: ['claude.ai Figma'] });
assert.deepStrictEqual(agent.referenceRules(['claude.ai Figma', 'garmin-run', 'mobbin']), ['mcp__claude_ai_Figma__get_*', 'mcp__claude_ai_Figma__create_session', 'mcp__mobbin__*']);
assert.ok(agent.buildPrompt({ text: 'x', product: 'k', references: [{ kind: 'image', path: 'references/a.png' }, { kind: 'figma', url: 'https://www.figma.com/design/abc' }] }).includes('- Figma: https://www.figma.com/design/abc'));
assert.deepStrictEqual(agent.readLine('{"type":"assistant","message":{"content":[{"type":"tool_use","name":"Edit","input":{}}]},"parent_tool_use_id":null}'), { kind: 'activity', text: 'Editing the screen…' });
assert.deepStrictEqual(agent.readLine('{"type":"assistant","message":{"content":[{"type":"tool_use","name":"Bash","input":{"command":"node tools/vdt/vdt.mjs validate x"}}]}}'), { kind: 'activity', text: 'Checking the result…' });
assert.deepStrictEqual(agent.readLine('{"type":"assistant","message":{"content":[{"type":"text","text":" Done. "}]}}'), { kind: 'text', text: 'Done.' });
assert.deepStrictEqual(agent.readLine('{"type":"result","subtype":"success","is_error":false,"result":"The button is a pill now.","session_id":"s1","permission_denials":[]}'), { kind: 'result', ok: true, text: 'The button is a pill now.', denied: 0, session: 's1' });
assert.strictEqual(agent.readLine('not json'), null);
assert.strictEqual(agent.readLine('{"type":"stream_event"}'), null);

const flows = require('../core/flows');
const em = flows.emitters(screen);
assert.ok(em.some(e => e.id === 'map/pin1' && e.event === 'openMember' && e.trigger === 'tap'));
assert.ok(em.some(e => e.id === 'sheet/invite/content/inviteButton' && e.event === 'inviteMembers'));
assert.ok(em.some(e => e.id === 'sheet/invite/content/code/field' && e.trigger === 'tapTrail'));
{
  const tmpFlow = fs.mkdtempSync(path.join(require('node:os').tmpdir(), 'vdt-flow-'));
  const p = { dir: tmpFlow, product: 'kinsense' };
  assert.deepStrictEqual(flows.readFlow(p), { start: null, links: [] });
  const first = flows.setLink(p, 'a@1', 'go', 'b@1');
  assert.strictEqual(first.before, null);
  flows.setLink(p, 'a@1', 'go', 'c@1');
  assert.deepStrictEqual(flows.readFlow(p).links, [{ from: 'a@1', on: 'go', to: 'c@1', transition: 'push' }]);
  flows.setTimed(p, 'a@1', 2.5, 'b@1');
  flows.setTimed(p, 'a@1', 1, 'c@1');
  assert.deepStrictEqual(flows.readFlow(p).links.filter(flows.isTimed), [{ from: 'a@1', on: 'after:1', to: 'c@1', transition: 'push' }]);
  assert.strictEqual(flows.secondsOf(flows.readFlow(p).links.find(flows.isTimed)), 1);
  flows.setTimed(p, 'a@1', 1, null);
  assert.deepStrictEqual(flows.readFlow(p).links, [{ from: 'a@1', on: 'go', to: 'c@1', transition: 'push' }]);
  flows.setStart(p, 'a@1');
  assert.strictEqual(flows.readFlow(p).start, 'a@1');
  flows.setLink(p, 'a@1', 'go', null);
  assert.deepStrictEqual(flows.readFlow(p).links, []);
}

assert.strictEqual(flows.nodeLabel(screen, findNode(screen, 'sheet/invite/content/inviteButton')), 'Invite members');
assert.strictEqual(flows.nodeLabel(screen, findNode(screen, 'map/familySwitch')), screen.data.family);
assert.strictEqual(flows.nodeLabel(screen, findNode(screen, 'map/profile')), 'profile');

const codexAgent = require('../core/agent-codex');
assert.deepStrictEqual(codexAgent.buildArgs({ prompt: 'P', rules: 'R', cwd: '/p' }), ['exec', '--json', '--sandbox', 'workspace-write', '--skip-git-repo-check', '-C', '/p', 'R\n\n---\n\nP']);
assert.deepStrictEqual(codexAgent.buildArgs({ prompt: 'P', rules: 'R', cwd: '/p', resume: 't1' }).slice(-3), ['resume', 't1', 'P']);
assert.deepStrictEqual(codexAgent.readLine('{"type":"thread.started","thread_id":"t1"}'), { kind: 'session', id: 't1' });
assert.deepStrictEqual(codexAgent.readLine('{"type":"item.started","item":{"id":"item_1","type":"command_execution","command":"bash -lc ls","status":"in_progress"}}'), { kind: 'activity', text: 'Reading…' });
assert.deepStrictEqual(codexAgent.readLine('{"type":"item.completed","item":{"id":"item_3","type":"agent_message","text":"Done."}}'), { kind: 'text', text: 'Done.' });
assert.strictEqual(codexAgent.readLine('{"type":"turn.completed","usage":{}}').ok, true);
assert.strictEqual(codexAgent.readLine('{"type":"turn.failed","error":{"message":"boom"}}').text, 'boom');

const os = require('node:os');
const projects = require('../core/projects');
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'vdt-projects-'));
assert.deepStrictEqual(projects.listProjects(tmp), []);
const made = projects.createProject(tmp, 'Invite flow', 'kinsense');
assert.strictEqual(made.slug, 'invite-flow');
assert.strictEqual(projects.createProject(tmp, 'Invite flow', 'kinsense').slug, 'invite-flow-2');
const libraryRoot = path.join(repo, 'design-system/products/kinsense/screens');
const pulled = projects.pullScreen(made, libraryRoot, screenFile);
assert.strictEqual(path.relative(made.dir, pulled), path.join('screens', 'home', 'map-view@caregiver.default.json'));
assert.strictEqual(fs.readFileSync(pulled, 'utf8'), fs.readFileSync(screenFile, 'utf8'));
const again = projects.pullScreen(made, libraryRoot, screenFile);
assert.strictEqual(path.basename(again), 'map-view@caregiver.default-2.json');
assert.strictEqual(JSON.parse(fs.readFileSync(again, 'utf8')).state, 'caregiver.default-2');
assert.strictEqual(projects.listProjectScreens(made).length, 2);
{
  // Free placement: a row at first, then a moved screen stays where it was put.
  const placed = projects.placeScreens(made);
  assert.deepStrictEqual(Object.values(placed), [{ x: 0, y: 0 }, { x: projects.SLOT, y: 0 }]);
  const other = placed[pulled];
  const step = projects.setPosition(made, again, 120.4, 900);
  assert.ok(step.before.includes('"x": 453'));
  assert.deepStrictEqual(projects.placeScreens(made)[again], { x: 120, y: 900 });
  assert.deepStrictEqual(projects.placeScreens(made)[pulled], other);
  // A group move is one write; its "before" is the file as it was before the whole move.
  const group = projects.setPositions(made, [{ file: pulled, x: 10, y: 20 }, { file: again, x: 30.6, y: 40 }]);
  assert.ok(group.before.includes('"x": 120'));
  assert.deepStrictEqual(projects.placeScreens(made)[pulled], { x: 10, y: 20 });
  assert.deepStrictEqual(projects.placeScreens(made)[again], { x: 31, y: 40 });
}
assert.strictEqual(projects.readProject(made.dir).pulled.length, 2);
{
  // Flow mode: columns from the start, one line per pair, the unreached in their own group.
  const { flowGraph, flowMermaid } = require('../renderer/flowmap');
  const s = k => ({ key: k, title: 'Area / ' + k, state: 'default' });
  const flow = { start: 'a', links: [
    { from: 'a', on: 'continue', to: 'b' }, { from: 'a', on: 'skip', to: 'b' }, { from: 'b', on: 'after:2', to: 'c' },
    { from: 'c', on: 'back', to: 'a' }, { from: 'd', on: 'tap', to: 'a' }, { from: 'a', on: 'gone', to: 'zzz' },
  ] };
  const graph = flowGraph(flow, ['a', 'b', 'c', 'd', 'e'].map(s));
  const at = Object.fromEntries(graph.nodes.map(n => [n.key, n]));
  assert.ok(at.a.x < at.b.x && at.b.x < at.c.x);
  assert.strictEqual(at.a.start, true);
  // d leads into the start's chain, so it sits in that band; e is in no link and goes to the tray.
  assert.deepStrictEqual(graph.nodes.filter(n => !n.reached).map(n => n.key), ['d', 'e']);
  assert.strictEqual(at.d.band, 0);
  assert.strictEqual(at.d.linked, true);
  assert.strictEqual(at.e.linked, false);
  assert.deepStrictEqual(graph.groups.map(g => [g.kind, g.count]), [['tray', 1]]);
  assert.strictEqual(graph.lines.length, 4);
  assert.strictEqual(graph.lines.find(l => l.from === 'a' && l.to === 'b').links.length, 2);
  assert.strictEqual(graph.lines.find(l => l.from === 'b').timed, true);
  // The line back runs in a lane under the nodes.
  assert.strictEqual(graph.lines.find(l => l.from === 'c').way, 'bottom');
  assert.strictEqual(graph.lines.find(l => l.from === 'd').way, 'loop'); // same column: round the side, in the gap
  assert.strictEqual(graph.lines.find(l => l.from === 'a' && l.to === 'b').way, 'curve');
  assert.ok(at.d.y > at.a.y && at.e.y > at.d.y + 56);
  // Chains that share no link are bands of their own, one under the other, each read left to right.
  const two = flowGraph({ start: 'a', links: [{ from: 'a', on: 't', to: 'b' }, { from: 'c', on: 't', to: 'd' }, { from: 'd', on: 't', to: 'e' }] }, ['a', 'b', 'c', 'd', 'e', 'f'].map(s));
  const on = Object.fromEntries(two.nodes.map(n => [n.key, n]));
  assert.deepStrictEqual(two.groups.map(g => [g.kind, g.count]), [['chain', 3], ['tray', 1]]);
  assert.ok(on.c.y > on.a.y + 56 && on.c.y === on.d.y && on.d.y === on.e.y);
  assert.ok(on.c.x === 0 && on.c.x < on.d.x && on.d.x < on.e.x);
  assert.ok(two.lines.every(l => l.way === 'curve'));
  assert.ok(on.f.y > on.e.y + 56 && two.height >= on.f.y + 56);
  const text = flowMermaid(graph);
  assert.ok(text.startsWith('flowchart LR\n'));
  assert.ok(text.includes('n1(["Area / a · default"])') && text.includes('n3 -.-> n4') && text.includes('n1 --> n3'));
  assert.strictEqual(text.split('-->').length - 1, 3);
  assert.deepStrictEqual(flowGraph(flow, ['a', 'b', 'c', 'd', 'e'].map(s)), graph);
}
{
  // Renaming changes the name shown, not the folder.
  const renamed = projects.renameProject(made, '  A new name ');
  assert.strictEqual(renamed.name, 'A new name');
  assert.strictEqual(renamed.slug, made.slug);
  assert.throws(() => projects.renameProject(made, ' '));
}
assert.throws(() => projects.pullScreen(made, libraryRoot, path.join(repo, 'README.md')));
{
  // Two options for the pulled screen; keeping the second makes it the original and removes both.
  const base = JSON.parse(fs.readFileSync(pulled, 'utf8'));
  const dir = path.dirname(pulled);
  for (const n of [1, 2]) {
    const o = { ...base, state: `caregiver.default.option-${n}`, variantOf: 'home/map-view@caregiver.default', note: `Option ${n}`, data: { ...base.data, family: `Family ${n}` } };
    fs.writeFileSync(path.join(dir, `map-view@caregiver.default.option-${n}.json`), JSON.stringify(o, null, 2));
  }
  const listed = projects.listProjectScreens(made);
  assert.strictEqual(listed.filter(s => s.variantOf === 'home/map-view@caregiver.default').length, 2);
  const undo = projects.keepOption(made, path.join(dir, 'map-view@caregiver.default.option-2.json'));
  assert.strictEqual(undo.length, 3);
  const kept = JSON.parse(fs.readFileSync(pulled, 'utf8'));
  assert.strictEqual(kept.data.family, 'Family 2');
  assert.strictEqual(kept.state, 'caregiver.default');
  assert.strictEqual(kept.variantOf, undefined);
  assert.strictEqual(projects.listProjectScreens(made).filter(s => s.variantOf).length, 0);
  for (const u of undo) fs.writeFileSync(u.file, u.text);            // undo
  assert.strictEqual(projects.listProjectScreens(made).filter(s => s.variantOf).length, 2);
  assert.strictEqual(projects.discardOptions(made, 'home/map-view@caregiver.default').length, 2);
}

const screens = listScreens(path.join(repo, 'design-system'));
assert.ok(screens.some(s => s.product === 'kinsense' && s.screen === 'home/map-view' && s.state === 'caregiver.default'));

// The screen picker: titles, flows and tags from the screen files, search by words or by a Figma link.
{
  const picker = require('../core/picker');
  assert.strictEqual(picker.figmaNode('https://www.figma.com/design/J67A4Sznwbqe9Kjk4A6uzO/KChat?node-id=34798-304433&t=x'), '34798:304433');
  assert.strictEqual(picker.figmaNode('34798:304433'), '34798:304433');
  assert.strictEqual(picker.figmaNode('offline toast'), null);
  const entries = screens.filter(s => s.product === 'kchat').map(picker.pickerEntry);
  const offline = entries.find(e => e.screen === 'chat/direct' && e.state === 'offline');
  assert.ok(offline && offline.title && offline.flow === '1-1 chat states' && offline.status === 'not-ready');
  assert.deepStrictEqual(picker.matches(entries, 'https://www.figma.com/design/x/y?node-id=34798-304433').map(e => e.state), ['offline']);
  assert.ok(picker.matches(entries, 'sticker').some(e => e.state === 'update-app'));        // found by its title or notes
  assert.ok(picker.matches(entries, 'not ready').length > 10);
  // A screen with no title still gets one from its name.
  const plain = picker.pickerEntry({ file: 'x', screen: 'home/map-view', state: 'default', tags: [] });
  assert.strictEqual(plain.title, 'Home / Map View · default');
  assert.strictEqual(plain.flow, 'Home');
}

validate(repo, screenFile).then(result => {
  assert.strictEqual(result.ran, true);
  assert.strictEqual(result.errors, 0);
  assert.ok(result.warnings > 0);
  // Pulling library screens during an agent turn: the limit, skipping, order, placement, the record.
{
  const pull = require('../core/pull');
  const { execFileSync } = require('node:child_process');
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'vdt-pull-'));
  const p = projects.createProject(root, 'Pull test', 'kinsense');
  const lib = path.join(repo, 'design-system/products/kinsense/screens');
  assert.throws(() => pull.pullMany(p, lib, ['onboarding/welcome@default']), /waiting for an answer/);
  const onboarding = pull.findInLibrary(lib, ['onboarding']);
  assert.ok(onboarding.length > pull.LIMIT);
  assert.ok(pull.findInLibrary(lib, ['welcome', 'default']).some(s => s.name === 'onboarding/welcome@default'));
  const before = fs.readFileSync(path.join(p.dir, 'project.json'), 'utf8');

  pull.startTurn(p, { x: 1000, y: 200 });
  // A state named before the state its layout comes from: the layout's state is pulled first.
  const follower = onboarding.find(s => s.layoutFrom);
  const owner = `${follower.name.split('@')[0]}@${follower.layoutFrom}`;
  const first = pull.pullMany(p, lib, [follower.name, owner, 'nothing/here@x']);
  assert.deepStrictEqual(first.pulled, [owner, follower.name]);
  assert.deepStrictEqual(first.unknown, ['nothing/here@x']);
  assert.strictEqual(JSON.parse(fs.readFileSync(path.join(p.dir, 'screens', follower.name + '.json'), 'utf8')).layoutFrom, follower.layoutFrom);
  const places = projects.placeScreens(p);
  assert.deepStrictEqual(places[path.join(p.dir, 'screens', owner + '.json')], { x: 1000, y: 200 });
  assert.deepStrictEqual(places[path.join(p.dir, 'screens', follower.name + '.json')], { x: 1000 + projects.SLOT, y: 200 });
  // Already there: skipped. More than the turn has left: refused, and named.
  const rest = onboarding.map(s => s.name);
  const second = pull.pullMany(p, lib, rest);
  assert.strictEqual(second.pulled.length, pull.LIMIT - 2);
  assert.strictEqual(second.left, 0);
  assert.ok(second.skipped.includes(owner) && second.skipped.includes(follower.name));
  assert.strictEqual(second.overLimit.length, rest.length - pull.LIMIT);
  assert.strictEqual(pull.pullMany(p, lib, ['pricing/paywall@default', ...second.overLimit.slice(0, 1)]).pulled.length, 0);
  assert.strictEqual(projects.listProjectScreens(p).length, pull.LIMIT);
  // The command the agent runs says the same.
  const said = execFileSync('node', [path.join(repo, 'app/agent/library.js'), 'list', p.dir, 'welcome'], { encoding: 'utf8' });
  assert.ok(/library screens? matching "welcome"/.test(said));
  // The record: what project.json was, plus one entry per pulled screen that is still there.
  fs.rmSync(path.join(p.dir, 'screens', follower.name + '.json'));
  const pulled = pull.endTurn(p);
  assert.strictEqual(pulled.length, pull.LIMIT);
  const record = JSON.parse(pull.projectRecord(p, before, pulled));
  assert.strictEqual(record.pulled.length, pull.LIMIT - 1);
  assert.ok(record.pulled.every(entry => entry.by === 'agent'));
  assert.strictEqual(pull.projectRecord(p, before, []), before);
  assert.throws(() => pull.pullMany(p, lib, ['onboarding/welcome@default']), /waiting for an answer/);
  // A new turn starts from zero; --copy brings a second copy as a numbered state.
  pull.startTurn(p, null);
  const copy = pull.pullMany(p, lib, [owner], { copy: true });
  assert.deepStrictEqual(copy.pulled, [owner]);
  assert.strictEqual(projects.listProjectScreens(p).length, pull.LIMIT);
  pull.endTurn(p);
}

console.log(`ok: hit test, node lookup, components, edits, agent command and stream, projects, flows, ${screens.length} screens listed, validator ran (${result.warnings} warnings)`);
});
