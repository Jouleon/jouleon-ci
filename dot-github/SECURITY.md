# Security policy

## Reporting a vulnerability

Please do **not** open a public issue for a security problem.

Report it privately through GitHub: open the repository concerned, go to
**Security › Report a vulnerability** (private vulnerability reporting is switched on in every
repository of the organisation [jouleon](https://github.com/jouleon)). If you are not sure which
repository is affected, report it in [jouleon/jouleon](https://github.com/jouleon/jouleon/security/advisories/new).

Please include the affected version, the platform and the steps to reproduce. You get a first
answer within 7 days. Fixes are released as a patch version and credited in the advisory unless
you prefer otherwise.

## Supported versions

Only the latest release receives security fixes. Jouleon runs locally; it has no server
component of its own. Areas of particular interest are project and library file import
(`jouleon-io`, `jouleon-library`), the MCP server (`jouleon-mcp`) and the AI assistant's tool
calls (`jouleon-ai`).

This file is the organisation default (repository `jouleon/.github`). A repository with its own
`SECURITY.md` uses that one instead.
