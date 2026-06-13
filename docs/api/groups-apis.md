# Groups APIs

Base path: `/api/events/:eventId/groups`

All endpoints require auth and `canManageGuests` permission.

## GET `/api/events/:eventId/groups`
- **Usage**: List groups for event.
- **Input**: No body.
- **Output (200)**
```json
{
  "success": true,
  "data": [{ "_id": "gr1", "name": "Family", "plusXDefault": 2, "memberCount": 12 }]
}
```
- **Behavior**: Returns computed `memberCount` from membership aggregation.

## POST `/api/events/:eventId/groups`
- **Usage**: Create guest group.
- **Input**
```json
{ "name": "Family", "plusXDefault": 2 }
```
- **Output (201)**
```json
{ "success": true, "data": { "_id": "gr1", "name": "Family", "plusXDefault": 2 } }
```
- **Behavior**: Stores group with event scope.

## PATCH `/api/events/:eventId/groups/:groupId`
- **Usage**: Update group values.
- **Input**
```json
{ "name": "Close Family", "plusXDefault": 1 }
```
- **Output (200)**
```json
{ "success": true, "data": { "_id": "gr1", "name": "Close Family", "plusXDefault": 1 } }
```
- **Behavior**: Partial update supported.

## DELETE `/api/events/:eventId/groups/:groupId`
- **Usage**: Delete group.
- **Input**: No body.
- **Output (200)**
```json
{ "success": true, "data": { "deleted": true } }
```
- **Behavior**: Deletes group and its guest-membership links.

## GET `/api/events/:eventId/groups/:groupId/members`
- **Usage**: List members inside a group.
- **Input**: No body.
- **Output (200)**
```json
{
  "success": true,
  "data": [{ "_id": "m1", "guestId": { "_id": "g1", "name": "Rahul Sharma" }, "groupId": "gr1" }]
}
```
- **Behavior**: Returns membership records populated with guest profile.

## POST `/api/events/:eventId/groups/:groupId/assign`
- **Usage**: Assign guests to group in bulk.
- **Input**
```json
{ "guestIds": ["g1", "g2", "g3"] }
```
- **Output (200)**
```json
{ "success": true, "data": { "assigned": 3 } }
```
- **Behavior**: Uses bulk insert with duplicate-tolerant behavior.

## DELETE `/api/events/:eventId/groups/:groupId/members/:guestId`
- **Usage**: Remove single guest from group.
- **Input**: No body.
- **Output (200)**
```json
{ "success": true, "data": { "removed": true } }
```
- **Behavior**: Deletes one membership row.
