# System APIs

## GET `/healthz`
- **Usage**: Health check for load balancer/monitoring.
- **Input**: No body.
- **Output (200)**
```json
{
  "success": true,
  "data": {
    "status": "ok",
    "env": "development"
  }
}
```
- **Behavior**: Lightweight readiness endpoint from Express app.
