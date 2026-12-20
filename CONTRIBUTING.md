# Contributing

Thanks for helping with `dsh-browser`. This repository contains two packages
published together as one DeepSeek Harness plugin:

- `@hy-sde-org/dsh-browser` — the host-plane `ctx.browser` service
  (`packages/browser/browser`);
- `@hy-sde-org/dsh-tool-browser` — the model-facing `browser` tool
  (`packages/browser/tool-browser`).

## Prerequisites

- Node.js 22.19 or newer
- pnpm 11 or newer
- a Chrome-family browser for the live integration tests (the suite skips
  cleanly when no browser executable is available)

## Development

```bash
pnpm install
pnpm check         # strict typecheck of both packages
pnpm test          # browser + tool-browser tests
pnpm build         # package builds into dist/
pnpm pack:all      # verify both npm tarballs
```

The test suite is fixture-based, except for the live `ctx.browser` tests that
launch the local Chrome/Chromium when present. `service.spec.ts` exercises the
real browser flow (open / run / observe / click / type / screenshot / close).

## Ground rules

- **Preserve upstream attribution.** Ported oh-my-pi code and vendored
  Playwright ARIA bundle sources stay attributed; see
  [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
- **Keep `patchright` optional.** The `app.patch` backend loads `patchright`
  lazily through a computed import; it must not become a hard runtime
  dependency.
- **Keep the browser backends coherent.** Spawned browsers (`launch` and
  `patch`) receive the stealth launch profile, UA/client-hints override, and
  probe-gated fingerprint patches; attach and relay browsers belong to their
  owners and must not be altered by that layer.
- **Keep relay security local.** The relay binds loopback only, `/cdp` rejects
  browser `Origin`s, `/ext` accepts only valid `chrome-extension://` origins,
  and optional token gating stays supported.
- **Keep tabs session-scoped.** The tool namespaces tab keys by session id so
  concurrent sessions cannot steer each other's tabs.
- **Keep ARIA refs and observations cheap.** Prefer snapshots over
  screenshots; observation reads rerun once when a mid-read navigation destroys
  the execution context.

## Public release

The packages are published as prebuilt public npm artifacts. Do not publish
TypeScript sources or ask users to approve a Git dependency's build script.

Run the non-publishing release gate from a clean worktree:

```bash
pnpm release:check
```

The release owner must be logged in to the public npm registry and be able to
publish `@hy-sde-org/*` packages. Never send an npm password, OTP, or token
through chat or commit it to the repository. To run the same gate and publish
the exact package versions (browser first, then tool-browser):

```bash
npm login
pnpm release:publish
```

After publication, verify the registry artifacts:

```bash
npm view @hy-sde-org/dsh-browser version
npm view @hy-sde-org/dsh-tool-browser version
```
