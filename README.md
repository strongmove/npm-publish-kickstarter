# npm-publish-kickstarter

A TypeScript library starter configured for publishing dual ESM/CommonJS packages to GitHub Packages and consuming them from Next.js projects.

## Overview

This repository is intentionally small but includes the pieces needed for a reliable GitHub-hosted package:

- a TypeScript entry point
- dual ESM and CommonJS builds with declarations
- package-entry tests for both module systems
- GitHub Actions CI on Node.js 20, 22, and 24
- tag-triggered publishing to GitHub Packages
- weekly Dependabot updates for npm and GitHub Actions
- a Fish script that customizes package and repository metadata

## Requirements

- Node.js 20.19 or newer
- npm
- Fish, for `scripts/new-library.fish`

## Customize a new library

Run the interactive setup script:

```fish
fish scripts/new-library.fish
```

It updates:

- the package scope and description
- repository, bug, and homepage links
- the npm lockfile root metadata
- the GitHub Packages workflow scope
- the license copyright holder
- the generated README
- `.npmrc`, without writing a credential

The initializer accepts GitHub owner, package, repository, codename, and description prompts. It never asks for or persists a GitHub token.

## Development

```bash
npm ci
npm test
npm run build
```

`npm test` type-checks the source, builds both module formats, verifies declarations from ESM and CommonJS consumers, and imports both exported entry points.

## Publish to GitHub Packages

The tag must match the version in `package.json`; for example, version `0.1.0` must use tag `v0.1.0`. Pushing the tag triggers `.github/workflows/publish.yml`.

For local publishing, provide the token through the environment:

```bash
export NODE_AUTH_TOKEN=your-token
npm publish
```

Keep `.npmrc` tokenized as `${NODE_AUTH_TOKEN}`. Do not replace that expression with a real token or commit credentials.

Private GitHub Packages also require consumers to configure the package scope and provide a token with `read:packages` access.

## Files

- `src/index.ts` — minimal library entry point
- `test/index.test.mjs` — ESM and CommonJS package-boundary tests
- `scripts/new-library.fish` — interactive project initializer
- `LICENSE` — MIT terms included in the package
- `.github/workflows/ci.yml` — build, test, and package checks
- `.github/workflows/publish.yml` — version-checked GitHub Packages publishing
- `.github/dependabot.yml` — weekly dependency and action updates
- `.npmrc` — tokenized runtime registry configuration
