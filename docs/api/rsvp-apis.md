# RSVP APIs

## Public RSVP APIs

Base path: `/api/rsvp`

### GET `/api/rsvp/invite/:token`
- **Usage**: Open invite landing page for guest RSVP.
- **Input**: URL token.
- **Output (200)**
```json
{
  "success": true,
  "data": {
    "guest": { "_id": "g1", "name": "Rahul" },
    "event": { "_id": "e1", "title": "Wedding", "status": "PUBLISHED" },
    "subEvents": [],
    "maxPlusX": 2,
    "rsvp": null,
    "form": null
  }
}
```
- **Behavior**: Token works only when invite has been sent and event is published.

### POST `/api/rsvp/invite/:token`
- **Usage**: Submit RSVP response.
- **Input**
```json
{
  "status": "CONFIRMED",
  "plusCount": 1,
  "plusGuestNames": ["Anita"],
  "formAnswers": { "meal": "Veg" },
  "formId": "f1"
}
```
- **Output (200)**
```json
{
  "success": true,
  "data": {
    "rsvp": { "_id": "r1", "status": "CONFIRMED", "plusCount": 1, "qrToken": "jwt-qr-token" },
    "guest": { "_id": "g1", "name": "Rahul" },
    "event": { "_id": "e1", "title": "Wedding" }
  }
}
```
- **Behavior**: Creates/updates RSVP, enforces RSVP deadline and plus limits, generates QR + tickets for confirmed status.

### GET `/api/rsvp/qr/:token`
- **Usage**: Resolve QR token into display data.
- **Input**: URL token.
- **Output (200)**
```json
{
  "success": true,
  "data": {
    "qrDataUrl": "data:image/png;base64,...",
    "rsvp": { "_id": "r1", "status": "CONFIRMED" }
  }
}
```
- **Behavior**: Returns embeddable QR image data URL.

## Event-scoped RSVP Management APIs

Base path: `/api/events`

### GET `/api/events/:eventId/rsvps`
- **Usage**: Host/co-host RSVP monitor.
- **Input**: No body.
- **Output (200)**
```json
{
  "success": true,
  "data": [{ "_id": "r1", "status": "CONFIRMED", "guestId": { "_id": "g1", "name": "Rahul" } }]
}
```
- **Behavior**: Returns RSVP list with populated guest identities.

### POST `/api/events/:eventId/guests/:guestId/invite`
- **Usage**: Send RSVP invite to one guest.
- **Input**: No body.
- **Output (200)**
```json
{
  "success": true,
  "data": {
    "sent": true,
    "url": "http://localhost:5173/invite/<inviteToken>",
    "platformInviteEnabled": true
  }
}
```
- **Behavior**: Sends invite via configured invite channel logic, sets `inviteSentAt`, and toggles `platformInviteEnabled` based on whether guest has platform account.

### POST `/api/events/:eventId/invites/bulk`
- **Usage**: Send invites for all or selected guests.
- **Input**
```json
{ "guestIds": ["g1", "g2"] }
```
- **Output (200)**
```json
{ "success": true, "data": { "sent": 2, "platformEnabled": 1 } }
```
- **Behavior**: Iterates guests and applies same invite decision logic per guest.
