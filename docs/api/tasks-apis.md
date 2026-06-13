# Tasks APIs

Base path: `/api/events/:eventId/tasks`

## GET `/api/events/:eventId/tasks`
- **Usage**: List all tasks for event.
- **Input**: No body.
- **Output (200)**
```json
{
  "success": true,
  "data": [{ "_id": "t1", "title": "Book Decor", "status": "TODO", "assigneeIds": [{ "_id": "u2", "name": "Priya" }] }]
}
```
- **Behavior**: Host/co-host access; includes populated assignees/sub-event title.

## GET `/api/events/:eventId/tasks/mine`
- **Usage**: List tasks assigned to current user.
- **Input**: No body.
- **Output (200)**
```json
{ "success": true, "data": [{ "_id": "t1", "title": "Book Decor", "status": "IN_PROGRESS" }] }
```
- **Behavior**: Filters by authenticated user id inside task assignees.

## POST `/api/events/:eventId/tasks`
- **Usage**: Create task.
- **Input**
```json
{
  "title": "Book Decor",
  "description": "Finalize stage decor",
  "assigneeIds": ["u2"],
  "priority": "HIGH",
  "phase": "PRE_EVENT",
  "dueAt": "2026-11-20T12:00:00.000Z",
  "subEventId": "s1"
}
```
- **Output (201)**
```json
{ "success": true, "data": { "_id": "t1", "title": "Book Decor", "priority": "HIGH" } }
```
- **Behavior**: Requires `canManageTasks`; emits realtime socket event `task:created`.

## PATCH `/api/events/:eventId/tasks/:taskId`
- **Usage**: Update task.
- **Input**
```json
{ "status": "BLOCKED", "blockedNote": "Vendor pending confirmation" }
```
- **Output (200)**
```json
{ "success": true, "data": { "_id": "t1", "status": "BLOCKED", "blockedNote": "Vendor pending confirmation" } }
```
- **Behavior**: Requires `canManageTasks`; emits `task:updated`.

## DELETE `/api/events/:eventId/tasks/:taskId`
- **Usage**: Delete task.
- **Input**: No body.
- **Output (200)**
```json
{ "success": true, "data": { "deleted": true } }
```
- **Behavior**: Requires `canManageTasks`; deletes comments and emits `task:deleted`.

## GET `/api/events/:eventId/tasks/:taskId/comments`
- **Usage**: List task comments.
- **Input**: No body.
- **Output (200)**
```json
{ "success": true, "data": [{ "_id": "c1", "body": "Started work", "userId": { "_id": "u2", "name": "Priya" } }] }
```
- **Behavior**: Host/co-host access.

## POST `/api/events/:eventId/tasks/:taskId/comments`
- **Usage**: Add task comment.
- **Input**
```json
{ "body": "Started work" }
```
- **Output (201)**
```json
{ "success": true, "data": { "_id": "c1", "body": "Started work", "userId": { "_id": "u2", "name": "Priya" } } }
```
- **Behavior**: Host/co-host access; emits realtime `task:comment`.
