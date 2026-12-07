# PowerDash → TestFlight → App Store (Unlisted)

PowerDash wrapped as a native iOS app. Same proven pipeline as FixWatch:
Capacitor bundles the web dashboard, GitHub Actions builds and uploads to
TestFlight automatically on every push to `main`.

PowerDash is a **dashboard only** — no camera, no photos, no location — so it
asks for **no device permissions at all**. That makes review simpler than
FixWatch.

## What's automatic (CI)

On every push to `main` that touches `www/**`, `ios/**`,
`capacitor.config.json` or `fastlane/**`, the `TestFlight` workflow:

1. installs web deps and runs `npx cap sync ios`
2. signs with fastlane **match** (certs live in the shared private repo
   `arlito331/fixwatch-certs`)
3. archives and uploads the build to TestFlight

No Mac needed. You just need the repo secrets set once (below).

## One-time setup

### 1. Repo secrets (Settings → Secrets and variables → Actions)

Copy the **same five values** you already use for `fixwatch-app` — they are
account-level, not app-level, so they work unchanged:

| Secret | What it is |
| --- | --- |
| `CERTS_TOKEN` | GitHub token that can read `arlito331/fixwatch-certs` |
| `ASC_KEY_ID` | App Store Connect API key id |
| `ASC_ISSUER_ID` | App Store Connect issuer id |
| `ASC_KEY_CONTENT` | the `.p8` key, base64 |
| `MATCH_PASSWORD` | the match encryption passphrase |

### 2. App Store Connect app record — DONE Dec 6, 2026

Already created. Two things tripped us up, recorded here so they don't again:

- `produce` cannot create it. The installed fastlane rejects `api_key:` on that
  action, so the step was removed from the Fastfile. The record is made by hand.
- The App ID must exist **before** the record: developer.apple.com → Identifiers
  → + → App → Explicit → `com.powerfixinc.powerdash`. match does not create it.
- The name **PowerDash** is already taken on the App Store, so the record is
  called **PowerFixDash**. This does not matter: the home-screen name comes from
  `CFBundleDisplayName` in Info.plist, which is `PowerDash`.

SKU `powerdash-001`.

### 3. First build

Actions tab → **TestFlight** → **Run workflow**. ~15–20 min. The build then
appears under the PowerDash app → TestFlight. Answer the export-compliance
question **No** (the plist already declares `ITSAppUsesNonExemptEncryption`
false).

### 4. Testers

TestFlight → **Internal Testing** → add yourself + Joel by the Apple ID emails
on their iPhones (add them under Users and Access first). Internal testing needs
**no Apple review** — live the moment the build processes.

## Updating later

The web dashboard is bundled. After changing the PowerDash site:

```
cp ../powerdash/index.html www/index.html
git commit -am "update dashboard" && git push
```

CI rebuilds and ships to TestFlight automatically. Testers auto-update.

## App identity

- **App name:** PowerDash
- **Bundle ID:** com.powerfixinc.powerdash
- **Team:** M6V7WAF6DD
- **Certs repo (shared):** arlito331/fixwatch-certs
- **Marketing version:** 1.0 (build number = GitHub run number)

## Review answers (if asked)

- **What does the app do?** Internal sales-pipeline dashboard for PowerFix:
  shows each lead's stage, follow-up due dates, a map of leads across Latin
  America, and ready-to-send status reports. Request **unlisted distribution**.
- **Login?** A team password unlocks the encrypted data in the browser; a team
  access code enables saving. Supply a demo password in review notes if asked.
- **Permissions?** None — no camera, photos, or location.
