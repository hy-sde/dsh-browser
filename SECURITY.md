# Security policy

## Reporting a vulnerability

Please report security issues privately rather than in public issues.

- **Email**: hui.sde.us@gmail.com (preferred)
- **GitHub**: use the repository's private vulnerability reporting form
  (Security → Report a vulnerability)

You can expect an acknowledgment within 3 business days and a coordinated fix
timeline after triage.

## Security notes for this project

- `@hy-sde-org/dsh-browser` spawns a local Chrome-family browser (with a
  temporary seeded profile that is removed on close), attaches to a CDP
  endpoint, or drives the user's own tabs through the relay and companion MV3
  extension.
- The relay server binds `127.0.0.1` only and impersonates Chrome's CDP
  discovery endpoint. Anyone who can reach that port can drive the attached
  browser, so keep it loopback-only and configure `relayToken` when other local
  users or processes share the host. `/cdp` rejects any request carrying an
  `Origin` header; `/ext` accepts only `chrome-extension://<32-char-id>`
  origins.
- The relay's companion extension needs the `debugger` permission and
  `<all_urls>` host access to drive the user's own tabs. Review the extension
  assets under `packages/browser/browser/src/assets/` before sideloading them.
- The stealth layer raises the cost of basic fingerprint checks; it does not
  guarantee bypassing bot protection or site terms. Use the browser only on
  sites you are authorized to access.
- `app.patch` uses the optional `patchright` peer at runtime. It is not
  vendored into this repository; install it explicitly when needed.
- Screenshots written by the tool go to the configured `screenshotDir` (by
  default `<cwd>/.dsh-browser`) and may contain sensitive page content.
- JavaScript evaluated through the `browser` tool runs with the page's
  privileges. Treat tool calls as trusted agent actions and scope profiles,
  sessions, and presets accordingly.
- Parsed ARIA snapshots and page titles are untrusted page content and are
  returned to the model as text; they are never executed by the service.
