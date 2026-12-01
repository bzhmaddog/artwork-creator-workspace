# Artwork Creator workspace

The folder the Artwork Creator repositories are cloned into, side by side, with what they
share: the instructions for Claude Code (`CLAUDE.md`) and a `Makefile` to clone and update
them. The repositories themselves are ignored by this one:

- [artwork-creator-app](https://github.com/bzhmaddog/artwork-creator-app): the app and the plugin SDK
- [artwork-creator-plugins](https://github.com/bzhmaddog/artwork-creator-plugins): the official plugins
- [artwork-creator-templates](https://github.com/bzhmaddog/artwork-creator-templates): the official templates

The clones use SSH, so load your GitHub SSH key first.

## On a new computer

```sh
git clone git@github.com:bzhmaddog/artwork-creator-workspace.git artwork-creator
cd artwork-creator
make bootstrap
```

## In a folder that already holds the repositories

`git clone` needs an empty folder, so turn the existing one into the clone instead:

```sh
cd artwork-creator
git init -b main
git remote add origin git@github.com:bzhmaddog/artwork-creator-workspace.git
git fetch origin
git checkout -f -t origin/main
```

`-f` replaces the folder's `CLAUDE.md` with this repository's: keep a copy first if it has
changes worth merging.

## Make targets

- `make bootstrap`: clone the repositories that are missing.
- `make pull`: fast-forward this repository and each one's current branch; those that
  can't be (no upstream, diverged) are listed at the end.
- `make status`: each repository's branch and uncommitted changes.

Per-computer files are ignored: `.claude/settings.local.json` (such as the sandbox
setting), `.envrc`, `.env` and the IDE folders.
