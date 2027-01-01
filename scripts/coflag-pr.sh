#!/usr/bin/env bash
# Used by action.yml. Reads the PR description and commit messages through the
# GitHub API (no checkout, so it is safe under pull_request_target), finds the
# highest Coflag level, labels the PR and writes a short summary.
set -euo pipefail
: "${PR_NUMBER:?not a pull request event}" "${REPO:?}"
home="${COFLAG_HOME:-$(cd "$(dirname "$0")/.." && pwd)}"
scan="$home/scripts/coflag-scan.sh"
levels="none idea edit draft gen"

data=$(gh pr view "$PR_NUMBER" --repo "$REPO" --json body,commits,labels)
body=$(jq -r '.body // ""' <<<"$data")
ncommits=$(jq '.commits | length' <<<"$data")
marked=0
while IFS= read -r -d '' msg; do
  if printf '%s\n' "$msg" | sh "$scan" >/dev/null; then marked=$((marked+1)); fi
done < <(jq -j '.commits[] | (.messageHeadline + "\n\n" + (.messageBody // "")) + "\u0000"' <<<"$data")

all=$( { printf '%s\n' "$body"; jq -r '.commits[] | .messageHeadline, (.messageBody // "")' <<<"$data"; } )
level=$(printf '%s\n' "$all" | sh "$scan" || true)
echo "level=$level" >> "${GITHUB_OUTPUT:-/dev/null}"

{
  echo "### Coflag"
  if [ -n "$level" ]; then
    echo "Highest level in this PR: **AI:$level**. $marked of $ncommits commits carry a Coflag mark."
  else
    echo "No Coflag mark found in the description or the $ncommits commits."
    echo "Add \`Coflag: edit\` to a commit message, or \`⚑ AI:edit\` to the PR description. Use \`none\` if no AI was used."
  fi
} >> "${GITHUB_STEP_SUMMARY:-/dev/null}"

if [ "${COFLAG_LABEL:-true}" = "true" ]; then
  current=$(jq -r '.labels[].name' <<<"$data" | grep -E '^coflag:' || true)
  want=${level:+coflag:$level}
  for l in $current; do
    [ "$l" = "$want" ] || gh pr edit "$PR_NUMBER" --repo "$REPO" --remove-label "$l" >/dev/null
  done
  if [ -n "$want" ] && ! grep -qx "$want" <<<"$current"; then
    gh label create "$want" --repo "$REPO" --color 0B6E66 \
      --description "Coflag: how much AI helped ($level)" --force >/dev/null
    gh pr edit "$PR_NUMBER" --repo "$REPO" --add-label "$want" >/dev/null
  fi
fi

if [ -z "$level" ] && [ "${COFLAG_REQUIRE:-false}" = "true" ]; then
  echo "::error::No Coflag mark found. Add 'Coflag: LEVEL' to a commit or '⚑ AI:LEVEL' to the PR description (LEVEL: $levels)."
  exit 1
fi
echo "Coflag level: ${level:-none found}"
