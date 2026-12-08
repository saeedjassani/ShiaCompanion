# Admins and super admins

Admin access is a Firebase Auth custom claim on the person's account:

- **`admin: true`** shows the admin tools on Home (Usage, Mistake Reports,
  Content Requests, the Ziyarat Guide while it is gated) and opens the
  admin-only rules in `firestore.rules` and `database.rules.json`.
- **`superAdmin: true`** (always alongside `admin`) also shows **Manage
  Admins**, where a super admin adds an admin by email and removes one.

## How Manage Admins works

Claims can only be set with the Admin SDK, so the app never sets them:

1. The app writes a request to `admin_requests` (`grant` with an email,
   `revoke` with a uid, or `sync`). `firestore.rules` lets only a super admin
   create one, under their own uid.
2. The `processAdminRequest` Cloud Function (`functions/src/index.ts`) checks
   the requester really is a super admin, changes the claim, updates the
   `admins` registry, and writes `status` (`done`/`error`) and a `message`
   back onto the request, which the app shows.
3. `admins/{uid}` lists who has access (claims can't be queried). Only the
   function and `setAdmin.js` write it; only a super admin can read it.

"Find existing admins" (the sync button) rebuilds `admins` from the claims
every account holds, so admins made before this existed show up.

Limits, on purpose:

- Super admin is granted and taken away only with `setAdmin.js`, never from
  the app, so no one can lock the owner out or promote themselves.
- No one can remove their own access from the app.
- The person must have signed in to the app once (their email must have an
  account). A new admin sees the tools the next time they open the app; a
  removed admin's access ends within an hour, when their ID token refreshes.

## Setting it up

1. Deploy the rules and the function:

   ```bash
   firebase deploy --only firestore:rules,functions
   ```

   The function is a Firestore trigger in the default region (`us-central1`);
   if the Firestore database is in a single region elsewhere, give
   `onDocumentCreated` a matching `region`.

2. Make yourself super admin once, with a service-account key saved as
   `serviceAccountKey.json` in the repo root (gitignored):

   ```bash
   node setAdmin.js you@example.com --super
   ```

3. Reopen the app, open **Manage Admins** on Home and tap the sync button to
   list the admins that already exist.

`setAdmin.js` also does `--revoke` (remove all admin rights) and
`--revoke-super` (keep admin, drop super admin).
