# homebrew-codegraph

[简体中文](README.zh-CN.md)

Personal Homebrew tap for [CodeGraph](https://github.com/colbymchenry/codegraph).
The formula installs the upstream self-contained release bundle (vendored Node
runtime + compiled app), so no system Node, npm, or build step is required.

## Install

Homebrew 7 requires third-party taps to be trusted before their formulae load,
so trust the tap once per machine:

```bash
brew tap lizijing98/codegraph
brew trust lizijing98/codegraph
brew install codegraph

codegraph --version
```

### Homebrew 7 tap trust

Skipping the trust step fails with:

```
Error: Refusing to load formula lizijing98/codegraph/codegraph from untrusted tap lizijing98/codegraph.
```

`brew trust lizijing98/codegraph` trusts the whole tap (all current and future
formulae); `brew trust --formula lizijing98/codegraph/codegraph` trusts only
this formula. Trust records live in `~/.homebrew/trust.json` (or
`$XDG_CONFIG_HOME/homebrew/trust.json`), so they are per-user and per-machine:
run it once on each new machine. Check the current list with `brew trust`.

## Version management

```bash
brew update
brew outdated lizijing98/codegraph/codegraph
brew upgrade lizijing98/codegraph/codegraph
brew pin codegraph          # skip during brew upgrade
brew unpin codegraph
brew uninstall codegraph
```

Do not run `codegraph upgrade` after installing via brew: the built-in
self-updater replaces files inside the Cellar and drifts away from brew's
record. Use `brew upgrade codegraph` instead.

## How the automation works

`.github/workflows/bump.yml` runs every 6 hours (and can be triggered manually
from the Actions tab with an optional upstream tag).

Each run invokes `scripts/bump-formula.rb`, which:

1. resolves the latest upstream tag from GitHub's `/releases/latest` redirect
   (no GitHub API rate limit);
2. downloads the `SHA256SUMS` asset published with that release;
3. rewrites the `version` line and the four platform `sha256` lines in
   `Formula/codegraph.rb`, anchored by the `# CODEGRAPH_*` markers;
4. commits and pushes only when the formula actually changed.

The script is idempotent and works locally too:

```bash
ruby scripts/bump-formula.rb           # latest
ruby scripts/bump-formula.rb v1.2.3    # specific tag
```

## First-time setup

1. In **Settings → Actions → General → Workflow permissions**, select
   **Read and write permissions** so the workflow can push commits.
2. Wait for the scheduled run, or trigger it manually from the Actions tab.

## Troubleshooting

- Updates only appear after `brew update` refreshes this tap. `brew outdated`
  uses a 24-hour auto-update interval for short names, 5 minutes for fully
  qualified names, so prefer `brew update && brew outdated lizijing98/codegraph/codegraph`.
- Do not set `HOMEBREW_NO_AUTO_UPDATE=1`, or auto-refresh stops entirely.
- A pinned formula is skipped by `brew outdated`; run `brew unpin codegraph`.
- If upstream renames its release assets or changes the `SHA256SUMS` format,
  update `scripts/bump-formula.rb` accordingly.
