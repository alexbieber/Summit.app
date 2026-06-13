# Webhook APIs

## POST `/api/webhooks/twilio`
- **Usage**: Receive Twilio WhatsApp delivery callbacks.
- **Input**
```json
{
  "MessageSid": "SM123",
  "MessageStatus": "delivered",
  "To": "whatsapp:+919876543210"
}
```
- **Output (200)**
```json
{ "success": true, "data": { "received": true } }
```
- **Behavior**: Persists status update in `NotificationLog` (`SENT` for delivered, otherwise `FAILED`).
