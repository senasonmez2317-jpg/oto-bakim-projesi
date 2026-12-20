# Security Review

Review scope: read-only inspection of server-side authorization for administrator operations.
Date: 2026-12-20

| # | Severity | File | Lines | Vulnerability | Confidence |
|---|----------|------:|------:|---------------|-----------|
| 1 | 🟠 HIGH | `backend/main.py` | 154–182 | The global appointment-list endpoint and appointment-status update endpoint do not require authentication or verify an administrator role. The login endpoint returns the role to the browser but does not issue server-verifiable session credentials; the admin-page restriction relies on client-side `localStorage` and is not server-side access control. | 10/10 |

## Impact

Unauthenticated callers can access customer and vehicle details through the appointment list and change appointment statuses through the update endpoint. Hiding or redirecting the admin page in the frontend does not protect these API routes.

## Recommended remediation

Add server-verifiable authentication and require an authenticated administrator for protected appointment operations. Derive the role from trusted server-side session or token state, not from browser storage or caller-supplied values.

No backend or database files were changed as part of this review.
