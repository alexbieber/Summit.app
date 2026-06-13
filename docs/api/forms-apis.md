# Forms APIs

Base path: `/api/events/:eventId/forms`

## GET `/api/events/:eventId/forms`
- **Usage**: List forms for event.
- **Input**: No body.
- **Output (200)**
```json
{ "success": true, "data": [{ "_id": "f1", "title": "RSVP Form", "kind": "RSVP", "active": true }] }
```
- **Behavior**: Host/co-host access.

## POST `/api/events/:eventId/forms`
- **Usage**: Create form.
- **Input**
```json
{
  "title": "RSVP Form",
  "kind": "RSVP",
  "fields": [
    { "id": "meal", "type": "select", "label": "Meal", "required": true, "options": ["Veg", "Non-veg"] }
  ],
  "active": true
}
```
- **Output (201)**
```json
{ "success": true, "data": { "_id": "f1", "title": "RSVP Form", "kind": "RSVP" } }
```
- **Behavior**: Requires `canEdit`.

## GET `/api/events/:eventId/forms/:formId`
- **Usage**: Get single form.
- **Input**: No body.
- **Output (200)**
```json
{ "success": true, "data": { "_id": "f1", "title": "RSVP Form", "fields": [] } }
```
- **Behavior**: Host/co-host access.

## PATCH `/api/events/:eventId/forms/:formId`
- **Usage**: Update form.
- **Input**
```json
{ "title": "Updated RSVP Form", "active": false }
```
- **Output (200)**
```json
{ "success": true, "data": { "_id": "f1", "title": "Updated RSVP Form", "active": false } }
```
- **Behavior**: Requires `canEdit`.

## DELETE `/api/events/:eventId/forms/:formId`
- **Usage**: Delete form and responses.
- **Input**: No body.
- **Output (200)**
```json
{ "success": true, "data": { "deleted": true } }
```
- **Behavior**: Also deletes `FormResponse` rows for this form.

## GET `/api/events/:eventId/forms/:formId/responses`
- **Usage**: List submitted responses.
- **Input**: No body.
- **Output (200)**
```json
{
  "success": true,
  "data": [{ "_id": "fr1", "guestId": { "_id": "g1", "name": "Rahul" }, "answers": { "meal": "Veg" } }]
}
```
- **Behavior**: Host/co-host access.

## GET `/api/events/:eventId/forms/:formId/responses/export`
- **Usage**: Export responses CSV.
- **Input**: No body.
- **Output (200)**
  - Content-Type: `text/csv`
  - Content-Disposition: `attachment; filename="form-<formId>.csv"`
  - CSV with fixed headers + dynamic form field columns.
- **Behavior**: Host/co-host access; returns raw CSV body.
