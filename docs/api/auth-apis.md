# Auth APIs

Base path: `/api/auth`

## POST `/signup/phone`
- **Usage**: Create account and trigger signup OTP.
- **Input**
```json
{
  "name": "Ganesh Mishra",
  "phone": "+919876543210",
  "password": "StrongPass123",
  "email": "ganesh@example.com"
}
```
- **Output (201)**
```json
{
  "success": true,
  "data": {
    "user": { "_id": "u1", "name": "Ganesh Mishra", "phone": "+919876543210", "isVerified": false },
    "sent": true,
    "devOtp": "123456"
  }
}
```
- **Behavior**: Creates user as unverified, enforces unique phone/email, sends signup OTP with cooldown checks.

## POST `/signup/verify-otp`
- **Usage**: Verify signup OTP and complete login.
- **Input**
```json
{ "phone": "+919876543210", "otp": "123456" }
```
- **Output (201)**
```json
{
  "success": true,
  "data": {
    "user": { "_id": "u1", "name": "Ganesh Mishra", "phone": "+919876543210", "isVerified": true },
    "accessToken": "<jwt>",
    "refreshToken": "<refresh>"
  }
}
```
- **Behavior**: Marks user verified, returns token pair, sets `access_token` + `refresh_token` httpOnly cookies.

## POST `/signup/resend-otp`
- **Usage**: Resend signup OTP for unverified account.
- **Input**
```json
{ "phone": "+919876543210" }
```
- **Output (200)**
```json
{ "success": true, "data": { "sent": true, "devOtp": "123456" } }
```
- **Behavior**: Works only for existing unverified user; respects resend cooldown.

## POST `/signin/phone`
- **Usage**: Password login with phone.
- **Input**
```json
{ "phone": "+919876543210", "password": "StrongPass123" }
```
- **Output (200)**
```json
{
  "success": true,
  "data": {
    "user": { "_id": "u1", "phone": "+919876543210", "roles": ["HOST", "GUEST"] },
    "accessToken": "<jwt>",
    "refreshToken": "<refresh>"
  }
}
```
- **Behavior**: Requires verified user and valid password.

## POST `/otp/send`
- **Usage**: Start passwordless sign-in OTP flow.
- **Input**
```json
{ "phone": "+919876543210" }
```
- **Output (200)**
```json
{ "success": true, "data": { "sent": true, "devOtp": "123456" } }
```
- **Behavior**: Allowed only for existing verified users.

## POST `/otp/verify`
- **Usage**: Complete passwordless sign-in.
- **Input**
```json
{ "phone": "+919876543210", "otp": "123456" }
```
- **Output (200)**
```json
{
  "success": true,
  "data": {
    "user": { "_id": "u1", "phone": "+919876543210" },
    "accessToken": "<jwt>",
    "refreshToken": "<refresh>"
  }
}
```
- **Behavior**: Verifies SIGNIN OTP and returns tokens.

## POST `/refresh`
- **Usage**: Rotate access/refresh tokens.
- **Input**
```json
{ "refreshToken": "<refresh>" }
```
- **Output (200)**
```json
{
  "success": true,
  "data": { "accessToken": "<jwt>", "refreshToken": "<new-refresh>", "user": { "_id": "u1" } }
}
```
- **Behavior**: Accepts refresh token from body or cookie; revokes old token and issues new pair.

## POST `/logout`
- **Usage**: Revoke current refresh token.
- **Input**
```json
{ "refreshToken": "<refresh>" }
```
- **Output (200)**
```json
{ "success": true, "data": { "loggedOut": true } }
```
- **Behavior**: Revokes token (if present) and clears auth cookies.

## GET `/me`
- **Usage**: Fetch authenticated user profile.
- **Input**: No body; requires `Authorization: Bearer <accessToken>`.
- **Output (200)**
```json
{
  "success": true,
  "data": { "_id": "u1", "name": "Ganesh Mishra", "phone": "+919876543210", "roles": ["HOST", "GUEST"] }
}
```
- **Behavior**: Returns sanitized user object (no password hash).

## DELETE `/account` (recommended for App Store)
- **Usage**: Permanently delete the authenticated user account.
- **Input**: No body; requires `Authorization: Bearer <accessToken>`.
- **Output (200)**
```json
{ "success": true, "data": { "deleted": true } }
```
- **Behavior**: Removes user and revokes tokens. Mobile also tries `DELETE /me` and `DELETE /api/users/me` as fallbacks.

## Backward-compatible aliases
- `POST /register` -> same behavior as `/signup/phone`
- `POST /login` -> same behavior as `/signin/phone`
