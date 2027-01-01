#!/bin/sh
# coflag-scan: read text on stdin, print the highest Coflag level found
# (none < idea < edit < draft < gen), or nothing if there is no Coflag mark.
# Recognises:  "Coflag: draft; model=..."  trailer lines
#              "⚑ AI:draft" / "⚑AI:draft" and "[AI:draft ...]" text tags
# Exit 0 if a level was found, 1 if not.
export LC_ALL=C
found=$(grep -oiE '(^[[:space:]]*coflag:[[:space:]]*(none|idea|edit|draft|gen)([^a-z]|$))|(('"$(printf '\342\232\221')"')[[:space:]]?ai:(none|idea|edit|draft|gen)([^a-z]|$))|(\[ai:(none|idea|edit|draft|gen)([^a-z]|$))' \
  | grep -oiE '(none|idea|edit|draft|gen)([^a-z]|$)' | grep -oiE '^(none|idea|edit|draft|gen)' | tr 'A-Z' 'a-z')
[ -z "$found" ] && exit 1
best=""; rank=-1
for l in $found; do
  case $l in none) r=0;; idea) r=1;; edit) r=2;; draft) r=3;; gen) r=4;; *) continue;; esac
  if [ "$r" -gt "$rank" ]; then rank=$r; best=$l; fi
done
printf '%s\n' "$best"
