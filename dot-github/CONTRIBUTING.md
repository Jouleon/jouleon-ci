# Contributing to Jouleon

Contributions are welcome: bug reports, reference cases, documentation and code.

## Licence of contributions

Jouleon is dual-licensed under the GNU AGPL v3 or later and a commercial licence
([LICENSING.md](https://github.com/jouleon/jouleon/blob/main/LICENSING.md)). So that both stay possible, every contributor accepts the
[Contributor Licence Agreement](https://github.com/jouleon/jouleon/blob/main/CLA.md) once before the first pull request is merged. You keep
the copyright in your work.

To accept it, add this sentence to your first pull request description, or as a comment on it:

> I have read the Jouleon Contributor Licence Agreement (CLA.md, version 1.0) and I agree to it.

A sign-off (`git commit -s`, DCO) alone is not enough, because it does not cover the commercial
licence.

## How to contribute

- Development setup and build commands: [docs/development.md](https://github.com/jouleon/jouleon/blob/main/docs/development.md).
- Rules for code, units, tests and physics verification: [AGENTS.md](https://github.com/jouleon/jouleon/blob/main/AGENTS.md). They apply to
  human contributors as well.
- Run `scripts/check.sh` before opening a pull request and fill in the pull request template.
- New dependencies must have a permissive licence (MIT, Apache-2.0, BSD, ISC, Zlib or similar).
  Copyleft libraries (GPL, LGPL, AGPL) cannot be linked, because they would prevent the
  commercial licence.

## Repositories

Jouleon is split into several repositories in the organisation
[jouleon](https://github.com/jouleon). Each one has its own `AGENTS.md` with the rules of its
area; the umbrella repository [jouleon/jouleon](https://github.com/jouleon/jouleon) holds the
roadmap, the reference cases and the product releases. A change that spans repositories gets
one pull request per repository with the label `cross-repo`, each linking the others.

This file is the organisation default (repository `jouleon/.github`). A repository with its own
`CONTRIBUTING.md` uses that one instead.
