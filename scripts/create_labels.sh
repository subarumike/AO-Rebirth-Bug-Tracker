#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/.." && pwd)"
cd "$repo_root"

labels=(
  "area:gameplay|Gameplay behavior, combat, quests, items, NPC behavior, skills, or player actions.|1D76DB"
  "area:vendor|Shops, sellers, shop inventory, prices, buying, or selling.|5319E7"
  "area:world|Missing or misplaced NPCs, objects, doors, spawns, signs, mission markers, or world content.|0E8A16"
  "area:client|Game client crashes, display issues, UI issues, performance, or game window problems.|FBCA04"
  "area:launcher|Launcher, patching, updating, login handoff, or starting the game.|D93F0B"
  "area:database|Maintainer data issue, missing records, mismatched content, or stored content problem.|006B75"
  "area:research|Preservation notes, archive links, old screenshots, videos, memories, or source comparison work.|BFDADC"

  "status:new|Newly submitted report that has not been triaged yet.|C2E0C6"
  "status:needs-info|More details are needed from the reporter or another tester.|FBCA04"
  "status:confirmed|The issue has been reproduced, verified, or accepted as a real finding.|0E8A16"
  "status:investigating|A maintainer is actively checking the cause.|1D76DB"
  "status:ready-for-fix|The issue is understood well enough for fix work to begin.|0052CC"
  "status:fixed|A fix or correction has been made and is ready for closure after any needed checks.|5319E7"

  "severity:blocker|Prevents login, launch, character access, or broad playtesting.|B60205"
  "severity:major|Blocks important gameplay, progression, testing, or a common action.|D93F0B"
  "severity:minor|Small issue, visual problem, typo, rare edge case, or issue with a workaround.|FBCA04"

  "evidence:screenshot|Report includes or needs screenshot evidence.|C5DEF5"
  "evidence:video|Report includes or needs video evidence.|D4C5F9"
  "evidence:log|Report includes or needs a log file or copied log text.|FEF2C0"
  "evidence:live-client|Finding was checked directly in the running client.|BFD4F2"
  "evidence:database|Finding was checked against maintainer-side database content.|C2E0C6"
  "evidence:packet-capture|Finding includes or needs maintainer-side packet capture evidence.|E99695"

  "good-first-report|Clear, well-scoped report that is useful for a new tester or maintainer to verify.|7057FF"
  "duplicate|Same problem is already tracked in another issue.|CCCCCC"
  "invalid|Report cannot be acted on, is outside project scope, or does not describe a real tracker item.|E4E669"
)

if ! command -v gh >/dev/null 2>&1; then
  echo "GitHub CLI (gh) was not found."
  echo "Install it from https://cli.github.com/, then run this script again."
  exit 1
fi

for label in "${labels[@]}"; do
  IFS='|' read -r name description color <<< "$label"
  if (( ${#description} > 100 )); then
    echo "Label description is longer than GitHub's 100 character limit:"
    echo "- $name: ${#description} characters"
    echo "Shorten this description before running label setup."
    exit 1
  fi
done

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

existing_labels="$(gh label list --limit 200 --json name --jq '.[].name')"

for label in "${labels[@]}"; do
  IFS='|' read -r name description color <<< "$label"

  if printf '%s\n' "$existing_labels" | grep -Fxq "$name"; then
    echo "Updating label: $name"
    gh label edit "$name" --description "$description" --color "$color"
  else
    echo "Creating label: $name"
    gh label create "$name" --description "$description" --color "$color"
  fi
done

echo
echo "Label setup complete."
