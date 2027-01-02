#!/usr/bin/env bash
# Tests for the scanner, the commit-msg hook, git-coflag and the PR script.
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
scan="$root/scripts/coflag-scan.sh"
pass=0; fail=0
ok(){ pass=$((pass+1)); }
bad(){ fail=$((fail+1)); echo "FAIL: $*"; }
expect(){ # expect "input" "level-or-empty"
  got=$(printf '%b\n' "$1" | sh "$scan" || true)
  [ "$got" = "$2" ] && ok || bad "scan '$1' -> '$got', wanted '$2'"
}
expect 'Fix bug\n\nCoflag: draft; model=model-name 2.1' draft
expect 'coflag: EDIT' edit
expect '⚑ AI:gen (model-name)' gen
expect '⚑AI:idea' idea
expect '[AI:none]' none
expect '[AI:draft model=x] and Coflag: idea' draft
expect 'Coflag: drafty' ''
expect 'no mark here, just AI:gen in prose' ''
expect 'not a trailer: see Coflag: gen' ''
expect '' ''

tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cd "$tmp" && git init -q repo && cd repo
git config user.email t@example.com; git config user.name Test
git config commit.gpgsign false
PATH="$root/bin:$PATH" git coflag install >/dev/null || bad "install"
echo a > a; git add a
git commit -qm "first" && ok || bad "plain commit without coflag should pass"
git log -1 --format=%B | grep -q '^Coflag:' && bad "no trailer expected" || ok
PATH="$root/bin:$PATH" git coflag set edit "model-name 2.1" >/dev/null
echo b >> a; git commit -qam "second"
[ "$(git log -1 --format=%B | grep '^Coflag:')" = "Coflag: edit; model=model-name 2.1" ] && ok || bad "trailer from config: $(git log -1 --format=%B)"
echo c >> a; COFLAG=gen COFLAG_MODEL= git -c coflag.model= commit -qam "third"
git log -1 --format=%B | grep -qx 'Coflag: gen' && ok || bad "env override: $(git log -1 --format=%B)"
echo d >> a; git commit -qam "fourth" -m "Coflag: idea"
[ "$(git log -1 --format=%B | grep -c '^Coflag:')" = 1 ] && git log -1 --format=%B | grep -qx 'Coflag: idea' && ok || bad "existing trailer kept"
echo e >> a; git commit -qam "fifth" -m "Coflag: lots" 2>/dev/null && bad "bad level should fail" || ok
PATH="$root/bin:$PATH" git coflag clear >/dev/null
git config coflag.require true
echo f >> a; git commit -qam "sixth" 2>/dev/null && bad "require should fail" || ok
git commit -qam "sixth" -m "Coflag: none" && ok || bad "require with trailer"
PATH="$root/bin:$PATH" git coflag amend draft "model-name" >/dev/null
[ "$(git log -1 --format=%B | grep '^Coflag:')" = "Coflag: draft; model=model-name" ] && ok || bad "amend: $(git log -1 --format=%B)"
[ "$(PATH="$root/bin:$PATH" git coflag show)" = draft ] && ok || bad "show"

# PR script with a fake gh
mkdir -p "$tmp/fake"; log="$tmp/gh.log"
cat > "$tmp/fake/gh" <<'GH'
#!/usr/bin/env bash
echo "$*" >> "$GH_LOG"
if [ "$1 $2" = "pr view" ]; then cat "$GH_FIXTURE"; fi
GH
chmod +x "$tmp/fake/gh"
cat > "$tmp/pr.json" <<'J'
{"body":"Adds caching.\n\n⚑ AI:edit (model-name)","labels":[{"name":"coflag:idea"},{"name":"bug"}],
 "commits":[{"messageHeadline":"Add cache","messageBody":"Coflag: draft; model=model-name"},{"messageHeadline":"Fix typo","messageBody":""}]}
J
out=$(PATH="$tmp/fake:$PATH" GH_LOG="$log" GH_FIXTURE="$tmp/pr.json" PR_NUMBER=7 REPO=o/r GITHUB_OUTPUT="$tmp/o" GITHUB_STEP_SUMMARY="$tmp/s" COFLAG_HOME="$root" bash "$root/scripts/coflag-pr.sh")
grep -qx 'level=draft' "$tmp/o" && ok || bad "pr level: $(cat "$tmp/o")"
grep -q -- '--remove-label coflag:idea' "$log" && ok || bad "old label removed"
grep -q -- '--add-label coflag:draft' "$log" && ok || bad "new label added"
grep -q '1 of 2 commits' "$tmp/s" && ok || bad "summary: $(cat "$tmp/s")"
printf '%s' '{"body":"","labels":[],"commits":[{"messageHeadline":"x","messageBody":""}]}' > "$tmp/pr2.json"
PATH="$tmp/fake:$PATH" GH_LOG="$log" GH_FIXTURE="$tmp/pr2.json" PR_NUMBER=8 REPO=o/r COFLAG_REQUIRE=true COFLAG_HOME="$root" bash "$root/scripts/coflag-pr.sh" >/dev/null 2>&1 && bad "require should fail PR" || ok

# labelling fails (read-only token on a fork PR): warn, don't fail
cat > "$tmp/fake/gh" <<'GH'
#!/usr/bin/env bash
echo "$*" >> "$GH_LOG"
if [ "$1 $2" = "pr view" ]; then cat "$GH_FIXTURE"; exit 0; fi
exit 1
GH
out=$(PATH="$tmp/fake:$PATH" GH_LOG="$log" GH_FIXTURE="$tmp/pr.json" PR_NUMBER=9 REPO=o/r COFLAG_HOME="$root" bash "$root/scripts/coflag-pr.sh" 2>&1) && ok || bad "label failure should not fail the run"
grep -q '::warning::' <<<"$out" && ok || bad "label failure should warn: $out"

echo "$pass passed, $fail failed"; [ "$fail" = 0 ]
