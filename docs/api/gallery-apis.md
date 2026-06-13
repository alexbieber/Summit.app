# Gallery APIs

Base path: `/api/events/:eventId/gallery`

## GET `/api/events/:eventId/gallery`
- **Usage**: List media for gallery page.
- **Input**: Optional query `status=APPROVED`; auth required.
- **Output (200)**
```json
{
  "success": true,
  "data": [{ "_id": "m1", "kind": "IMAGE", "status": "APPROVED", "key": "events/e1/gallery/m1/a.jpg", "url": "https://..." }]
}
```
- **Behavior**: Returns signed download URL per media key.

## POST `/api/events/:eventId/gallery/upload-url`
- **Usage**: Get presigned upload URL before uploading file.
- **Input**
```json
{ "fileName": "cover.jpg", "contentType": "image/jpeg" }
```
- **Output (200)**
```json
{
  "success": true,
  "data": {
    "uploadUrl": "https://s3-presigned-url",
    "key": "events/e1/gallery/mid/cover.jpg",
    "mediaId": "uuid"
  }
}
```
- **Behavior**: Returns mock URL in dev/no-S3 mode.

## POST `/api/events/:eventId/gallery`
- **Usage**: Confirm uploaded media metadata.
- **Input**
```json
{
  "mediaId": "uuid",
  "key": "events/e1/gallery/mid/cover.jpg",
  "kind": "IMAGE",
  "caption": "Main stage",
  "contentType": "image/jpeg",
  "size": 124000
}
```
- **Output (201)**
```json
{ "success": true, "data": { "_id": "m1", "eventId": "e1", "status": "APPROVED" } }
```
- **Behavior**: HOST uploads auto-approve; COHOST/GUEST uploads default to pending.

## POST `/api/events/:eventId/gallery/:mediaId/approve`
- **Usage**: Approve pending media.
- **Input**: No body.
- **Output (200)**
```json
{ "success": true, "data": { "_id": "m1", "status": "APPROVED" } }
```
- **Behavior**: Requires `canManageGallery`.

## POST `/api/events/:eventId/gallery/:mediaId/reject`
- **Usage**: Reject media.
- **Input**: No body.
- **Output (200)**
```json
{ "success": true, "data": { "_id": "m1", "status": "REJECTED" } }
```
- **Behavior**: Requires `canManageGallery`.

## DELETE `/api/events/:eventId/gallery/:mediaId`
- **Usage**: Delete media.
- **Input**: No body.
- **Output (200)**
```json
{ "success": true, "data": { "deleted": true } }
```
- **Behavior**: Deletes S3 object (if enabled) and DB row.
