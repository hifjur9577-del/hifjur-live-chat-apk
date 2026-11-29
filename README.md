# Hifjur Live Chat — direct APK (GitHub Actions build)

Builds the signed release APK on GitHub's free runners. The APK is a
full-screen WebView that loads https://hifjur-live-chat.web.app
(package `live.hifjur.chat`, minSdk 21 / Android 5.0+, targetSdk 34,
versionCode 1, versionName 1.0).

## Secrets (repo → Settings → Secrets and variables → Actions)

| Secret | Value |
|---|---|
| `KEYSTORE_BASE64` | base64 of `hifjur-live-chat-release.keystore` (see below) |
| `KEYSTORE_PASSWORD` | `storePassword` from `apk-build/keystore/README-KEEP-SAFE.txt` |
| `KEY_ALIAS` | `keyAlias` from the same file |
| `KEY_PASSWORD` | `keyPassword` from the same file |

Generate the base64 value locally (never commit the keystore itself):

```sh
base64 -w0 ~/workspace/hifjur-live-chat/apk-build/keystore/hifjur-live-chat-release.keystore
```

## Run

Push to `main`, or run the workflow manually from the Actions tab
("Build release APK" → Run workflow). The signed APK is uploaded as the
workflow artifact **Hifjur-Live-Chat-v1.0-github.apk** (download it from
the completed run). The workflow also verifies it with `apksigner`
(v1+v2+v3 must all be true) and `aapt2 dump badging`.

Free tier: GitHub Free gives 2,000 Actions minutes/month for private
repos — one build takes ~2–4 minutes, so this costs nothing.
