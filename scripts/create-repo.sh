#!/usr/bin/env bash
# Run once in WSL with an authenticated GitHub CLI.
set -euo pipefail
cd "$(dirname "$0")/.."
repo=ymygogogo/kueue-labs
case ${1:-} in --private|--public) ;; *) echo "Usage: bash scripts/create-repo.sh --private|--public"; exit 2;; esac
login=$(gh api user --jq .login)
[[ $login == ymygogogo ]] || { echo "Expected ymygogogo, got $login"; exit 1; }
if gh repo view "$repo" >/dev/null 2>&1; then echo "Repository already exists: $repo"; exit 1; fi
if [[ -e .git ]] && [[ -n $(ls -A .git) ]]; then echo "Existing Git metadata. Stopping without changes."; exit 1; fi
git init -b main
git add -- README.md AGENTS.md Makefile .gitignore .github/workflows/labs.yaml scripts/*.sh tests/*.sh templates/*.sh templates/*.md templates/version resources/*.yaml lessons/*/course.json lessons/*/[0-9]*.sh
git diff --cached --check
git -c user.name="$login" -c user.email="$login@users.noreply.github.com" commit -m 'Add bilingual Kueue labs 01–05 and Killercoda build workflow'
gh repo create "$repo" "$1" --description 'Bilingual Kubernetes Kueue hands-on labs for Killercoda' --source=. --remote=origin --push
test "$(gh api "repos/$repo/commits/main" --jq .sha)" = "$(git rev-parse HEAD)"
gh repo view "$repo" --json url,visibility
