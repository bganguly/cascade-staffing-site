#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CREDS_FILE="$ROOT_DIR/.emailjs-creds"
HTML_FILE="$ROOT_DIR/index.html"

printf '\n=== cascade-staffing-site deploy ===\n\n'

_prompt_creds() {
  printf 'EmailJS Public Key   (Account → General): '
  read -r EMAILJS_PUBLIC_KEY
  printf 'EmailJS Service ID   (Email Services):    '
  read -r EMAILJS_SERVICE_ID
  printf 'EmailJS Template ID  (Email Templates):   '
  read -r EMAILJS_TEMPLATE_ID

  printf 'Save credentials? [Y/n]: '
  read -r _SAVE; _SAVE="${_SAVE:-Y}"
  if [[ "$_SAVE" =~ ^[Yy] ]]; then
    printf 'EMAILJS_PUBLIC_KEY=%s\nEMAILJS_SERVICE_ID=%s\nEMAILJS_TEMPLATE_ID=%s\n' \
      "$EMAILJS_PUBLIC_KEY" "$EMAILJS_SERVICE_ID" "$EMAILJS_TEMPLATE_ID" > "$CREDS_FILE"
    chmod 600 "$CREDS_FILE"
    printf '  Saved to .emailjs-creds\n\n'
  fi
}

if [[ -f "$CREDS_FILE" ]]; then
  source "$CREDS_FILE"
  printf 'Saved EmailJS credentials found:\n'
  printf '  Public Key:  %s\n' "${EMAILJS_PUBLIC_KEY:-}"
  printf '  Service ID:  %s\n' "${EMAILJS_SERVICE_ID:-}"
  printf '  Template ID: %s\n' "${EMAILJS_TEMPLATE_ID:-}"
  printf 'Use saved credentials? [Y/n]: '
  read -r _USE; _USE="${_USE:-Y}"
  if [[ ! "$_USE" =~ ^[Yy] ]]; then
    unset EMAILJS_PUBLIC_KEY EMAILJS_SERVICE_ID EMAILJS_TEMPLATE_ID
    _prompt_creds
  fi
else
  _prompt_creds
fi

[[ -z "${EMAILJS_PUBLIC_KEY:-}"  ]] && { printf 'ERROR: Public Key required.\n';   exit 1; }
[[ -z "${EMAILJS_SERVICE_ID:-}"  ]] && { printf 'ERROR: Service ID required.\n';   exit 1; }
[[ -z "${EMAILJS_TEMPLATE_ID:-}" ]] && { printf 'ERROR: Template ID required.\n';  exit 1; }

printf '[1/3] Injecting credentials into index.html...\n'
sed -i '' \
  "s/emailjs\.init('[^']*')/emailjs.init('${EMAILJS_PUBLIC_KEY}')/" \
  "$HTML_FILE"
sed -i '' \
  "s/emailjs\.send('[^']*', '[^']*',/emailjs.send('${EMAILJS_SERVICE_ID}', '${EMAILJS_TEMPLATE_ID}',/" \
  "$HTML_FILE"
printf '  Done.\n'

printf '[2/3] Committing...\n'
cd "$ROOT_DIR"
git add index.html
if git diff --cached --quiet; then
  printf '  No changes to commit (credentials unchanged).\n'
else
  git commit -m "deploy: update EmailJS credentials"
  printf '  Committed.\n'
fi

printf '[3/3] Pushing to GitHub Pages...\n'
git push origin main
printf '  Pushed — site live in ~30 s.\n'

printf '\n  Site: https://cascadestaffinggroup.com\n'
printf '  Repo: https://github.com/bganguly/cascade-staffing-site\n\n'
