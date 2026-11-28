#!/usr/bin/env bash
set -euo pipefail
API="${PF_API:-https://proofforge.live}"
if [ "${PF_OWNER:-}" != "true" ]; then
  echo "::error::Set owner-confirmed: true to confirm you own this URL or have permission to test it."
  exit 1
fi
body=$(jq -n --arg u "$PF_URL" '{url:$u, owner_confirmed:true}')
resp=$(curl -sS -X POST "$API/api/v1/scan" -H 'content-type: application/json' -d "$body")
id=$(echo "$resp" | jq -r '.scan_id // empty')
if [ -z "$id" ]; then
  echo "::error::ProofForge did not accept the scan: $(echo "$resp" | jq -r '.error // .message // "unknown error"')"
  exit 1
fi
echo "::add-mask::$id"
result=""
for i in $(seq 1 30); do
  result=$(curl -sS "$API/api/v1/scan/$id" -H "Authorization: Bearer $id")
  status=$(echo "$result" | jq -r '.status // empty')
  [ "$status" = "done" ] && break
  [ "$status" = "error" ] && { echo "::error::Scan failed."; exit 1; }
  sleep 5
done
[ "$(echo "$result" | jq -r '.status // empty')" = "done" ] || { echo "::error::Scan did not finish in time."; exit 1; }
grade=$(echo "$result" | jq -r '.grade')
score=$(echo "$result" | jq -r '.score')
report=$(echo "$result" | jq -r '.report_url // empty')
crit=$(echo "$result" | jq -r '.counts.critical // 0')
[ -n "$report" ] && echo "::add-mask::$report"
{
  echo "grade=$grade"; echo "score=$score"; echo "report_url=$report"
} >> "${GITHUB_OUTPUT:-/dev/stdout}"
{
  echo "### ProofForge outside check"
  echo ""
  echo "Grade **$grade**, score $score. Counts: $(echo "$result" | jq -c '.counts')"
  echo ""
  echo "This is a passive, read-only check of the public surface. It never signs in, so it is not a full audit. Open the private report link from the action output to see the first fix free."
} >> "${GITHUB_STEP_SUMMARY:-/dev/null}"
echo "ProofForge grade: $grade (score $score)"
rank() { case "$1" in A) echo 1;; B) echo 2;; C) echo 3;; D) echo 4;; F) echo 5;; *) echo 0;; esac; }
if [ -n "${PF_FAIL_GRADE:-}" ] && [ "$(rank "$grade")" -ge "$(rank "$PF_FAIL_GRADE")" ]; then
  echo "::error::Grade $grade is $PF_FAIL_GRADE or worse."; exit 1
fi
if [ "${PF_FAIL_CRIT:-true}" = "true" ] && [ "$crit" -gt 0 ]; then
  echo "::error::$crit critical finding(s) reported."; exit 1
fi
