# Scan APIs

## POST `/api/scan`
- **Usage**: Validate QR and mark check-in / sub-event ticket usage.
- **Input**
```json
{
  "token": "<qr-jwt-token>",
  "subEventId": "s1"
}
```
- **Output (200) examples**
```json
{ "success": true, "data": { "success": true, "guest": { "_id": "g1", "name": "Rahul" }, "subEvent": { "_id": "s1", "title": "Sangeet" } } }
```
```json
{ "success": true, "data": { "alreadyCheckedIn": true, "checkedInAt": "2026-05-13T10:00:00.000Z", "guest": { "_id": "g1" }, "rsvp": { "_id": "r1" } } }
```
- **Behavior**:
  - Rejects invalid/expired tokens.
  - Requires RSVP status `CONFIRMED`.
  - Without `subEventId`, marks event-level check-in.
  - With `subEventId`, validates ticket and marks as used.

## GET `/api/events/:eventId/scanner-init`
- **Usage**: Initialize scanner app with event + sub-event context.
- **Input**: No body.
- **Output (200)**
```json
{
  "success": true,
  "data": {
    "event": { "_id": "e1", "title": "Wedding", "status": "PUBLISHED" },
    "subEvents": [{ "_id": "s1", "title": "Sangeet" }]
  }
}
```
- **Behavior**: Requires `canScan` permission.
