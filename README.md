# ProofForge outside security check

[![Marketplace](https://img.shields.io/badge/GitHub%20Marketplace-ProofForge%20outside%20check-2ea44f?logo=github)](https://github.com/marketplace/actions/proofforge-outside-security-check)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)

**Scan your live app the way a stranger would, on every deploy. Fail the build on a bad grade.**

Vibe-coded and AI-built apps ship fast. This action checks what actually went live: exposed files, secret-shaped strings in shipped code, open endpoints and missing security headers. It is read-only and it never signs in. Built on [ProofForge](https://proofforge.live).

## 30-second setup

Add one step. No account and no API key for the free scan.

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

Only scan an app you own or have explicit permission to test. `owner-confirmed: true` is required.

## What you get

- A letter grade (A to F) and score in the job summary and as step outputs.
- A failed build when the grade is at or below your threshold, or on any critical finding.
- A private report link, masked in logs, with the first fix free.

## Inputs

| Input | Required | Default | Meaning |
| --- | --- | --- | --- |
| `url` | yes | | Public https URL you own |
| `owner-confirmed` | yes | | Must be `true` |
| `fail-on-grade` | no | empty | Fail on this grade or worse (A to F) |
| `fail-on-critical` | no | `true` | Fail on any critical finding |

## Outputs

`grade`, `score`, `report-url` (a private link: treat it as a secret).

## Use the grade in a later step

```yaml
      - id: scan
        uses: proofforge-live/scan-action@v1
        with:
          url: https://your-app.example
          owner-confirmed: true
      - run: echo "Outside grade is ${{ steps.scan.outputs.grade }}"
```

## What it does not do

It is a passive public-surface check. It is not a penetration test or a code audit, and it cannot see your database policies or whether one user can read another user's data. For that, run the free [two-account test](https://proofforge.live/two-account-test).

## Pricing

The scan and the first fix are free. All fixes and builder prompts unlock for $9 one-time: https://proofforge.live/pricing

Uses the public ProofForge API: https://proofforge.live/docs/api

## More

- Free checklist: https://github.com/proofforge-live/ai-built-app-security-checklist
- MCP server, so your AI agent can check before it deploys: https://proofforge.live/mcp-server
- ProofForgeBot limits: https://proofforge.live/bot

License: MIT
