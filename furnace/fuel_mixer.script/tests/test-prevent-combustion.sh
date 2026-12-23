#!/usr/bin/env bash
set -eu

package_dir=$(cd -- "$(dirname -- "$0")/.." && pwd)
cli=${STATIONEERS_IC10_CLI:-ic10}
tmp=$(mktemp -d)
trap 'rm -f -- "$tmp/fuel_mixer.ic10" "$tmp/tests/simulation.icsim" "$tmp/tests/disabled.ictest"; rmdir -- "$tmp/tests" "$tmp"' EXIT

mkdir "$tmp/tests"
if [ "$(grep -c '^define PreventCombustion 1 ' "$package_dir/fuel_mixer.ic10")" -ne 1 ]; then
    echo "Expected exactly one default PreventCombustion definition" >&2
    exit 1
fi
sed 's/^define PreventCombustion 1 /define PreventCombustion 0 /' \
    "$package_dir/fuel_mixer.ic10" > "$tmp/fuel_mixer.ic10"
cp "$package_dir/tests/simulation.icsim" "$tmp/tests/simulation.icsim"
cat > "$tmp/tests/disabled.ictest" <<'EOF'
{
  "schemaVersion": 1,
  "scenario": "./simulation.icsim",
  "cases": [
    {
      "name": "bypasses hot predicted mixture and output temperatures",
      "focusProgram": "fuel-mixer",
      "maxTicks": 5,
      "initial": {
        "device(\"input-one\").RatioMethane": 1,
        "device(\"input-two\").RatioOxygen": 1,
        "device(\"input-one\").Temperature": 600,
        "device(\"input-two\").Temperature": 600,
        "device(\"output\").Temperature": 600
      },
      "expect": [
        { "expression": "device(\"mixer\").On", "expected": 1, "atTick": 2 },
        { "expression": "device(\"controller\").Setting", "expected": 0, "atTick": 2 }
      ]
    },
    {
      "name": "still blocks at the output pressure limit",
      "focusProgram": "fuel-mixer",
      "maxTicks": 5,
      "initial": {
        "device(\"input-one\").RatioMethane": 1,
        "device(\"input-two\").RatioOxygen": 1,
        "device(\"output\").Pressure": 8000,
        "device(\"output\").Temperature": 600
      },
      "expect": [
        { "expression": "device(\"mixer\").On", "expected": 0, "atTick": 2 },
        { "expression": "device(\"controller\").Setting", "expected": 5, "atTick": 2 }
      ]
    }
  ]
}
EOF
"$cli" test "$tmp/tests/disabled.ictest"
