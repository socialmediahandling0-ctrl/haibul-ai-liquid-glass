# HAIBUL AI — Privacy Policy (Template)

> Update contact email and hosted domain details before publishing to Google Play Store.

**Effective Date:** December 26, 2026  
**Application:** HAIBUL AI (`com.haibul.haibul_ai`)

## 1. Local-Only vs Connected Mode
- **Local-Only Mode (no backend configured):** Prompts you type remain in local session memory on your device and are not sent to any external server. No fake AI replies are generated.
- **Connected Mode (HTTPS backend configured):** Account details, prompts, and subscription verification requests are sent over HTTPS/TLS solely to the configured backend service.

## 2. Data Collected (Connected Mode)
- **Account Information:** Email address and display name when you register or sign in.
- **Conversation Content:** Messages submitted to AI assistants to generate responses.
- **Voice Input:** Microphone access (`RECORD_AUDIO`) is requested only when you tap voice controls and uses Android's system speech recognizer.
- **Subscription Verification:** Google Play purchase tokens verified server-side to manage `FREE`, `PRO`, and `PREMIUM` entitlements.

## 3. Data Security
- Sensitive local tokens are stored using Android Keystore AES-256-GCM encryption on supported Android devices.
- Network traffic enforces HTTPS/TLS; cleartext HTTP is disabled.
- Android cloud backups are disabled (`allowBackup="false"`).

## 4. Account & Data Deletion
You can delete your account and associated server/local data anytime via **Settings → Account & Privacy → Delete Account**. For web-based deletion requests, provide your public support email before Play Store submission.

## 5. Contact
Replace with your official support email (e.g., `privacy@yourdomain.com`).
