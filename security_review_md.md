# Security Review

Review scope: read-only inspection of server-side authorization, authentication handling, and API configuration for `Oto Bakım & Servis`.
Date: 2026-12-20

| # | Severity | File | Lines | Vulnerability | Confidence |
|---|----------|------:|------:|---------------|-----------|
| 1 | 🟠 HIGH | `backend/main.py` | 154–182 | The global appointment-list endpoint (`GET /api/randevular`) and appointment-status update endpoint (`PUT /api/randevular/{randevu_id}/durum`) do not require authentication or verify an administrator role. The login endpoint returns the role to the browser but does not issue server-verifiable session credentials; the admin-page restriction relies on client-side `localStorage` and is not server-side access control. | 10/10 |
| 2 | 🟡 MEDIUM | `backend/main.py` & `database/ornek_veriler.sql` | Login / Seed | Passwords are stored and compared in plain text without cryptographic hashing. Additionally, `ornek_veriler.sql` contains hard-coded plain-text passwords and contact details for seeded accounts. | 10/10 |
| 3 | 🟡 MEDIUM | `backend/main.py` | 10–15 | CORS is configured with `allow_origins=["*"]`, permitting requests from any external origin to interact with the API. | 10/10 |

## Impact

- **Finding #1 (HIGH):** Unauthenticated callers can access customer and vehicle details through the appointment list and change appointment statuses through the update endpoint. Hiding or redirecting the admin page in the frontend does not protect these API routes.
- **Finding #2 (MEDIUM):** If the database or repository is exposed, user and administrator credentials are immediately readable.
- **Finding #3 (MEDIUM):** Any untrusted website can make cross-origin requests to the API endpoints from a user's browser.

## Recommended Remediation

1. **Enforce server-side authorization:** Add server-verifiable authentication (session or signed JWT token) and require an authenticated administrator role for protected appointment operations. Derive the role from trusted server-side state, not from browser storage or caller-supplied values.
2. **Hash passwords & clean seed data:** Store salted password hashes (e.g., `bcrypt` or `Argon2`) instead of plain text, verify against the hash on login, and replace real contact details/passwords in `database/ornek_veriler.sql` with dummy test values before sharing or publishing the repository.
3. **Restrict CORS origins:** Replace `allow_origins=["*"]` with an explicit list of trusted frontend origins in production.

No backend or database files were changed as part of this review.