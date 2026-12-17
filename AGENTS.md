# Working on dotfiles

This repository configures a personal macOS development machine, and with the
minimal profile the terminal of remote macOS and Linux machines used over SSH.
Keep `.zshrc` and the minimal-profile files working on both. The checkout
may be linked into a live home directory, so tracked configuration edits can
immediately affect running applications. Read README.md when changing setup,
prerequisites, link targets, or local customization.

## Scope and workflow

- Keep edits focused and preserve personal themes, app choices, and package
  inventories unless there is evidence they are obsolete. The Homebrew lists
  include dependencies; being unfamiliar is not grounds for removal.
- Work on a dedicated branch in a new worktree under
  `~/dev/worktrees/github.com/franzgollhammer/dotfiles/<branch>/`. Never commit,
  push, or merge to `main`. Ask for permission before any merge.
- Save plans in `.claude/plans/` with three options where practical, their tradeoffs,
  and unresolved questions. This directory is intentionally ignored.
- Store local credentials in ignored `.env` files. Preserve local settings and
  generated data; never include credentials, caches, or machine logs in commits.

## Setup and shell changes

- `scripts/dotfiles_setup` is the sole setup entry point and owns the symlink
  mapping. Update the README mapping when changing targets. It installs only
  kraxl, through `scripts/lib/kraxl_install`, and never when `--home` is given.
- Keep setup compatible with macOS `/bin/bash` 3.2. Quote paths, resolve sources
  from the running checkout, and preserve idempotence and dry-run behavior.
- Preflight missing sources, blocked parents, and existing destinations before
  changing anything. Preserve conflicts through explicit `--backup`. Explicit
  `--force` may delete conflicting files and links only; never replace
  conflicts with recursive deletion or an implicit force option.
- Link individual files for applications that share config directories with
  local state. Keep the default tmux init in
  the repository; customization belongs in project or home `.tmux_init` files.
- Preserve source comments that identify theme provenance and cross-terminal
  palette relationships. Avoid vendoring plugins already installed externally.
- Add a shebang and short usage comment to new scripts, and mark runnable scripts
  executable. Name helpers `topic_action[_resource]`, for example
  `tmux_switch_session` or `processes_kill_node`. Document macOS-only dependencies
  in README.md.
- Put helpers that only scripts or `.zshrc` call in `scripts/lib/`: it is not on
  `PATH`, `scripts_run` does not list it, and callers use the full path.

## Validation and completion

- Check modified shell syntax first with its declared interpreter. Use ShellCheck
  for Bash/POSIX scripts; `.zshrc` requires zsh.
- Exercise symlink mutations only in temporary directories with `--home`. Check
  dry runs, reruns, existing files/directories, and dangling links when setup
  behavior changes. Do not repoint the live home directory during a review.
- Run the full suite through the `Dotfiles checks` GitHub Actions workflow, never
  locally. Local checks should stay limited to relevant files or specific cases.
  Follow the same restriction in Docker: run only relevant spec files locally.
- Finish with `git diff --check`, a review of every changed file, and a report of
  checks run, failures or untested behavior, and any machine-specific assumptions.
  Keep unrelated fixes out of a focused change.
