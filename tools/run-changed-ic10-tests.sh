#!/usr/bin/env bash
set -euo pipefail

if ! repo_root="$(git rev-parse --show-toplevel 2>/dev/null)"; then
  printf 'error: this hook must run inside a Git repository\n' >&2
  exit 1
fi

cd "$repo_root"

failed=0
script_dirs=()

report_error() {
  printf 'error: %s\n' "$1" >&2
  failed=1
}

script_dir_for_path() {
  local path="$1"
  local part
  local prefix=""
  local -a parts

  IFS='/' read -r -a parts <<< "$path"
  for part in "${parts[@]}"; do
    prefix="${prefix:+$prefix/}$part"
    if [[ "$part" == *.script ]]; then
      printf '%s\n' "$prefix"
      return 0
    fi
  done
  return 1
}

add_script_dir() {
  local candidate="$1"
  local existing

  for existing in "${script_dirs[@]}"; do
    if [[ "$existing" == "$candidate" ]]; then
      return
    fi
  done
  script_dirs+=("$candidate")
}

consider_changed_path() {
  local path="$1"
  local script_dir=""

  if script_dir="$(script_dir_for_path "$path")" && [[ -d "$script_dir" ]]; then
    add_script_dir "$script_dir"

    [[ -e "$path" ]] || return 0
    case "$path" in
      *.ic10)
        if [[ "${path%/*}" != "$script_dir" ]]; then
          report_error "$path must be directly inside $script_dir"
        fi
        ;;
      *.icsim|*.ictest)
        if [[ "${path%/*}" != "$script_dir/tests" ]]; then
          report_error "$path must be directly inside $script_dir/tests"
        fi
        ;;
    esac
  elif [[ -e "$path" ]]; then
    case "$path" in
      *.ic10|*.icsim|*.ictest)
        report_error "$path is outside a .script package; move it into a complete .script directory"
        ;;
    esac
  fi
}

changed_paths="$(mktemp)"
trap 'rm -f "$changed_paths"' EXIT

if [[ -n "${STATIONEERS_IC10_BASE_REF:-}" ]]; then
  git diff --no-renames --name-only -z "$STATIONEERS_IC10_BASE_REF" HEAD -- > "$changed_paths"
else
  git diff --no-renames --name-only -z HEAD -- > "$changed_paths"
  git ls-files --others --exclude-standard -z >> "$changed_paths"
fi

while IFS= read -r -d '' path; do
  consider_changed_path "$path"
done < "$changed_paths"

if [[ ${#script_dirs[@]} -eq 0 ]]; then
  if [[ "$failed" -ne 0 ]]; then
    exit 1
  fi
  printf 'No changed .script packages; skipping Stationeers Toolkit checks.\n'
  exit 0
fi

validate_script_dir() {
  local script_dir="$1"
  local file
  local source_count=0
  local simulation_count=0
  local test_count=0
  local package_failed=0

  if [[ ! -f "$script_dir/README.md" ]]; then
    report_error "$script_dir/README.md is required"
    package_failed=1
  fi
  if [[ ! -d "$script_dir/tests" ]]; then
    report_error "$script_dir/tests/ is required"
    package_failed=1
  fi

  for file in "$script_dir"/*.ic10; do
    if [[ -f "$file" ]]; then
      source_count=$((source_count + 1))
    fi
  done
  for file in "$script_dir"/tests/*.icsim; do
    if [[ -f "$file" ]]; then
      simulation_count=$((simulation_count + 1))
    fi
  done
  for file in "$script_dir"/tests/*.ictest; do
    if [[ -f "$file" ]]; then
      test_count=$((test_count + 1))
    fi
  done

  if [[ "$source_count" -eq 0 ]]; then
    report_error "$script_dir must contain at least one top-level .ic10 program"
    package_failed=1
  fi
  if [[ "$simulation_count" -eq 0 ]]; then
    report_error "$script_dir/tests/ must contain at least one .icsim fixture"
    package_failed=1
  fi
  if [[ "$test_count" -eq 0 ]]; then
    report_error "$script_dir/tests/ must contain at least one .ictest suite"
    package_failed=1
  fi

  while IFS= read -r -d '' file; do
    case "$file" in
      *.ic10)
        if [[ "${file%/*}" != "$script_dir" ]]; then
          report_error "$file must be directly inside $script_dir"
          package_failed=1
        fi
        ;;
      *.icsim|*.ictest)
        if [[ "${file%/*}" != "$script_dir/tests" ]]; then
          report_error "$file must be directly inside $script_dir/tests"
          package_failed=1
        fi
        ;;
    esac
  done < <(find "$script_dir" -type f -print0)

  return "$package_failed"
}

for script_dir in "${script_dirs[@]}"; do
  if ! validate_script_dir "$script_dir"; then
    failed=1
  fi
done

if [[ "$failed" -ne 0 ]]; then
  exit 1
fi

resolve_toolkit_cli() {
  local candidate
  local -a candidates=()

  if [[ -n "${STATIONEERS_IC10_CLI:-}" ]]; then
    if [[ -x "$STATIONEERS_IC10_CLI" ]]; then
      printf '%s\n' "$STATIONEERS_IC10_CLI"
      return 0
    fi
    if command -v "$STATIONEERS_IC10_CLI" >/dev/null 2>&1; then
      command -v "$STATIONEERS_IC10_CLI"
      return 0
    fi
    printf 'error: STATIONEERS_IC10_CLI is not executable or on PATH: %s\n' \
      "$STATIONEERS_IC10_CLI" >&2
    return 1
  fi

  if command -v ic10 >/dev/null 2>&1; then
    command -v ic10
    return 0
  fi

  for candidate in \
    "$HOME"/.vscode/extensions/shaneyu.stationeers-*/server/*/ic10 \
    "$HOME"/.vscode/extensions/shaneyu.stationeers-*/server/*/ic10.exe \
    "$HOME"/.vscode-insiders/extensions/shaneyu.stationeers-*/server/*/ic10 \
    "$HOME"/.vscode-insiders/extensions/shaneyu.stationeers-*/server/*/ic10.exe \
    "$HOME"/.vscode-server/extensions/shaneyu.stationeers-*/server/*/ic10 \
    "$HOME"/.vscode-server/extensions/shaneyu.stationeers-*/server/*/ic10.exe; do
    if [[ -x "$candidate" ]]; then
      candidates+=("$candidate")
    fi
  done

  if [[ ${#candidates[@]} -eq 1 ]]; then
    printf '%s\n' "${candidates[0]}"
    return 0
  fi
  if [[ ${#candidates[@]} -gt 1 ]]; then
    printf 'error: multiple Stationeers Toolkit CLIs found; set STATIONEERS_IC10_CLI to choose one:\n' >&2
    printf '  %s\n' "${candidates[@]}" >&2
    return 1
  fi

  printf 'error: Stationeers Toolkit CLI not found; add ic10 to PATH or set STATIONEERS_IC10_CLI\n' >&2
  return 1
}

if ! toolkit_cli="$(resolve_toolkit_cli)"; then
  exit 1
fi

for script_dir in "${script_dirs[@]}"; do
  package_path="$repo_root/$script_dir"
  printf 'Checking %s\n' "$script_dir"
  "$toolkit_cli" check "$package_path"
  "$toolkit_cli" test "$package_path/tests"
done
