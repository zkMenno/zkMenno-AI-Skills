#!/bin/bash
# Proves a repo's Stop hook works: pass -> 0, deliberate failure -> 2 twice, gives up on try 3, local -> skip.
# Usage: bash test-hook.sh <repo-dir> <command that breaks the check> <command that restores it>
# Example: bash test-hook.sh . 'echo "throw 1" > tests/zz.test.js' 'rm tests/zz.test.js'
set -u
cd "$1" || exit 1
H=.claude/hooks/on-stop.sh
export CLAUDE_PROJECT_DIR="$PWD"
r(){ CLAUDE_CODE_REMOTE="$1" bash "$H" 2>/dev/null; echo $?; }
ok=1
[ "$(r true)" = 0 ] || { echo "FAIL: clean tree should pass"; ok=0; }
eval "$2"
a=$(r true); b=$(r true); c=$(r true)
[ "$a$b$c" = "220" ] || { echo "FAIL: expected 2,2,0 on a broken check, got $a,$b,$c"; ok=0; }
[ "$(r false)" = 0 ] || { echo "FAIL: local sessions should skip"; ok=0; }
eval "$3"
[ "$(r true)" = 0 ] || { echo "FAIL: restored tree should pass"; ok=0; }
[ $ok = 1 ] && echo "PASS: hook passes, blocks twice, gives up on try 3, skips local sessions"
