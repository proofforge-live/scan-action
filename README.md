# ProofForge outside security check (GitHub Action)

Run a free, read-only outside security scan of your deployed app in CI, with [ProofForge](https://proofforge.live). It checks what a stranger can see on your live site: exposed files, secret-shaped strings in shipped code, open endpoints and missing security headers. It never signs in.

Only scan an app you own or have explicit permission to test. You must set `owner-confirmed: true`.

## Use it

```yaml
name: outside-check
on:
  deployment_status:
  workflow_dispatch:
jobs:
  proofforge:
    runs-on: ubuntu-latest
    steps:
      - uses: proofforge-live/scan-action@v1
        with:
          url: https://your-app.example
          owner-confirmed: true
          fail-on-grade: D
          fail-on-critical: true
```

## Inputs

| Input | Required | Default | Meaning |
| --- | --- | --- | --- |
| `url` | yes | | Public https URL you own |
| `owner-confirmed` | yes | | Must be `true` |
| `fail-on-grade` | no | empty | Fail on this grade or worse (A to F) |
| `fail-on-critical` | no | `true` | Fail on any critical finding |

## Outputs

`grade`, `score`, `report-url` (a private link, so it is masked in logs).

## What it does not do

It is a passive public-surface check. It is not a penetration test or code audit, and it cannot see your policies or whether one user can read another user's data. For that, use the free [two-account test](https://proofforge.live/two-account-test).

Uses the public ProofForge API: https://proofforge.live/docs/api. The first fix is free; all fixes and builder prompts unlock for $9 one-time: https://proofforge.live/pricing

## Also

- Free checklist: https://github.com/proofforge-live/ai-built-app-security-checklist
- MCP server for AI agents: https://proofforge.live/mcp-server

License: MIT
