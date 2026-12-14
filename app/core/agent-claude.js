// One agent turn through the Claude Code CLI, non-interactive ("claude -p").
// Flags and stream shape follow https://code.claude.com/docs/en/headless (read 2026-12-03).
// The CLI uses the designer's own Claude login. It is started in the project folder and is
// limited to: reading (the project and the repo), editing the project's screen files, and
// running the validator. Anything else it tries is denied.

const { spawn } = require('node:child_process');

/** The command line for one turn. `resume` is the session id of the previous turn, if any. */
/**
 * Allow rules for the designer's own reference tools. An allow rule must name the server, and
 * server names differ per designer, so they come from what the CLI reported at the start of an
 * earlier turn (`servers`). Figma: read-only tools only (names starting with "get_", plus
 * create_session).
 * Mobbin: everything, it is a read-only service.
 */
function referenceRules(servers) {
  const names = servers && servers.length ? servers : ['claude.ai Figma', 'figma', 'Figma', 'mobbin', 'Mobbin'];
  const rules = [];
  for (const name of names) {
    const segment = name.replace(/[^A-Za-z0-9_-]/g, '_');   // how the name appears in tool names
    // create_session only records what a read is for; Figma's tools ask for it before any read.
    if (/figma/i.test(name)) rules.push(`mcp__${segment}__get_*`, `mcp__${segment}__create_session`);
    if (/mobbin/i.test(name)) rules.push(`mcp__${segment}__*`);
  }
  return rules;
}

function buildArgs({ prompt, rules, repoDir, cwd, resume, servers }) {
  const allowed = [
    'Read',
    // Read-only search: the rules tell the agent to search the large icon and token files
    // instead of reading them whole, which "dontAsk" denied without these.
    'Grep',
    'Glob',
    // An absolute path ("//" + path from the root). A relative rule is read against the
    // session's current directory, which moves when the agent runs "cd" in a command: the
    // first run in a project had every edit denied for that reason (2026-12-03).
    `Edit(/${cwd}/screens/**)`,
    `Edit(/${cwd}/flows/**)`,
    `Bash(node ${repoDir}/tools/vdt/vdt.mjs validate *)`,
    // Listing the library and pulling screens from it; the script itself keeps to the project and to the limit per turn.
    `Bash(node ${repoDir}/app/agent/library.js list ${cwd} *)`,
    `Bash(node ${repoDir}/app/agent/library.js list ${cwd})`,
    `Bash(node ${repoDir}/app/agent/library.js pull ${cwd} *)`,
    ...referenceRules(servers),
  ].join(',');
  const args = ['-p', prompt, '--output-format', 'stream-json', '--verbose',
    '--permission-mode', 'dontAsk', '--allowedTools', allowed, '--add-dir', repoDir,
    '--append-system-prompt', rules];
  if (resume) args.push('--resume', resume);
  return args;
}

/** The message for one turn: where the designer is, what is selected, what they asked. */
function buildPrompt({ text, product, screenFile, selection, references }) {
  const lines = [`Product: ${product}`];
  if (screenFile) lines.push(`Screen file: ${screenFile}`);
  if (selection) lines.push(`Selected node: ${selection.id} (${selection.use}${selection.hint ? ', "' + selection.hint + '"' : ''})`);
  else lines.push('Selected node: none');
  if (references && references.length) {
    lines.push('', 'References the designer attached:');
    for (const ref of references) {
      if (ref.kind === 'image') lines.push(`- Picture: ${ref.path} (open it and look at it)`);
      else if (ref.kind === 'file') lines.push(`- Document: ${ref.path} (read it)`);
      else if (ref.kind === 'figma') lines.push(`- Figma: ${ref.url}`);
      else if (ref.kind === 'mobbin') lines.push(`- Mobbin: ${ref.url}`);
      else lines.push(`- Link: ${ref.url}`);
    }
  }
  lines.push('', 'Request:', text);
  return lines.join('\n');
}

/**
 * Turns one line of the CLI's stream into what the window needs, or null for lines it ignores:
 *   { kind: 'session', id }            the session to resume next turn
 *   { kind: 'activity', text }         a short line on what the agent is doing
 *   { kind: 'text', text }             text the agent wrote
 *   { kind: 'result', ok, text, denied }  the end of the turn
 */
function readLine(line) {
  let event;
  try { event = JSON.parse(line); } catch { return null; }
  if (!event || typeof event !== 'object') return null;
  if (event.type === 'system' && event.subtype === 'init' && event.session_id) {
    const servers = Array.isArray(event.mcp_servers) ? event.mcp_servers.map(s => s && s.name).filter(Boolean) : [];
    return { kind: 'session', id: event.session_id, servers };
  }
  if (event.type === 'assistant' && event.message && Array.isArray(event.message.content) && !event.parent_tool_use_id) {
    for (const block of event.message.content) {
      if (block.type === 'tool_use') return { kind: 'activity', text: activity(block.name, block.input || {}) };
      if (block.type === 'text' && block.text && block.text.trim()) return { kind: 'text', text: block.text.trim() };
    }
    return null;
  }
  if (event.type === 'result') {
    const denied = Array.isArray(event.permission_denials) ? event.permission_denials.length : 0;
    return { kind: 'result', ok: !event.is_error && event.subtype === 'success', text: typeof event.result === 'string' ? event.result.trim() : '', denied, session: event.session_id || null };
  }
  return null;
}

function activity(tool, input) {
  if (tool === 'Read' || tool === 'Grep' || tool === 'Glob') return 'Reading…';
  if (tool === 'Edit' || tool === 'Write' || tool === 'MultiEdit') return 'Editing the screen…';
  if (tool === 'Bash' && /library\.js/.test(String(input.command || ''))) return / pull /.test(input.command) ? 'Pulling screens from the library…' : 'Looking through the library…';
  if (tool === 'Bash') return /vdt\.mjs/.test(String(input.command || '')) ? 'Checking the result…' : 'Working…';
  return 'Working…';
}

/**
 * Runs one turn. `onEvent` receives the events of readLine as they arrive.
 * Resolves with { ok, text, session, denied, problem }.
 */
function runTurn({ cwd, prompt, rules, repoDir, resume, servers, onEvent, logFile, command = 'claude' }) {
  return new Promise(resolve => {
    let child;
    try {
      child = spawn(command, buildArgs({ prompt, rules, repoDir, cwd, resume, servers }), { cwd, stdio: ['ignore', 'pipe', 'pipe'] });
    } catch (error) {
      resolve({ ok: false, text: '', session: resume || null, denied: 0, problem: error.message });
      return;
    }
    let buffer = '';
    let stderr = '';
    let session = resume || null;
    let result = null;
    let lastText = '';
    let seenServers = null;
    const log = logFile ? require('node:fs').createWriteStream(logFile) : null;
    if (log) log.write(JSON.stringify({ type: 'vdt_request', prompt, resume: resume || null }) + '\n');
    child.stdout.on('data', chunk => {
      if (log) log.write(chunk);
      buffer += chunk.toString('utf8');
      let newline;
      while ((newline = buffer.indexOf('\n')) !== -1) {
        const event = readLine(buffer.slice(0, newline));
        buffer = buffer.slice(newline + 1);
        if (!event) continue;
        if (event.kind === 'session') { session = event.id; if (event.servers && event.servers.length) seenServers = event.servers; }
        if (event.kind === 'text') lastText = event.text;
        if (event.kind === 'result') { result = event; if (event.session) session = event.session; }
        if (onEvent) onEvent(event);
      }
    });
    child.stderr.on('data', chunk => { stderr += chunk.toString('utf8'); });
    child.on('error', error => {
      const missing = error.code === 'ENOENT';
      resolve({ ok: false, text: '', session, denied: 0, problem: missing ? 'Claude Code was not found. Install it and sign in, then start the app from a terminal where "claude" works.' : error.message });
    });
    child.on('close', code => {
      if (log) log.end(stderr ? JSON.stringify({ type: 'vdt_stderr', text: stderr.slice(-4000) }) + '\n' : undefined);
      if (result) resolve({ ok: result.ok, text: result.text || lastText, session, servers: seenServers, denied: result.denied, problem: result.ok ? null : (result.text || 'The agent stopped with an error.') });
      else resolve({ ok: false, text: lastText, session, denied: 0, problem: (stderr.trim().split('\n').pop() || `The agent ended without a result (exit code ${code}).`) });
    });
    runTurn.current = child;
  });
}

/** Stops the turn in progress, if any. SIGINT lets the CLI end the turn cleanly. */
function stopTurn() {
  if (runTurn.current && runTurn.current.exitCode === null) runTurn.current.kill('SIGINT');
}

module.exports = { buildArgs, buildPrompt, readLine, runTurn, stopTurn, referenceRules };
