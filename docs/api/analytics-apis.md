# Analytics APIs

## GET `/api/events/:eventId/analytics`
- **Usage**: Fetch analytics overview for event dashboard.
- **Input**: No body; requires auth + host/co-host access.
- **Output (200)**
```json
{
  "success": true,
  "data": {
    "rsvp": {
      "totalGuests": 120,
      "confirmed": 90,
      "declined": 10,
      "pending": 20,
      "cancelled": 0,
      "checkedIn": 72,
      "plusCountTotal": 35,
      "noResponse": 20
    },
    "taskSummary": { "total": 24, "todo": 8, "inProgress": 9, "done": 6, "overdue": 1, "blocked": 0 },
    "checkinTimeline": [{ "time": "2026-12-01T10:00:00.000Z", "count": 12 }],
    "subEventParticipation": [{ "subEventId": "s1", "title": "Sangeet", "issued": 80, "used": 65 }],
    "groupBreakdown": [{ "_id": "gr1", "name": "Family", "invited": 40, "confirmed": 35, "declined": 2, "pending": 3 }]
  }
}
```
- **Behavior**: Aggregates RSVP, tasks, check-ins, sub-event ticket usage, and group-level RSVP metrics.
