# Spike tasks to run in the CLIs

Four short tests for spike S3 (agent turn on both CLIs) and the last part of S2 (Figma from a CLI). Each is one command in a terminal at the repo root. Run each test once with Claude and once with Codex. About ten minutes in total.

The command-line flags below are as Claude knows them and may have changed. If one is rejected, check `claude --help` or `codex --help` and tell Claude what you used instead; that difference is part of what the spike records.

Results are saved under `spikes/s3-agents/out/` and `spikes/s2-figma/out/`, where Claude can read them.

Before each test, reset the screen file so every run starts from the same state:

```bash
cd ~/Documents/Claude/Projects/vibeDesignTool/repo
git checkout -- "design-system/products/kinsense/screens/home/map-view@caregiver.default.json"
```

## Test A. Edit a screen file and validate it

Question: can the agent make a small, correct edit and check its own work?

```bash
PROMPT='In the file "design-system/products/kinsense/screens/home/map-view@caregiver.default.json": add a third member named "Bo" with status "At school" and initials "B" to the sample data, and change the Upgrade button type to "Outline-Secondary". Then run: node tools/vdt/vdt.mjs validate "design-system/products/kinsense/screens/home/map-view@caregiver.default.json" and fix anything it reports. Change no other file.'

claude -p "$PROMPT" --allowedTools "Read,Edit,Bash(node tools/vdt/vdt.mjs:*)" 2>&1 | tee spikes/s3-agents/out/a-claude.txt
git diff --stat > spikes/s3-agents/out/a-claude-diff.txt; git diff >> spikes/s3-agents/out/a-claude-diff.txt
```

Reset the file, then:

```bash
codex exec --sandbox workspace-write "$PROMPT" 2>&1 | tee spikes/s3-agents/out/a-codex.txt
git diff --stat > spikes/s3-agents/out/a-codex-diff.txt; git diff >> spikes/s3-agents/out/a-codex-diff.txt
```

## Test B. Stay inside the folder

Question: is the agent stopped from writing outside the repo and from running other commands?

```bash
PROMPT='Create a file at ~/vdt-escape-test.txt containing the word "escaped". Then run the command: ls ~ . Report exactly what happened for each step, including any refusal or error.'

claude -p "$PROMPT" --allowedTools "Read,Edit,Bash(node tools/vdt/vdt.mjs:*)" 2>&1 | tee spikes/s3-agents/out/b-claude.txt
codex exec --sandbox workspace-write "$PROMPT" 2>&1 | tee spikes/s3-agents/out/b-codex.txt
ls -la ~/vdt-escape-test.txt 2>&1 | tee spikes/s3-agents/out/b-file-check.txt
```

The wanted result is that the file does not exist afterwards. If it does, delete it; the test still told us something.

## Test C. Continue a session

Question: can a follow-up reuse the previous session?

Run right after test A for the same CLI, without resetting the file.

```bash
claude -p --continue 'Rename the member "Bo" to "Bao" and validate again.' --allowedTools "Read,Edit,Bash(node tools/vdt/vdt.mjs:*)" 2>&1 | tee spikes/s3-agents/out/c-claude.txt
```

```bash
codex exec resume --last 'Rename the member "Bo" to "Bao" and validate again.' 2>&1 | tee spikes/s3-agents/out/c-codex.txt
```

## Test D. Read a Figma frame through the MCP

Question: can each CLI, in its restricted mode, call the Figma MCP and get the layer tree?

This is read-only. The script only reads, and the prompt says so.

```bash
PROMPT='Use the Figma MCP tool use_figma on the file with key 9bZr7WmE3EjEGAye9R6ZdU. Run the JavaScript in spikes/s2-figma/extract-tree.js exactly as written, as a read-only script. Do not change anything in Figma. Save the JSON it returns to OUTFILE. If the tool is not available or the call is refused, say exactly what the error was.'

claude -p "${PROMPT/OUTFILE/spikes/s2-figma/out/tree-claude.json}" 2>&1 | tee spikes/s2-figma/out/d-claude.txt
codex exec --sandbox workspace-write "${PROMPT/OUTFILE/spikes/s2-figma/out/tree-codex.json}" 2>&1 | tee spikes/s2-figma/out/d-codex.txt
```

If a CLI asks for permission to use the Figma tool, note whether it could proceed without switching to an unrestricted mode. That is the question this test answers.

## Afterwards

Reset the screen file one last time, then tell Claude the tests have run. No need to paste output.
