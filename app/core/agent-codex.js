// One agent turn through the Codex CLI, non-interactive ("codex exec").
// Flags and stream shape follow the Codex non-interactive mode documentation
// (learn.chatgpt.com/docs/non-interactive-mode, read 2026-12-03). First run against the real CLI on
// 2026-12-03 (context.md). Its sandbox does not limit commands the way Claude's allow list does
// (tasks.md S3-4, open).
//
// Differences from the Claude adapter, which the rest of the app does not see:
// - Limits come from Codex's sandbox, not from an allow list: "workspace-write" lets it write
//   inside the folder it is started in (the whole project, not only screens/) and nothing
//   outside. The app therefore restores project.json itself if a turn touches it.
// - There is no flag for standing instructions, so the rules go at the top of the first
//   message of a conversation.
// - The project folder is not a git repository, so the git check is skipped.

const { spawn } = require('node:child_process');

function buildArgs({ prompt, rules, cwd, resume }) {
  const flags = ['exec', '--json', '--sandbox', 'workspace-write', '--skip-git-repo-check', '-C', cwd];
  if (resume) return [...flags, 'resume', resume, prompt];
  return [...flags, `${rules}\n\n---\n\n${prompt}`];
}

/** Same result shape as agent-claude.readLine. */
function readLine(line) {
  let event;
  try { event = JSON.parse(line); } catch { return null; }
  if (!event || typeof event !== 'object') return null;
  if (event.type === 'thread.started' && event.thread_id) return { kind: 'session', id: event.thread_id };
  const item = event.item;
  if ((event.type === 'item.started' || event.type === 'item.completed') && item) {
    if (item.type === 'agent_message' && event.type === 'item.completed' && item.text && item.text.trim()) return { kind: 'text', text: item.text.trim() };
    if (item.type === 'command_execution' && event.type === 'item.started') return { kind: 'activity', text: /vdt\.mjs/.test(String(item.command || '')) ? 'Checking the result…' : 'Reading…' };
    if (item.type === 'file_change') return { kind: 'activity', text: 'Editing the screen…' };
    return null;
  }
  if (event.type === 'turn.completed') return { kind: 'result', ok: true, text: '', denied: 0, session: null };
  if (event.type === 'turn.failed' || event.type === 'error') {
    const message = (event.error && event.error.message) || event.message || 'The agent stopped with an error.';
    return { kind: 'result', ok: false, text: String(message), denied: 0, session: null };
  }
  return null;
}

function runTurn({ cwd, prompt, rules, resume, onEvent, logFile, command = 'codex' }) {
  return new Promise(resolve => {
    let child;
    try {
      child = spawn(command, buildArgs({ prompt, rules, cwd, resume }), { cwd, stdio: ['ignore', 'pipe', 'pipe'] });
    } catch (error) {
      resolve({ ok: false, text: '', session: resume || null, denied: 0, problem: error.message });
      return;
    }
    const log = logFile ? require('node:fs').createWriteStream(logFile) : null;
    if (log) log.write(JSON.stringify({ type: 'vdt_request', agent: 'codex', prompt, resume: resume || null }) + '\n');
    let buffer = '';
    let stderr = '';
    let session = resume || null;
    let result = null;
    let lastText = '';
    child.stdout.on('data', chunk => {
      if (log) log.write(chunk);
      buffer += chunk.toString('utf8');
      let newline;
      while ((newline = buffer.indexOf('\n')) !== -1) {
        const event = readLine(buffer.slice(0, newline));
        buffer = buffer.slice(newline + 1);
        if (!event) continue;
        if (event.kind === 'session') session = event.id;
        if (event.kind === 'text') lastText = event.text;
        if (event.kind === 'result' && !(result && !result.ok)) result = event; // a failure is not replaced by a later line
        if (onEvent) onEvent(event);
      }
    });
    child.stderr.on('data', chunk => { stderr += chunk.toString('utf8'); });
    child.on('error', error => {
      const missing = error.code === 'ENOENT';
      resolve({ ok: false, text: '', session, denied: 0, problem: missing ? 'Codex was not found. Install it and sign in, then start the app from a terminal where "codex" works.' : error.message });
    });
    child.on('close', code => {
      if (log) log.end(stderr ? JSON.stringify({ type: 'vdt_stderr', text: stderr.slice(-4000) }) + '\n' : undefined);
      if (result && result.ok) resolve({ ok: true, text: lastText, session, denied: 0, problem: null });
      else if (result) resolve({ ok: false, text: lastText, session, denied: 0, problem: result.text });
      else resolve({ ok: false, text: lastText, session, denied: 0, problem: stderr.trim().split('\n').pop() || `The agent ended without a result (exit code ${code}).` });
    });
    runTurn.current = child;
  });
}

function stopTurn() {
  if (runTurn.current && runTurn.current.exitCode === null) runTurn.current.kill('SIGINT');
}

module.exports = { buildArgs, readLine, runTurn, stopTurn };
