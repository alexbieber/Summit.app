<p align="center">
  <img src="docs/screenshots/banner.png" alt="Summit — corporate events app" width="100%" />
</p>

<h1 align="center">Summit</h1>

<p align="center">
  <strong>Discover corporate programs · Register delegates · Manage passes</strong><br/>
  A production-ready Flutter app for conferences, summits, workshops, and business events across Delhi NCR.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.2+-02569B?logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.2+-0175C2?logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Platform-iOS%20%7C%20Android%20%7C%20Web-lightgrey" alt="Platform" />
  <img src="https://img.shields.io/badge/State-Riverpod-5B6CF9" alt="Riverpod" />
  <img src="https://img.shields.io/badge/Brand-%23E23744-E23744" alt="Brand color" />
</p>

<p align="center">
  <a href="#-screenshots">Screenshots</a> ·
  <a href="#-features">Features</a> ·
  <a href="#-quick-start">Quick start</a> ·
  <a href="#-demo-mode">Demo mode</a> ·
  <a href="#-build">Build</a> ·
  <a href="#-docs">Docs</a>
</p>

---

## ✨ Overview

**Summit** helps professionals browse corporate programs, explore venues on a map, register as delegates, and carry a digital pass for check-in — all in one polished mobile experience.

Built for **App Store review** with a fully offline demo mode (no backend required).

| | |
|---|---|
| **Bundle ID** | `com.meeraaitech.summitcertificates` |
| **Version** | 1.0.0+1 |
| **Backend** | Optional REST API — demo works standalone |

---

## 📱 Screenshots

<p align="center">
  <img src="docs/screenshots/welcome.png" alt="Welcome" width="19%" />
  <img src="docs/screenshots/discover.png" alt="Discover" width="19%" />
  <img src="docs/screenshots/map.png" alt="Map" width="19%" />
  <img src="docs/screenshots/detail.png" alt="Event detail" width="19%" />
  <img src="docs/screenshots/passes.png" alt="Passes" width="19%" />
</p>

<p align="center"><em>Welcome · Discover · Venue map · Program detail · Delegate pass</em></p>

> Screenshots are generated from the Summit design system and demo assets.  
> Regenerate anytime: `python3 tool/generate_readme_screenshots.py`

---

## 🚀 Features

### Discover
- Spotlight hero carousel with poster-style program cards
- Category rails — Conference, Summit, Workshop, Networking, Offsite, and more
- Search, filters, saved programs, and genre quick actions
- Pull-to-refresh and skeleton loading states

### Map
- Fast venue map with OpenStreetMap / CARTO tiles
- Venue pins grouped by location with bottom carousel
- Expandable venue sheet — address, directions, programs at venue
- Live location (optional) for nearby venues

### Registration & passes
- Register for programs with delegate checkout flow
- **Passes** tab — upcoming & past registrations
- Digital delegate pass sheet with QR for check-in
- RSVP confirmation flow for invited guests

### Auth & profile
- Phone + password sign-in, OTP verification, sign-up
- **Try Demo** — instant access for reviewers
- Profile — theme toggle, legal links, support, account deletion

---

## ⚡ Quick start

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) ≥ 3.2
- Xcode (iOS) or Android Studio (Android)
- Optional: Python 3 + Pillow for asset scripts

### Run locally

```bash
git clone https://github.com/alexbieber/Summit.app.git
cd Summit.app

cp .env.example .env   # edit API_BASE_URL for production

flutter pub get
flutter run
```

### Demo mode (no backend)

On **Welcome**, tap **Try Demo** — or sign in with:

| Field | Value |
|-------|-------|
| Phone | `9876543210` |
| Password | `SummitDemo2026!` |

**Suggested flow:** Welcome → Discover → Map → Event detail → Register → Passes → View pass

---

## 🛠 Build

```bash
# Android release APK
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk

# iOS (requires signing)
flutter build ipa --release

# Regenerate app icons
python3 tool/generate_app_icon.py
dart run flutter_launcher_icons

# Regenerate discover tiles & demo posters
python3 tool/generate_discover_assets.py
```

---

## 🏗 Project structure

```
lib/
├── core/           # API, auth, demo data, discover filters, location, theme
├── features/
│   ├── auth/       # Welcome, login, signup, OTP
│   ├── home/       # Discover, map, shell navigation
│   ├── bookings/   # Registration, passes, saved programs
│   ├── events/     # Program detail
│   └── settings/   # Profile & legal
└── shared/widgets/summit/   # Reusable Summit UI components

assets/
├── icons/          # App icon
├── discover/icons/ # Category & quick-action tiles
└── images/events/  # Demo program posters

docs/
├── screenshots/    # README gallery
├── api/            # REST API contracts
└── APP_STORE_SUBMISSION.md
```

---

## 🧩 Tech stack

| Layer | Choice |
|-------|--------|
| UI | Flutter · Material 3 · Google Fonts |
| State | Riverpod |
| Routing | go_router |
| Networking | Dio |
| Maps | flutter_map · latlong2 · geolocator |
| Storage | shared_preferences |
| Scanner | mobile_scanner (QR check-in) |

---

## 📚 Docs

- [API contracts](docs/api/README.md)
- [App Store submission checklist](docs/APP_STORE_SUBMISSION.md)

### Environment variables (`.env`)

| Key | Purpose |
|-----|---------|
| `API_BASE_URL` | Production REST API (HTTPS) |
| `PRIVACY_POLICY_URL` | Privacy policy link |
| `TERMS_OF_SERVICE_URL` | Terms of service link |
| `SUPPORT_EMAIL` | Support contact |

See [`.env.example`](.env.example) for the full template.

---

## 🗺 Map & location

Location permission is **optional**. When granted, Summit uses your position for nearby venues and map centering. Programs without coordinates still appear in Discover.

---

## 🤝 Contributing

1. Fork the repo
2. Create a feature branch
3. Run `flutter analyze` and `flutter test`
4. Open a pull request

---

<p align="center">
  <img src="assets/icons/app_icon.png" alt="Summit icon" width="64" />
  <br/><br/>
  <sub>© 2026 Summit · Corporate events, reimagined.</sub>
</p>
