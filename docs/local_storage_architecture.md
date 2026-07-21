# Local storage architecture and migration audit

## Production audit

| Data/key | Previous storage | Type | Read locations | Write locations | Sensitive | Migration |
|---|---|---|---|---|---|---|
| `token` | SharedPreferences | JWT/string | API helper, document upload | two-step login | Yes | Android secure storage; Web legacy fallback |
| `refreshToken` | SharedPreferences if returned | String | No active refresh flow found | No active writer found | Yes | Android secure storage if present |
| `sessionId` | SharedPreferences | String | Session/login code | two-step login | Yes | Android secure storage; Web legacy fallback |
| `authSession` | SharedPreferences | JSON duplicating token, session, user, device | No required reader found | two-step login | Yes | New writes stopped; logout removes it |
| `loggedUser` | SharedPreferences | User JSON | preferences helper and providers | login/profile update | Personal | Retained for release-one compatibility; credential fields stripped on new login writes |
| `loggedPromoter` | SharedPreferences | Promoter JSON | preferences helper | promoter fetch | Personal | Retained for release-one compatibility |
| `isLogin`, `isLoggedIn` | SharedPreferences | bool | startup | login/logout/profile edit | No | Both aliases preserved |
| `isDark` | SharedPreferences | bool | startup/theme provider | theme provider | No | Read alias retained; new writes use `theme_mode` |
| `langCode`, `countryCode` | SharedPreferences | string | No active language persistence found | No active writer found | No | Aliases retained |
| `promoterLevel` | SharedPreferences | string | Navigation/login | Navigation/login | No | Retained UI setting |
| Location filters | SharedPreferences | strings | Location provider | Location provider | No | Retained UI settings |
| `query_history` | SharedPreferences | JSON list | Help & Support widget | Help & Support widget | User data | Copied to user-namespaced Hive on first read; legacy retained |
| `deviceId`, `deviceToken` | SharedPreferences | strings | Login device metadata | device setup/login | Potentially sensitive | Retained pending backend/device-token review |
| Settlement report cache | Memory | objects | Transaction provider | Transaction provider | User-specific | Remains memory-only; generic TTL cache is available but not wired without a product requirement |

No Hive, secure storage, SQLite, Isar, GetStorage, file-based JSON persistence,
cookie authentication, explicit `localStorage`, or `sessionStorage` implementation
was present. SharedPreferences on Web uses browser-accessible storage internally.

## Findings

- Tokens and session identifiers were plain SharedPreferences values.
- `authSession` duplicated authentication secrets in a large JSON value.
- Login state had two inconsistent keys.
- Logout either cleared every preference or removed only one login flag.
- User/search data was not consistently isolated by user ID.
- API helpers logged URLs, request bodies, and response bodies. Authentication
  endpoints can contain passwords or OTPs, so those logs were removed.
- Full user JSON was logged during profile updates; that log was removed.
- Older API contracts put OTPs and reset passwords in query strings. This is a
  backend/API risk because URLs can be logged outside the application.
- No token refresh implementation was found, so no API contract was invented.

## Final responsibilities

- SharedPreferences: theme, language, onboarding state, small UI flags, legacy
  compatibility keys, and non-sensitive per-step migration status.
- Hive: schema-versioned search history and bounded, expiring, non-sensitive API
  cache records. User-specific keys use `userId:dataType:recordId`.
- Android secure storage: access token, refresh token, and session ID. Secure
  values are excluded from Android cloud backup/device transfer.
- Web authentication: release one preserves the existing browser-accessible
  SharedPreferences mechanism. It is vulnerable to XSS and is not equivalent to
  Android Keystore-backed protection.
- Backend: accounts, roles, permissions, purchases, entitlements, and important
  records remain authoritative. Local state never grants authorization.

## Migration version 1

| Legacy key | New Android key | Completion key | Release-one fallback |
|---|---|---|---|
| `token` | `access_token_v2` | `migration_access_token_v1` | Read legacy if secure read/write fails |
| `refreshToken` | `refresh_token_v2` | `migration_refresh_token_v1` | Read legacy if secure read/write fails |
| `sessionId` | `session_id_v2` | `migration_session_id_v1` | Read legacy if secure read/write fails |
| `query_history` | Hive `search_history_v1` | Successful Hive records | Read legacy if Hive is unavailable/empty |

Each authentication value migrates independently: read new, validate, read
legacy, write new, read back, verify, and only then mark that step complete. The
process is idempotent and resumes after interruption. Legacy values are not
deleted during migration. Logout is the only intentional session deletion and
clears both new and legacy authentication locations while preserving theme and
language.

## Hive schema

| Box | Model | Schema | Adapter ID | Limits/isolation |
|---|---|---:|---:|---|
| `application_cache_v1` | `CacheEntry` | 1 | 41 | TTL, 100-entry default cap, optional user ID |
| `search_history_v1` | `SearchHistoryEntry` | 1 | 42 | User ID required, 50-entry write cap |

Corrupt, expired, or unsupported cache entries are ignored and only the affected
record is removed. A cache failure does not fail its source API request.

## Web backend requirements

The stronger Web design requires the backend to set session cookies using
`HttpOnly`, `Secure`, a narrowly scoped `Path`/`Domain`, and an appropriate
`SameSite` policy; implement CSRF protection where cross-site requests are
allowed; rotate sessions during login/refresh; provide server-side logout and
revocation; and configure credentialed CORS for the exact production origin.
This release does not change the API contract silently.

## Manual upgrade and six-user verification plan

1. Install the current production Android build and log in; record theme,
   language, promoter state, and Help & Support history.
2. Install the candidate APK over it without uninstalling. Verify login remains,
   preferences remain, authenticated APIs work, and migrated secure values are
   used.
3. Log out, verify authenticated calls fail, then log in as a different user and
   verify no prior user's Hive history/cache is shown.
4. Repeat on Web without clearing site data; test refresh, browser restart, two
   tabs, and logout. Confirm no authentication request/response values appear in
   browser logs.
5. After deployment approval, ask each of the approximately six users only to
   confirm retained login/preferences and core workflow operation. Do not request
   credentials, OTPs, or screenshots containing personal data.

Manual production-upgrade testing requires signed production artifacts, a real
account, and access to the deployed Web origin; it cannot be completed by unit
tests alone.

## Release and rollback checklist

- Back up signed artifacts and record current version/build numbers.
- Verify APK, AAB, Web builds, application ID, and release signing.
- Stage rollout; verify one existing account before expanding.
- Monitor only redacted storage/migration errors.
- Roll back the binary/Web bundle if login regression occurs. Legacy auth values
  remain available in release one, allowing the previous version to resume.
- Do not clear app/site data during rollback.
- Remove legacy values only in a later release after every active user has
  upgraded and migration telemetry is confirmed.
