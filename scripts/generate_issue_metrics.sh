#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/.." && pwd)"
cd "$repo_root"

output_path="reports/issue_metrics.md"
issue_limit="${ISSUE_METRICS_LIMIT:-1000}"

if ! command -v gh >/dev/null 2>&1; then
  echo "GitHub CLI (gh) was not found."
  echo "Install it from https://cli.github.com/, then run this script again."
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "GitHub CLI is installed, but you are not logged in."
  echo "Run: gh auth login"
  echo "Then run this script again."
  exit 1
fi

if ! gh repo view >/dev/null 2>&1; then
  echo "GitHub CLI could not find a GitHub repository for this folder."
  echo "Push this folder to GitHub and make sure the origin remote is set, then run this script again."
  exit 1
fi

mkdir -p "$(dirname "$output_path")"

open_count="$(gh issue list --state open --limit "$issue_limit" --json number --jq 'length')"
closed_count="$(gh issue list --state closed --limit "$issue_limit" --json number --jq 'length')"
total_count=$((open_count + closed_count))
generated_at="$(date -u '+%Y-%m-%d %H:%M UTC')"

write_count_section() {
  local title="$1"
  local jq_filter="$2"
  local rows

  {
    echo "## $title"
    echo
    echo "| Name | Count |"
    echo "| --- | ---: |"
  } >> "$output_path"

  rows="$(gh issue list --state all --limit "$issue_limit" --json labels --jq "$jq_filter")"
  if [[ -n "$rows" ]]; then
    printf '%s\n' "$rows" >> "$output_path"
  else
    echo "| _None found._ | 0 |" >> "$output_path"
  fi

  echo >> "$output_path"
}

write_issue_section() {
  local title="$1"
  local state="$2"
  local jq_filter="$3"
  local date_heading="$4"
  local rows

  {
    echo "## $title"
    echo
    echo "| Issue | Title | $date_heading |"
    echo "| --- | --- | --- |"
  } >> "$output_path"

  rows="$(gh issue list --state "$state" --limit "$issue_limit" --json number,title,createdAt,closedAt,url --jq "$jq_filter")"
  if [[ -n "$rows" ]]; then
    printf '%s\n' "$rows" >> "$output_path"
  else
    echo "| _None found._ |  |  |" >> "$output_path"
  fi

  echo >> "$output_path"
}

cat > "$output_path" <<EOF
# Issue Metrics

Generated: $generated_at

Issue limit: $issue_limit most recent issues returned by GitHub CLI.

## Summary

| Metric | Count |
| --- | ---: |
| Open issues | $open_count |
| Closed issues | $closed_count |
| Total issues scanned | $total_count |

EOF

write_count_section "Issues by Label" '[.[].labels[].name] | group_by(.) | map({name: .[0], count: length}) | sort_by(.name) | .[] | "| `" + (.name | gsub("\\|"; "\\|")) + "` | " + (.count | tostring) + " |"'
write_count_section "Issues by Area" '[.[].labels[].name | select(startswith("area:"))] | group_by(.) | map({name: .[0], count: length}) | sort_by(.name) | .[] | "| `" + (.name | gsub("\\|"; "\\|")) + "` | " + (.count | tostring) + " |"'
write_count_section "Issues by Severity" '[.[].labels[].name | select(startswith("severity:"))] | group_by(.) | map({name: .[0], count: length}) | sort_by(.name) | .[] | "| `" + (.name | gsub("\\|"; "\\|")) + "` | " + (.count | tostring) + " |"'
write_issue_section "Oldest Open Issues" "open" 'sort_by(.createdAt)[:10][] | "| [#\(.number)](\(.url)) | " + (.title | gsub("\\|"; "\\|")) + " | " + (.createdAt[0:10]) + " |"' "Created"
write_issue_section "Recently Closed Issues" "closed" 'sort_by(.closedAt) | reverse | .[:10][] | "| [#\(.number)](\(.url)) | " + (.title | gsub("\\|"; "\\|")) + " | " + (.closedAt[0:10]) + " |"' "Closed"

echo "Issue metrics written to $output_path"

