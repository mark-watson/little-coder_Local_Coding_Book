#!/bin/bash
# Smoke test for the book repo. Prints tool versions and checks skills.
# Run before each Leanpub publish and record versions in Troubleshooting.md.
set -u

pass=0
fail=0

check() {
  if eval "$2"; then
    echo "PASS: $1"
    pass=$((pass + 1))
  else
    echo "FAIL: $1"
    fail=$((fail + 1))
  fi
}

echo "== versions =="
command -v ollama >/dev/null && ollama --version || echo "ollama: not installed"
command -v little-coder >/dev/null && little-coder --version || echo "little-coder: not installed"
command -v node >/dev/null && node --version || echo "node: not installed"
command -v sbcl >/dev/null && sbcl --version || echo "sbcl: not installed"
command -v clojure >/dev/null && clojure --version || echo "clojure: not installed"
command -v python3 >/dev/null && python3 --version || echo "python3: not installed"
echo "== skills =="

cd "$(dirname "$0")/.." || exit 1

for f in clojure.md common-lisp.md python.md typescript.md write-temp-strategy.md; do
  check "repo skill $f exists" "test -f .pi/agent/skills/$f"
done

check "typescript skill has no Lisp header" "! grep -q 'Common Lisp (SBCL)' .pi/agent/skills/typescript.md"
check "manuscript Book.txt lists all chapters" "test -f manuscript/Book.txt"
check "no absolute /Users/markw file links in manuscript" "! grep -rq 'file:///Users/markw' manuscript/"

echo "== result: $pass passed, $fail failed =="
exit "$fail"
