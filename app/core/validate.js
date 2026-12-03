// Runs the validator (tools/vdt) on a screen file and returns its JSON result.

const path = require('node:path');
const { execFile } = require('node:child_process');

function validate(repoDir, screenFile) {
  return new Promise(resolve => {
    const vdt = path.join(repoDir, 'tools', 'vdt', 'vdt.mjs');
    // ELECTRON_RUN_AS_NODE makes the app's own binary behave as plain node, so no separate node is needed.
    execFile(process.execPath, [vdt, 'validate', screenFile, '--json'], { env: { ...process.env, ELECTRON_RUN_AS_NODE: '1' } }, (error, stdout) => {
      try {
        const result = JSON.parse(stdout);
        resolve({ ran: true, errors: result.errors, warnings: result.warnings, issues: result.results[0].issues });
      } catch {
        resolve({ ran: false, errors: 0, warnings: 0, issues: [], problem: error ? error.message : 'The validator gave no result.' });
      }
    });
  });
}

module.exports = { validate };
