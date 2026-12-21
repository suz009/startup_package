# Feature 9: a memory limit for heavy runs (`safe-run`)

**What it gives your repo.** One command, `safe-run`, that runs anything heavy (analysis
pipelines, model fitting, parallel workers, builds, full test suites) under a hard memory
limit. If the run tries to use more, only that run is stopped (exit 137); the rest of the
computer, the editor and every other agent session keep going. It exists because on
2026-12-20 one R run used all the memory and took down VS Code and every session.

Nothing about the computer is assumed. The default limit is **60% of the computer's own
memory**, read at every run, so the same file works on an 8 GB laptop and a 64 GB desktop.

```
safe-run <command> [args…]            # limit: 60% of this computer's memory, no swap
SAFE_RUN_MEM=50% safe-run <command>   # another share (10%–90%)
SAFE_RUN_MEM=4G  safe-run <command>   # a fixed limit (M or G)
SAFE_RUN_SHOW=1  safe-run <command>   # print the limit in force
```

**Needs:** Linux with systemd's user manager (Ubuntu, including WSL2 with systemd on). The
limit is a systemd "scope" with `MemoryMax`, and the command only starts once the limit is
seen to be in force. Where systemd cannot set it (macOS, a container without systemd), the
command refuses to run (exit 3) rather than running without a limit.

## Install (for an LLM agent)

1. Copy `safe-run` and `install-safe-run.sh` into the repo's scripts folder (e.g.
   `scripts/` or `2_scripts/tools/`). Keep both files together; the installer installs the
   `safe-run` beside it.
2. Run `bash <that folder>/install-safe-run.sh`. It copies `safe-run` to `~/.local/bin`
   (another folder: `SAFE_RUN_BIN=/dir`), then checks that a small run passes and that a
   400 MB run under a 100 MB limit is stopped. A "Killed" line during that check is expected.
   Make sure `~/.local/bin` is on `PATH`.
3. Add the rule to the repo's agent instructions (CLAUDE.md / AGENTS.md):

   > **Never crash the computer.** Run anything heavy through `~/.local/bin/safe-run <command>`.
   > If it refuses or is missing, don't run the command without a limit. One heavy run at a
   > time across all agents; at most 6 parallel workers; try new parallel code on a small piece
   > first. If a run is killed, find the cause before running it again. Put this rule in the
   > brief of every helper you start.

4. If the repo has tests, OpenQuali's `tests/test_safe_run.py` is a ready model (argument
   checks everywhere; the limit checks skip where systemd is absent).

## Provenance

Written in the **OpenQuali** repository on 2026-12-21 (`scripts/safe-run`, the source of
truth; re-copy from there for the latest), from a first version made the day before in
`nw-data-commons-awareness-poll` (fixed 8 GB limit), generalised at the user's request so
that the limit follows the computer's own memory.
