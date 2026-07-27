#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

printf '\n=== cascade-staffing-site deploy ===\n\n'

printf '[1/2] Committing any changes...\n'
cd "$ROOT_DIR"
git add -A
if git diff --cached --quiet; then
  printf '  Nothing to commit.\n'
else
  git commit -m "deploy: update site"
  printf '  Committed.\n'
fi

printf '[2/2] Pushing to GitHub Pages...\n'
git push origin main
printf '  Pushed — site live in ~30 s.\n'

printf '\n  Site: https://cascadestaffinggroup.com\n'
printf '  Repo: https://github.com/bganguly/cascade-staffing-site\n'
printf '\n  To activate the contact form, seed credentials once:\n'
printf '  https://cascadestaffinggroup.com/?k=PUBLIC_KEY&s=SERVICE_ID&t=TEMPLATE_ID\n\n'
