# Sub-events APIs

Base path: `/api/events/:eventId/sub-events`

All endpoints require auth and `canEdit` permission.

## GET `/api/events/:eventId/sub-events`
- **Usage**: List sub-events with group access mapping.
- **Input**: No body.
- **Output (200)**
```json
{
  "success": true,
  "data": [
    {
      "_id": "s1",
      "title": "Sangeet",
      "imageKey": "events/e1/gallery/m1/sangeet.jpg",
      "startAt": "2026-12-01T10:00:00.000Z",
      "endAt": "2026-12-01T12:00:00.000Z",
      "groupIds": ["gr1", "gr2"]
    }
  ]
}
```
- **Behavior**: Returns sorted sub-events and merged group access ids.

## POST `/api/events/:eventId/sub-events`
- **Usage**: Create sub-event.
- **Input**
```json
{
  "title": "Sangeet",
  "description": "Music ceremony",
  "imageKey": "events/e1/gallery/m1/sangeet.jpg",
  "venue": "Main Lawn",
  "startAt": "2026-12-01T10:00:00.000Z",
  "endAt": "2026-12-01T12:00:00.000Z",
  "ticketRequired": true,
  "groupIds": ["gr1", "gr2"]
}
```
- **Output (201)**
```json
{ "success": true, "data": { "_id": "s1", "title": "Sangeet", "imageKey": "events/e1/gallery/m1/sangeet.jpg" } }
```
- **Behavior**: `imageKey` is required; optional group access rows are inserted.

## PATCH `/api/events/:eventId/sub-events/:subEventId`
- **Usage**: Update sub-event and optionally reset group access.
- **Input**
```json
{
  "title": "Sangeet Night",
  "groupIds": ["gr1"]
}
```
- **Output (200)**
```json
{ "success": true, "data": { "_id": "s1", "title": "Sangeet Night" } }
```
- **Behavior**: If `groupIds` provided, existing access is replaced.

## DELETE `/api/events/:eventId/sub-events/:subEventId`
- **Usage**: Delete sub-event.
- **Input**: No body.
- **Output (200)**
```json
{ "success": true, "data": { "deleted": true } }
```
- **Behavior**: Removes sub-event and related group access rows.
