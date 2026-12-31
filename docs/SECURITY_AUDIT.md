# HAIBUL AI — Security Audit Report

> No software system can honestly claim to be 100% hack-proof. This report documents implemented controls, verified checks, and remaining external hardening required before public launch.

## Implemented Controls
- **No Embedded Secrets:** Zero AI API keys, OAuth secrets, keystore passwords, or service account JSON files exist in Dart, Android resources, APK assets, or GitHub source files. `.gitignore` explicitly excludes `key.properties`, `*.jks`, `*.keystore`, `.env`, and `*service-account*.json`.
- **Transport Security:** `AppConfig.normalizedApiBaseUrl` rejects cleartext `http://` endpoints outside `localhost`/`127.0.0.1`. Android `network_security_config.xml` and `usesCleartextTraffic="false"` enforce HTTPS/TLS using system CAs.
- **Hardware-Backed Local Storage:** `MainActivity.kt` implements `com.haibul.haibul_ai/security` using **Android Keystore `AES/GCM/NoPadding` (256-bit)** with unique per-write IVs and 128-bit authentication tags. No encryption keys are hardcoded. On Web/test hosts, storage uses volatile in-memory fallback and reports this honestly in the UI.
- **Android Backup Hardening:** `android:allowBackup="false"` and `android:fullBackupContent="false"`.
- **Release Hardening:** R8 shrinking (`isMinifyEnabled = true`), resource shrinking (`isShrinkResources = true`), ProGuard rules, and Dart `--obfuscate --split-debug-info` in the release CI workflow.
- **Backend Security (`backend/server.mjs`):**
  - Scrypt salted password hashing + constant-time `crypto.timingSafeEqual`.
  - HMAC-SHA256 bearer tokens with expiration and logout revocation; production startup refuses missing/weak `<32`-char `AUTH_TOKEN_SECRET`.
  - Input validation, 128 KB JSON body limit, per-IP sliding-window rate limiting, and tier quota enforcement.
  - Security headers (`Strict-Transport-Security`, `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: no-referrer`, `Cache-Control: no-store`).
  - Honest `503` responses when external AI, Google Sign-In, Play Billing, or Play Integrity credentials are not configured.
- **Zero Fake Auth or Fake Billing:** Paid tiers (`PRO`, `PREMIUM`) are never unlocked by local booleans or client-side flags.

## Required External Hardening Before Play Store Launch
1. Replace the backend's in-memory `Map` user/token store with a persistent encrypted database (e.g., PostgreSQL / Cloud SQL / Firestore).
2. Terminate TLS 1.3 via a managed reverse proxy/ingress (Cloud Run, Nginx, or Cloudflare) in front of `backend/server.mjs`.
3. Wire official Google ID token verification (`google-auth-library`), Play Developer API `subscriptionsv2`, and Play Integrity `decodeIntegrityToken` using server-side IAM credentials.
4. Generate and securely back up your real Play upload keystore outside Git.
5. Run automated dependency vulnerability scanning (Dependabot / `npm audit` / OSV-Scanner) in CI on a regular schedule.
