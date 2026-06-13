# Events APIs

Base path: `/api/events`

## GET `/discover`
- **Usage**: Public Summit discover catalog. Published corporate programs for a city.
- **Query**: `city`, `category`, `q` (search).
- **Output (200)**
```json
{
  "success": true,
  "data": [
    {
      "_id": "e1",
      "title": "India SaaS Leadership Summit",
      "status": "PUBLISHED",
      "minPrice": 299,
      "currency": "INR",
      "isFree": false,
      "category": "Conference",
      "offerText": "10% OFF",
      "multipleDates": false,
      "artists": ["Arpit Bala"],
      "venue": { "name": "Studio", "address": "Delhi", "lat": 28.6, "lng": 77.2 }
    }
  ]
}
```
- **Behavior**: Returns only `PUBLISHED` events open for booking. Mobile app falls back to `GET /` when this route is unavailable.

## GET `/`
- **Usage**: Dashboard event feed for authenticated user.
- **Input**: No body; requires auth.
- **Output (200)**
```json
{
  "success": true,
  "data": {
    "hostEvents": [{ "_id": "e1", "title": "Wedding", "status": "PUBLISHED" }],
    "cohostEvents": [{ "_id": "e2", "title": "Reception", "status": "DRAFT" }],
    "invitedEvents": [{ "_id": "e3", "title": "Sangeet", "inviteToken": "tok", "rsvpStatus": "PENDING" }]
  }
}
```
- **Behavior**: `invitedEvents` only includes events where guest invite is sent, platform invite enabled, and event status is `PUBLISHED`.

## POST `/`
- **Usage**: Create event as host.
- **Input**
```json
{
  "title": "Wedding Day",
  "description": "Main ceremony",
  "coverImageKey": "events/e1/cover.jpg",
  "venue": { "name": "Banquet Hall", "address": "Pune" },
  "startAt": "2026-12-01T10:00:00.000Z",
  "endAt": "2026-12-01T18:00:00.000Z",
  "rsvpDeadline": "2026-11-25T23:59:59.000Z",
  "plusXGlobal": 1
}
```
- **Output (201)**
```json
{ "success": true, "data": { "_id": "e1", "title": "Wedding Day", "status": "DRAFT" } }
```
- **Behavior**: Creates event owned by authenticated user.

## GET `/:eventId`
- **Usage**: Fetch single event detail.
- **Input**: No body; requires host/co-host access.
- **Output (200)**
```json
{ "success": true, "data": { "_id": "e1", "title": "Wedding Day", "status": "PUBLISHED" } }
```
- **Behavior**: Returns populated host identity.

## PATCH `/:eventId`
- **Usage**: Update event fields.
- **Input**
```json
{ "title": "Updated Wedding Day", "coverImageKey": "events/e1/new-cover.jpg" }
```
- **Output (200)**
```json
{ "success": true, "data": { "_id": "e1", "title": "Updated Wedding Day" } }
```
- **Behavior**: Increments event version.

## DELETE `/:eventId`
- **Usage**: Delete event and related data.
- **Input**: No body; host only.
- **Output (200)**
```json
{ "success": true, "data": { "deleted": true } }
```
- **Behavior**: Cascades delete to cohosts, guests, rsvps, tasks, forms, media, etc.

## POST `/:eventId/publish`
- **Usage**: Publish event.
- **Input**: No body; host only.
- **Output (200)**
```json
{ "success": true, "data": { "_id": "e1", "status": "PUBLISHED" } }
```
- **Behavior**: Fails if event cover image missing or any sub-event image missing.

## GET `/:eventId/cohosts`
- **Usage**: List co-hosts.
- **Input**: No body; host/co-host access.
- **Output (200)**
```json
{ "success": true, "data": [{ "_id": "ch1", "userId": { "_id": "u2", "name": "Priya" } }] }
```
- **Behavior**: Returns co-host records with user profile subset.

## POST `/:eventId/cohosts`
- **Usage**: Add or update co-host permissions.
- **Input**
```json
{
  "email": "priya@example.com",
  "canEdit": true,
  "canManageGuests": true,
  "canManageTasks": true,
  "canScan": true,
  "canManageGallery": false
}
```
- **Output (201)**
```json
{ "success": true, "data": { "_id": "ch1", "eventId": "e1", "userId": "u2" } }
```
- **Behavior**: User must already exist on platform.

## DELETE `/:eventId/cohosts/:coHostId`
- **Usage**: Remove co-host.
- **Input**: No body; host only.
- **Output (200)**
```json
{ "success": true, "data": { "removed": true } }
```
- **Behavior**: Deletes co-host relation by id within event scope.
