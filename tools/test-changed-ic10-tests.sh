#!/usr/bin/env bash
set -euo pipefail

repo_root="$(git rev-parse --show-toplevel)"
test_dir="$(mktemp -d)"
trap 'rm -rf "$test_dir"' EXIT

git init -q "$test_dir/repo"
cd "$test_dir/repo"
git config user.name "Hook test"
git config user.email "hook-test@example.invalid"
printf 'legacy\n' > legacy.ic10
git add legacy.ic10
git commit -qm baseline
base="$(git rev-parse HEAD)"

mkdir -p 'example package.script/tests'
touch 'example package.script/README.md' 'example package.script/main.ic10' \
  'example package.script/tests/simulation.icsim' 'example package.script/tests/test.ictest'
git add 'example package.script'
git commit -qm package

cat > "$test_dir/ic10" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$TOOLKIT_LOG"
EOF
chmod +x "$test_dir/ic10"
export STATIONEERS_IC10_CLI="$test_dir/ic10"
export TOOLKIT_LOG="$test_dir/toolkit.log"
unset STATIONEERS_IC10_BASE_REF

bash "$repo_root/tools/run-changed-ic10-tests.sh"
if [[ -e "$TOOLKIT_LOG" ]]; then
  echo 'error: clean working tree unexpectedly ran Toolkit' >&2
  exit 1
fi

STATIONEERS_IC10_BASE_REF="$base" bash "$repo_root/tools/run-changed-ic10-tests.sh"
printf 'check %s\n' "$test_dir/repo/example package.script" > "$test_dir/expected"
printf 'test %s\n' "$test_dir/repo/example package.script/tests" >> "$test_dir/expected"
diff -u "$test_dir/expected" "$TOOLKIT_LOG"

printf 'untracked\n' > untracked.ic10
STATIONEERS_IC10_BASE_REF="$base" bash "$repo_root/tools/run-changed-ic10-tests.sh"
if bash "$repo_root/tools/run-changed-ic10-tests.sh" 2>/dev/null; then
  echo 'error: local untracked legacy script unexpectedly succeeded' >&2
  exit 1
fi
rm untracked.ic10

if STATIONEERS_IC10_BASE_REF=invalid-ref bash "$repo_root/tools/run-changed-ic10-tests.sh" 2>/dev/null; then
  echo 'error: invalid base ref unexpectedly succeeded' >&2
  exit 1
fi

rm "$TOOLKIT_LOG"
printf 'changed\n' > 'example package.script/README.md'
bash "$repo_root/tools/run-changed-ic10-tests.sh"
diff -u "$test_dir/expected" "$TOOLKIT_LOG"

git add 'example package.script/README.md'
git commit -qm 'change package'
package_commit="$(git rev-parse HEAD)"
printf 'changed\n' > legacy.ic10
git add legacy.ic10
git commit -qm 'change legacy script'
if STATIONEERS_IC10_BASE_REF="$package_commit" bash "$repo_root/tools/run-changed-ic10-tests.sh" 2>/dev/null; then
  echo 'error: committed legacy script change unexpectedly succeeded' >&2
  exit 1
fi
git rm -q legacy.ic10
git commit -qm 'delete legacy script'
STATIONEERS_IC10_BASE_REF="$package_commit" bash "$repo_root/tools/run-changed-ic10-tests.sh"

printf 'Change detection tests passed.\n'
