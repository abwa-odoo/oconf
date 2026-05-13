# Rehydrate prompt for a fresh-install agent

Hand this prompt (or its contents) to a Claude Code agent running on the freshly
installed Arch system, after the user has cloned `oconf` and run `install.sh`.

---

## Context for you, the agent

The user has just reinstalled their laptop (Ubuntu → Arch Linux) and switched from
fish to zsh. Their previous workstation had 377 Odoo customer/project repos cloned
under `~/ODOO/src/odoo-psae/`. We captured an inventory of those repos before the
reinstall (`manifest.tsv` in this directory), and your job is to re-clone them
into the new home directory so the user can resume work.

## Prerequisites — check these BEFORE running the script

Run each check and only continue if all pass. If anything fails, stop and surface
it to the user; do not try to "fix" SSH keys or credentials autonomously.

1. **GitHub SSH access**:
   ```
   ssh -T git@github.com
   ```
   Should print something like `Hi abwa-odoo! You've successfully authenticated…`.
   If it errors, the user needs to set up an SSH key and add it to GitHub before
   you can do anything useful.

2. **Some repos use a non-default SSH host alias** (`abduwaly.github.com` appears
   in the manifest — see the `atawla-core` row). If that alias isn't in
   `~/.ssh/config` on the new machine, those specific clones will fail. Surface
   the list of failures at the end; don't preemptively configure SSH.

3. **`git` and `unzip` installed**, network reachable.

4. **Target directory state**: confirm `~/ODOO/src/odoo-psae/` either doesn't exist
   or only contains repos already listed in the manifest. Don't delete or move
   anything if it's already populated — the script is idempotent and will skip
   existing repos.

## What to run

```
cd <path-to-this-directory>
./rehydrate.sh
```

By default it clones into `~/ODOO/src/odoo-psae`. Override with a positional
argument: `./rehydrate.sh /some/other/path`.

The script:
- Reads `manifest.tsv` (tab-separated: `relative_path`, `origin_url`, `branch`)
- Skips repos where `.git/` already exists
- Skips the one row with `NO_REMOTE` (a local-only `psae-demo` directory)
- After cloning, checks out the recorded branch; if that branch no longer exists
  on the remote, leaves the clone on its default branch and prints a WARN
- Prints a summary at the end and exits non-zero if any repo failed

## How to handle failures

Common failure modes and what to do:

| Symptom | Likely cause | Action |
|---|---|---|
| `Permission denied (publickey)` | SSH key not on GitHub | Stop. Ask user to add their public key to GitHub. |
| `Could not resolve hostname abduwaly.github.com` | Missing SSH host alias | Ask user if they want the alias re-added to `~/.ssh/config`. |
| `Repository not found` | Repo was archived/deleted, or user lost access | Skip and report. Don't retry. |
| `error: pathspec '<branch>' did not match any file(s) known to git` | Branch was deleted on remote since manifest was captured | Already handled — script prints WARN and continues. |
| Slow / hangs | Large repos + slow network | Wait. Don't kill. |

**Do not** auto-retry failures in a loop. Report them once, let the user decide.

**Do not** delete partial clones — leave them so the user can inspect.

## After rehydration

- Print a clear summary: total / cloned / skipped / failed counts (the script
  does this, but call it out in your reply).
- If failures occurred, list them grouped by likely cause if you can tell.
- Suggest: `cd ~/ODOO/src/odoo-psae && ls | wc -l` as a quick sanity check
  against the expected total (377 including `psae-demo` no-remote).
- The user's shell setup is on the `zsh-port` branch of this same `oconf` repo
  (this branch is built on top of it). If they haven't run `install.sh` yet,
  remind them to before they start working.

## What NOT to do

- Don't `git pull` anything that's already cloned. The manifest captured a moment
  in time; the user's branches may be ahead of origin and a pull could create
  surprises. Only clone what's missing.
- Don't add or modify `~/.ssh/config` without asking.
- Don't recreate the directory structure if it's already partially populated —
  trust the idempotency of `rehydrate.sh`.
- Don't push anything from these repos back to remotes; this script is read-only
  on the network side after cloning.
