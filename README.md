# Summit

Summit Flutter app to **discover corporate programs**, **register delegates**, and **manage passes** — with map, filters, and demo mode for App Store review.

## Setup

1. Install [Flutter](https://docs.flutter.dev/get-started/install).
2. Copy `.env.example` to `.env` and set `API_BASE_URL` (HTTPS in production), legal URLs, and support email.
3. Run:

```bash
flutter pub get
flutter run
```

**Demo (no backend):** Welcome → **Try Demo**, or phone `9876543210` / password `SummitDemo2026!`

## Docs

- API contracts: `docs/api/README.md`
- App Store checklist: `docs/APP_STORE_SUBMISSION.md`

## App structure

- **Discover** — search, genres, filters, carousels
- **Map** — CARTO/OSM tiles, category pins, directions
- **Passes** — registrations & delegate RSVPs
- **Profile** — theme, legal, support, delete account, sign out

### Map & location

Location is optional; used for nearby events and map pins.
