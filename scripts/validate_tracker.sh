#!/usr/bin/env bash
set -u

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/.." && pwd)"
cd "$repo_root"

failures=()

pass() {
  echo "[PASS] $1"
}

fail() {
  echo "[FAIL] $1"
  failures+=("$1")
}

required_file() {
  local path="$1"
  if [[ -f "$path" ]]; then
    pass "Found $path"
  else
    fail "Missing $path"
  fi
}

yaml_with_python() {
  local python_bin=""
  if command -v python3 >/dev/null 2>&1; then
    python_bin="python3"
  elif command -v python >/dev/null 2>&1; then
    python_bin="python"
  else
    return 1
  fi

  "$python_bin" - "$@" >/dev/null 2>&1 <<'PY'
import sys
try:
    import yaml
except Exception:
    sys.exit(2)
for path in sys.argv[1:]:
    with open(path, "r", encoding="utf-8") as handle:
        yaml.safe_load(handle)
PY
}

yaml_with_node_module() {
  if ! command -v node >/dev/null 2>&1; then
    return 1
  fi

  node - "$@" >/dev/null 2>&1 <<'NODE'
const fs = require('fs');
const yaml = require('js-yaml');
for (const path of process.argv.slice(2)) {
  yaml.load(fs.readFileSync(path, 'utf8'));
}
NODE
}

yaml_with_npm() {
  if ! command -v npm >/dev/null 2>&1; then
    return 1
  fi

  local file
  for file in "$@"; do
    if ! npm exec --yes --package=js-yaml -- js-yaml "$file" >/dev/null 2>&1; then
      return 1
    fi
  done
}

issue_templates=(
  ".github/ISSUE_TEMPLATE/config.yml"
  ".github/ISSUE_TEMPLATE/gameplay_bug.yml"
  ".github/ISSUE_TEMPLATE/vendor_shop_issue.yml"
  ".github/ISSUE_TEMPLATE/missing_world_content.yml"
  ".github/ISSUE_TEMPLATE/client_launcher_problem.yml"
  ".github/ISSUE_TEMPLATE/preservation_research_finding.yml"
)

docs=(
  "docs/community_bug_reporting.md"
  "docs/maintainer_triage_guide.md"
  "docs/discord_github_link.md"
  "docs/github_project_setup.md"
  "docs/label_setup.md"
  "docs/first_time_admin_checklist.md"
  "docs/maintainer_quick_start.md"
  "docs/discord_test_message.md"
)

echo "AO Rebirth / Preservation tracker validation"
echo

for file in "${issue_templates[@]}"; do
  required_file "$file"
done

for file in "${docs[@]}"; do
  required_file "$file"
done

required_file ".gitignore"

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  pass "Git repository is initialized"
else
  fail "This folder is not a Git repository"
fi

if yaml_with_python "${issue_templates[@]}" || yaml_with_node_module "${issue_templates[@]}" || yaml_with_npm "${issue_templates[@]}"; then
  pass "YAML issue templates parse successfully"
else
  fail "YAML issue templates did not parse. Install Python with PyYAML or Node.js/npm, then run again."
fi

echo
if [[ "${#failures[@]}" -eq 0 ]]; then
  echo "Tracker validation passed."
  exit 0
fi

echo "Tracker validation failed with ${#failures[@]} problem(s):"
for failure in "${failures[@]}"; do
  echo "- $failure"
done
exit 1

