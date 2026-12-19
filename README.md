# jouleon-ci

Shared CI and repository settings for the repositories of the organisation
[jouleon](https://github.com/jouleon). Plan: milestone v3.0.0, step R2
([jouleon/jouleon#321](https://github.com/jouleon/jouleon/issues/321)) of
[docs/roadmap/multi-repo-strategy.md](https://github.com/jouleon/jouleon/blob/main/docs/roadmap/multi-repo-strategy.md).

All Jouleon repositories are public, so the workflows need no token or secret.

## Reusable workflows

| Workflow | What it runs | Main inputs |
|----------|--------------|-------------|
| [`rust.yml`](.github/workflows/rust.yml) | `cargo fmt --check`, `cargo clippy -- -D warnings`, `cargo test` | `os` (JSON list of runners), `clippy-args`, `test-args`, `pre-test` |
| [`deny.yml`](.github/workflows/deny.yml) | `cargo-deny check` with the caller's `deny.toml` (permissive licences only) | `command` |
| [`msrv.yml`](.github/workflows/msrv.yml) | `cargo check --locked` with the minimum supported Rust version | `toolchain` (default `1.95`) |
| [`targets.yml`](.github/workflows/targets.yml) | `cargo check` for `aarch64-linux-android` and `wasm32-unknown-unknown` (Apple targets only from v4.0.0) | `targets`, `packages` |

A building block repository copies [`templates/ci.yml`](templates/ci.yml) to
`.github/workflows/ci.yml` and [`templates/dependabot.yml`](templates/dependabot.yml) to
`.github/dependabot.yml`. Callers use the moving major tag `v1`, which the maintainer sets on
`main` after a reviewed change (`git tag -f v1 && git push -f origin v1`); a breaking change of
an input gets `v2`.

PR CI runs Linux only; Windows runs on `main`, manual runs and PRs labelled `ci:full`
(saves Actions minutes, decision of 2026-11-28).

## Scripts

Run them on your own computer with `gh` logged in as an organisation owner, and `jq`. Every
script has `--dry-run`, which prints the API calls without sending them.

- [`scripts/repo-settings.sh`](scripts/repo-settings.sh) `[--umbrella] [--check NAME]... owner/repo`
  – secret scanning with push protection, Dependabot alerts and security updates, private
  vulnerability reporting, read-only `GITHUB_TOKEN`, Actions approval for fork PRs of external
  contributors, merge commits only, wiki off (on with `--umbrella`), ruleset `main` (no force
  push or deletion, PR required, required checks from `--check`).
- [`scripts/labels.sh`](scripts/labels.sh) `owner/repo...` – creates or updates the shared
  labels of [`labels.json`](labels.json) (`agent-task`, `cross-repo`, `ci:full`, `role:*`,
  `status:*`, `phase:v3.0`).

Set once in the browser (no REST API):

- Organisation › Settings › Repository › Repository defaults › labels: the labels of `labels.json`,
  so new repositories get them at creation.
- Umbrella only: Settings › Wiki › Restrict editing to collaborators only.
- CLA Assistant before the first external PR ([jouleon/jouleon#256](https://github.com/jouleon/jouleon/issues/256)).

## Organisation `.github` repository

[`dot-github/`](dot-github) holds the content of the public repository `jouleon/.github`:
issue and PR templates (with the CLA notice), `CONTRIBUTING.md`, `SECURITY.md` and the
organisation profile `profile/README.md`. GitHub uses these files for every repository of the
organisation that has none of its own. Copy the folder's content to the root of `jouleon/.github`.

## Licence

AGPL-3.0-or-later, like Jouleon ([LICENSE](LICENSE)).
