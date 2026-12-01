# Artwork Creator workspace

This folder is a small repository of its own (`bzhmaddog/artwork-creator-workspace`: this
file, the `Makefile`, `.gitignore`). It holds three other repositories, ignored by it, and
each has its own CLAUDE.md with its rules. Read the CLAUDE.md of the repository you work in,
and run git commands inside the one you are changing: commit to each on its own.

- `artwork-creator-app/`: the desktop app (Rust, egui), and in the same Cargo workspace the
  plugin SDK (`plugin-sdk/`: Rust crate `artwork-plugin-sdk`, C header, and the Python SDK
  `plugin-sdk/python/artwork_plugin_sdk.py`). GitHub: `bzhmaddog/artwork-creator-app`.
- `artwork-creator-plugins/`: the official plugins (Rust and Python) and their index,
  `plugins.json`, which the app downloads from. GitHub: `bzhmaddog/artwork-creator-plugins`.
- `artwork-creator-templates/`: the official templates and their index, `templates.json`.
  GitHub: `bzhmaddog/artwork-creator-templates`. Its design is
  `artwork-creator-templates/docs/design.md`; the app's side of it is
  `artwork-creator-app/docs/template-repository.md`.

`make bootstrap` clones the missing repositories, `make pull` fast-forwards them all and
`make status` shows their branches and changes.

## Git: ask first

- **Never commit, push, tag, open or merge a pull request, or change GitHub settings
  unless the user says so in that request.** "Do it" or "fix it" means editing the files
  and running the checks, then stopping with the changes unstaged. Permission for one
  commit or pull request doesn't cover later work.
- Creating a local branch for new work is fine. Branch from an up-to-date `main`
  (`git pull --ff-only` first: the user merges pull requests on GitHub, so local `main`
  is often behind).
- Before changing a repository, check `git status`: the user may have uncommitted work.

## Secrets

Never read `.env` or `.envrc` files, in this folder or any repository: not with a file
read, `cat`, `grep`, `source` or any other command, not even in part. They hold
per-computer secrets and settings. If a task needs a value from one, ask the user.

## Which repository

- When the user says "the fix", "the test" or "CI", check which repository they mean
  (their open file is a good hint), and ask if it's unclear. Don't guess.
- `gh` works per repository: run it in the right folder (`gh run list`,
  `gh run view <id> --log-failed`).
- Re-running a failed GitHub job runs the same commit again. A failure caused by the code
  stays failed: look at the log, and at whether a later commit already fixed it.

## How the repositories meet

- **The SDK.** Rust plugins take `artwork-plugin-sdk` from GitHub at an SDK release tag
  (`artwork-plugin-sdk = { git = ".../artwork-creator-app", tag = "sdk-vX.Y.Z" }`), not
  from the local `artwork-creator-app/plugin-sdk`. An SDK change isn't seen by the plugins
  until its `sdk-vX.Y.Z` tag is pushed and a plugin's tag is raised; the SDK can be released
  without the app (`make version-bump SDK=minor`, "Releasing the plugin SDK alone" in
  `artwork-creator-app/docs/releasing.md`). To try an unreleased SDK locally, run
  `make sdk-local` in the plugins repository: a `paths` override in its git-ignored
  `.cargo/config.toml` that leaves `Cargo.lock` on the SDK from GitHub (`make sdk-github`
  removes it). CI has only the plugins repository, so it always builds against GitHub.
- **Python plugins** run with the SDK of the app they are installed in; their `engines.sdk`
  and `engines.app` say which they need.
- **SDK changes** (ABI, parameters, Python API) usually need both sides: the SDK and app in
  the app repository, then the plugins moved to it ("Moving to a newer app or SDK" in
  `artwork-creator-plugins/docs/publishing.md`).
- **Trying plugins before a release:** `make serve` in the plugins repository, then add
  `http://127.0.0.1:8765/plugins.json` in the app's plugin manager.
- **The official index.** The app reads the official repository's `plugins.json` from
  the URL in `OFFICIAL` (`artwork-creator-app/src/render/effects/repository.rs`).
  Installed plugins go in a folder named after a hash of the repository URL
  (`plugin::origin`), and their effect ids, saved in documents, start with that hash.
  Changing a repository's URL therefore needs `origin()` to keep the old hash.
- **Releases.** App releases are tags `vX.Y.Z`, SDK releases `sdk-vX.Y.Z`. Plugin releases
  are tags `<id>-<version>` (`make tag`); each opens an "Index <id>-<version>" pull request
  that the user merges.
- **Templates.** The templates repository follows the plugins' model: tags `<id>-<x.y>`
  (the `x.y` version of `template.json`), a zip and a thumbnail per version on a GitHub
  release, an "Index" pull request, and `templates.json` on GitHub Pages
  (`https://bzhmaddog.github.io/artwork-creator-templates/templates.json`). It needs nothing
  from the app: its scripts check `template.json` and draw thumbnails themselves; the
  geometry is checked in the app's template editor. The app doesn't read the index yet.

## This file

CLAUDE.md files (this one and each repository's) hold lasting rules and how the
repositories fit together, never work-in-progress status: no current branches, pending
steps or dated notes.

## Style and checks

U.S. English in code, comments and docs, in every repository. Before finishing, run the
repository's checks:

- artwork-creator-app: `make test` (Rust workspace, scripts and Python SDK tests); the
  pre-commit hook also runs fmt, clippy for Linux and Windows, and coverage
  (`make pre-commit`).
- artwork-creator-plugins: `make check` (validate, lint, duplication, test, clippy, fmt).
- artwork-creator-templates: `make check` (validate, ruff, mypy, tests).
