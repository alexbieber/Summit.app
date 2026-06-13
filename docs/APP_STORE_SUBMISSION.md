# Summit — App Store submission checklist

## App Store Connect

| Field | Value |
|--------|--------|
| **Name** | Summit |
| **Subtitle** | Discover & register for business events |
| **Primary category** | Business |
| **Privacy Policy URL** | From `.env` → `PRIVACY_POLICY_URL` (in-app copy at `/legal/privacy`) |
| **Support URL** | `SUPPORT_URL` or mailto `SUPPORT_EMAIL` |
| **Copyright** | © Your Company Name 2026 |

### App Review Information

**Sign-in required:** Yes

| | |
|---|---|
| **User name** | `9876543210` |
| **Password** | `SummitDemo2026!` |

**Notes for reviewer:**

```
Summit is a corporate events app to discover programs, view venues on a map, and register for delegate passes.

Demo (no server required):
• Welcome → "Try Demo — no account needed", OR
• Login → "Continue with Demo (App Store review)", OR
• Phone: 9876543210 · Password: SummitDemo2026!

Flow: Discover → Map → Event detail → Register → Passes tab.

Location is optional (Map tab). No in-app payment in demo build.
Account deletion: Profile → Delete account.
```

### Privacy nutrition labels (declare accurately)

- **Contact info:** Phone, email (account)
- **Location:** Coarse/precise, when in use (map)
- **Identifiers:** User ID (auth)
- **Usage data:** Product interaction (if analytics added later)

### Export compliance

`ITSAppUsesNonExemptEncryption = false` in `Info.plist` (HTTPS only).

### Screenshots

Capture on iPhone 6.7": Welcome, Discover, Map, Event detail, Registration, Profile (legal links).

## Build

```bash
cp .env.example .env   # set HTTPS API + legal URLs
flutter build ipa --release
```

**Bundle ID:** `com.meeraaitech.summitcertificates` (iOS & Android)

## Backend (production)

Implement `DELETE /api/auth/account` (or alias documented in `auth-apis.md`) for real account deletion.

Use **HTTPS** for `API_BASE_URL` in production.
