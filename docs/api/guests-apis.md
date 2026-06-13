# Guests APIs

Base path: `/api/events/:eventId/guests`

All endpoints require auth and `canManageGuests` permission.

## GET `/api/events/:eventId/guests`
- **Usage**: List guests with groups and RSVP status.
- **Input**: No body.
- **Output (200)**
```json
{
  "success": true,
  "data": [
    {
      "_id": "g1",
      "name": "Rahul",
      "phone": "+919876543210",
      "inviteToken": "tok",
      "inviteSentAt": "2026-05-13T10:00:00.000Z",
      "platformInviteEnabled": true,
      "groups": [{ "_id": "gr1", "name": "Family" }],
      "rsvp": { "status": "CONFIRMED", "checkedIn": false }
    }
  ]
}
```
- **Behavior**: Enriches base guest records with group memberships and RSVP snapshot.

## POST `/api/events/:eventId/guests`
- **Usage**: Add a single guest.
- **Input**
```json
{
  "name": "Rahul Sharma",
  "phone": "+919876543210",
  "email": "rahul@example.com",
  "plusXAllowed": -1,
  "groupIds": ["gr1"]
}
```
- **Output (201)**
```json
{ "success": true, "data": { "_id": "g1", "name": "Rahul Sharma", "inviteToken": "tok" } }
```
- **Behavior**: Enforces no duplicate phone/email per event; creates guest and optional group mappings.

## POST `/api/events/:eventId/guests/bulk`
- **Usage**: Bulk import guests from parsed CSV payload.
- **Input**
```json
{
  "guests": [
    { "name": "Aman", "phone": "+919876543200", "email": "aman@example.com", "plusXAllowed": 1, "groupName": "Family" },
    { "name": "Priya", "email": "priya@example.com", "groupName": "Friends" }
  ]
}
```
- **Output (201)**
```json
{
  "success": true,
  "data": {
    "created": 2,
    "skipped": 0,
    "skippedRows": []
  }
}
```
- **Behavior**: Creates missing groups by name, skips duplicates or rows missing both phone+email.

## PATCH `/api/events/:eventId/guests/:guestId`
- **Usage**: Update guest profile fields.
- **Input**
```json
{ "name": "Rahul S.", "plusXAllowed": 2 }
```
- **Output (200)**
```json
{ "success": true, "data": { "_id": "g1", "name": "Rahul S.", "plusXAllowed": 2 } }
```
- **Behavior**: Partial update on guest document.

## DELETE `/api/events/:eventId/guests/:guestId`
- **Usage**: Remove guest from event.
- **Input**: No body.
- **Output (200)**
```json
{ "success": true, "data": { "deleted": true } }
```
- **Behavior**: Deletes guest, guest-group mappings, and related RSVP records.
