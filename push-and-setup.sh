#!/bin/bash
# One-command setup for the GitHub Actions APK build.
# Run AFTER `gh auth login` succeeds (the owner signs in to GitHub himself).
# Creates the PRIVATE repo, pushes this folder, sets the 4 signing secrets
# (values read at runtime from keystore/README-KEEP-SAFE.txt — NEVER printed),
# triggers the workflow, waits for it, downloads + verifies the APK.
# Usage: ./push-and-setup.sh [repo-name]   (default: hifjur-live-chat-apk)
set -euo pipefail
REPO="${1:-hifjur-live-chat-apk}"
FULL_REPO="$(gh api user --jq .login)/$REPO"
BASE=~/workspace/hifjur-live-chat/apk-build
DIR=~/workspace/hifjur-live-chat/github-apk

gh auth status >/dev/null || { echo "gh is not authenticated — run 'gh auth login' first."; exit 1; }

if ! gh repo view "$REPO" >/dev/null 2>&1; then
  echo "Creating private repo $REPO ..."
  gh repo create "$REPO" --private --description "Hifjur Live Chat direct APK — built free with GitHub Actions"
fi

cd "$DIR"
git init -q 2>/dev/null || true
git add -A
git commit -qm "Hifjur Live Chat direct APK — GitHub Actions build" || true
git branch -M main
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$(gh api user --jq .login)/$REPO.git"
git push -u origin main

echo "Setting signing secrets (values are NOT printed) ..."
base64 -w0 "$BASE/keystore/hifjur-live-chat-release.keystore" | gh secret set KEYSTORE_BASE64 --repo "$FULL_REPO"
grep '^storePassword=' "$BASE/keystore/README-KEEP-SAFE.txt" | cut -d= -f2- | gh secret set KEYSTORE_PASSWORD --repo "$FULL_REPO"
grep '^keyAlias=' "$BASE/keystore/README-KEEP-SAFE.txt" | cut -d= -f2- | gh secret set KEY_ALIAS --repo "$FULL_REPO"
grep '^keyPassword=' "$BASE/keystore/README-KEEP-SAFE.txt" | cut -d= -f2- | gh secret set KEY_PASSWORD --repo "$FULL_REPO"

echo "Triggering workflow ..."
gh workflow run build-apk.yml --repo "$FULL_REPO"
RUN_ID=$(gh run list --repo "$FULL_REPO" --workflow build-apk.yml --limit 1 --json databaseId --jq '.[0].databaseId')
echo "Waiting for run $RUN_ID ..."
gh run watch "$RUN_ID" --repo "$FULL_REPO" --exit-status

echo "Downloading APK artifact ..."
rm -rf "$BASE/github-artifact" && mkdir -p "$BASE/github-artifact"
gh run download "$RUN_ID" --repo "$FULL_REPO" --name Hifjur-Live-Chat-v1.0-github.apk --dir "$BASE/github-artifact"
APK="$BASE/github-artifact/app-release.apk"
mv -f "$APK" "$BASE/Hifjur-Live-Chat-v1.0-github.apk"
APK="$BASE/Hifjur-Live-Chat-v1.0-github.apk"
ls -la "$APK"
sha256sum "$APK"
"$BASE/android-sdk/build-tools/34.0.0/apksigner" verify --verbose "$APK"
"$BASE/android-sdk/build-tools/34.0.0/aapt2" dump badging "$APK" | head -5
echo "GITHUB BUILD OK: $APK"
