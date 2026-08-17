# GeoMeNow Mock API Contract

**Audience:** backend, Android, iOS  
**Canonical in this repo:** this file + `MockServer/openapi.yaml` + `MockServer/GeoMeNow.postman_collection.json`  
**Android copy of the same contract:** sibling `GeoMeNow3.8/docs/MOCK_API.md`  
**Figma:** [GeoMeNow](https://www.figma.com/design/cZeAhZsZVnd1bXwlxiTfCh/GeoMeNow?node-id=0-1&p=f)  
**Fixtures the iOS app loads:** `GeoARLearning/Resources/Mock/`

This is the contract the native apps are built against. The real backend should match these paths, envelopes, and field names so the apps can swap the mock layer with a remote client without changing screens.

---

## 1. How to run the mock server

```bash
cd MockServer
npm start
```

| Setting | Default | Override |
|---|---|---|
| Base URL | `http://localhost:8080` | `PORT=8080` |
| Artificial delay | `250ms` | `MOCK_DELAY_MS=700` or `?delay=1000` |

No npm packages are required. The server reads the same JSON fixtures the iOS app bundles.

**Postman default fixtures:** `routes.json` maps bare `GET /properties/search` and `GET /properties/nearby` to **empty** fixtures. Use `?q=Giza` (or `?scenario=success` when a success file exists) to see listings. The iOS/Android apps do not use these Node defaults — they load success fixtures through their in-app mock layers.

### Scenario query params

Works on any mapped route when a matching fixture exists:

| Query | Behavior |
|---|---|
| `?scenario=success` | Happy-path fixture |
| `?scenario=empty` | Empty list / no results |
| `?scenario=error` | Error envelope + non-2xx status |
| `?delay=1000` | Extra latency in milliseconds |
| `?cursor=` | Pagination page 2 when a `*.page2` fixture exists |

Examples:

```text
GET  http://localhost:8080/home/feed?delay=800
GET  http://localhost:8080/properties/search?scenario=empty
POST http://localhost:8080/auth/login?scenario=error
GET  http://localhost:8080/me/saved-properties?cursor=saved_p2
```

### Dual mock strategy

| Layer | Used by | Purpose |
|---|---|---|
| Bundled fixtures + `MockNetworkLayer` | **iOS app at runtime** | Demo without Node |
| Bundled fixtures + `MockApiService` | **Android app at runtime** (sibling repo) | Demo without Node |
| `MockServer/` Node HTTP | Postman, OpenAPI checks, backend alignment | Shared HTTP API |

The iOS app does **not** call `http://localhost:8080`. There is no `URLSession` client in the app target. Run `cd MockServer && npm start` only when exercising Postman / OpenAPI.

Both layers consume the same JSON files. The app talks to **repository protocols**, not an HTTP client, so replacing `Mock*Repository` with `Remote*Repository` in `AppContainer` is the required app change.

---

## 2. Conventions

### Envelope

Success:

```json
{
  "data": { },
  "_endpoint": "GET /example",
  "_http_status": 200
}
```

`_endpoint` and `_http_status` are mock-only metadata. Clients should read `data`. The real API may omit the underscore fields.

Error:

```json
{
  "error": {
    "code": "invalid_credentials",
    "message": "Invalid email or password."
  },
  "_http_status": 401
}
```

### Auth header (future real API)

```http
Authorization: Bearer <access_token>
```

The mock server does not enforce JWT. Login still returns tokens so the real client can store them.

### IDs used in the demo

| Entity | ID |
|---|---|
| User | `u_noha_ali` |
| Riverside Apartment | `p_riverside_apartment` |
| Marina Tower | `p_marina_tower` |
| Modern Townhouse | `p_modern_townhouse` |
| Garden Loft | `p_garden_loft` |
| Agent | `a_james_hartwell` |
| Conversation | `c_lumina` |
| Viewing | `v_marina_001` |

### Demo map origin

`29.58, 31.09` (used for nearby, AR radar, and navigation).

### Pagination

Cursor-based. Pass `cursor` from the previous page. Page-2 fixtures exist for conversations, messages, search, saved properties, history, AR history, notifications, and related properties.

### Money

```json
{ "amount": 2400, "currency": "USD", "period": "month" }
```

`period` is omitted for sale listings (AED purchase prices).

---

## 3. Demo credentials

| Field | Value |
|---|---|
| Email | `nohagomaa@gmail.com` |
| Password | `test@123` |
| Name | Noha Ali |

Wrong password → `401 invalid_credentials`.

---

## 4. Shared models

### User

```json
{
  "id": "u_noha_ali",
  "full_name": "Noha Ali",
  "email": "nohagomaa@gmail.com",
  "avatar_url": "https://cdn.geomenow.com/avatars/alexandra.jpg",
  "membership": { "tier": "premium", "member_since": "2025-01-12" },
  "locale": "en-US"
}
```

### Property summary (lists)

```json
{
  "id": "p_riverside_apartment",
  "title": "Riverside Apartment",
  "address": "124 Water St, Downtown",
  "lat": 29.582875,
  "lng": 31.087646,
  "distance_m": 210,
  "price": { "amount": 2400, "currency": "USD", "period": "month" },
  "beds": 2,
  "baths": 1,
  "sqft": 860,
  "floor": 14,
  "property_type": "apartment",
  "badges": ["ar_ready", "verified"],
  "ai_match_percent": 92,
  "thumbnail_url": "https://cdn.geomenow.com/properties/riverside/hero.jpg",
  "is_saved": true
}
```

`property_type`: `apartment` | `townhouse` | `villa` | `penthouse` | `studio` | `condo` | `loft`

### Agent

```json
{
  "id": "a_james_hartwell",
  "name": "James Hartwell",
  "avatar_url": "https://cdn.geomenow.com/agents/james.jpg",
  "title": "Senior Listing Agent",
  "rating": 4.9,
  "review_count": 128,
  "verified": true,
  "online": true
}
```

---

## 5. Endpoints

### Auth

| Method | Path | Success fixture | Error fixture |
|---|---|---|---|
| POST | `/auth/login` | `auth/login.success` | `auth/login.error` |
| POST | `/auth/register` | `auth/register.success` | `auth/register.error` |
| POST | `/auth/oauth/apple` | `auth/oauth.apple.success` | `auth/oauth.error` |
| POST | `/auth/oauth/google` | `auth/oauth.google.success` | `auth/oauth.error` |
| POST | `/auth/password/forgot` | `auth/password.forgot.success` | `auth/password.forgot.error` |
| POST | `/auth/password/reset` | `auth/password.reset.success` | — |
| POST | `/auth/token/refresh` | `auth/token.refresh.success` | `auth/token.refresh.error` |
| POST | `/auth/logout` | `auth/logout.success` | `auth/logout.error` |

**POST `/auth/login`**

```json
{ "identifier": "nohagomaa@gmail.com", "password": "test@123" }
```

Response `data`: `{ user, tokens: { access_token, refresh_token, expires_in } }`

**POST `/auth/register`**

```json
{ "name": "Noha Ali", "email": "nohagomaa@gmail.com", "password": "test@123" }
```

Validation: name non-empty, email contains `@`, password length ≥ 6.

---

### Content / onboarding

| Method | Path | Notes |
|---|---|---|
| GET | `/content/onboarding` | 4 onboarding pages |
| GET | `/content/faqs` | Help & support |
| GET | `/content/legal/privacy` | Privacy copy |
| GET | `/content/legal/terms` | Terms copy |

---

### Home & properties

| Method | Path | Notes |
|---|---|---|
| GET | `/home/feed` | Greeting, AR launch card, AI card, preference chips, `active_mode` |
| GET | `/properties/nearby` | Nearby list for Home / map |
| GET | `/properties/search?q=` | Text search; `q=Giza` has page 1 + page 2 |
| GET | `/properties/match-count` | Count for current filters |
| GET | `/properties/{id}` | Full detail. Canonical demo: `p_riverside_apartment` |
| GET | `/properties/{id}/preview` | Compact AR / map preview |
| GET | `/properties/{id}/related` | Related listings |
| GET | `/properties/{id}/nearby-pois` | Parks, cafes, pharmacies |
| GET | `/properties/{id}/viewing-availability` | Calendar slots |
| POST | `/properties/{id}/share-link` | Share URL |

**GET `/home/feed` → `data`**

```json
{
  "greeting": { "time_of_day": "morning", "display_name": "Noha" },
  "gps_status": "active",
  "ar_launch": { "nearby_count": 14, "radius_m": 800, "scan_ready": true },
  "ai_card": { "headline": "...", "badges": ["smart", "live"], "cta": "find_best_area" },
  "preference_chips": [{ "id": "near_work", "label": "Near Work", "matched": true }],
  "active_mode": "rent"
}
```

**GET `/properties/{id}` → `data`** includes price, specs, `verified`, `ar_ready`, amenities, `media.images[]`, `ai.match_percent`, and `agent`.

---

### Me / profile / saved

| Method | Path | Notes |
|---|---|---|
| GET | `/me` | Current user |
| PATCH | `/me` | Update profile fields |
| POST | `/me/avatar` | Avatar upload (mock) |
| GET | `/me/preferences` | Search / ranking preferences |
| PUT | `/me/preferences` | Save preferences |
| GET | `/me/saved-properties` | Paginated saved list |
| PUT | `/me/saved-properties/{propertyId}` | Save |
| DELETE | `/me/saved-properties/{propertyId}` | Unsave |
| GET | `/me/history` | Browse history |
| POST | `/me/history` | Record a view |
| GET | `/me/ar-history` | AR sessions |
| GET | `/notifications` | In-app notifications |

**PUT `/me/preferences`**

```json
{
  "transaction_modes": ["buy", "rent"],
  "budget": { "min": 1500, "max": 4500, "currency": "USD", "period": "month" },
  "preferred_areas": ["Downtown", "Midtown", "JVC"],
  "property_types": ["apartment", "townhouse", "loft"],
  "beds_min": 1,
  "baths_min": 1,
  "interests": ["Family friendly", "Investment"]
}
```

iOS currently persists saved IDs locally via `SavedPropertyStore` while the backend is mocked. The HTTP routes above are the contract the real API must implement.

---

### Search shortcuts

| Method | Path | Notes |
|---|---|---|
| GET | `/searches/recent` | Recent queries |
| GET | `/searches/saved` | Saved searches |
| POST | `/searches/saved` | Save current filters |
| DELETE | `/searches/saved/{searchId}` | Delete saved search |

---

### Messaging & GeoChat AI

| Method | Path | Notes |
|---|---|---|
| GET | `/conversations` | Inbox |
| GET | `/conversations/{id}` | Thread header |
| POST | `/conversations` | Start thread with agent |
| GET | `/conversations/{id}/messages` | Messages (`cursor` for page 2) |
| POST | `/conversations/{id}/messages` | Send text |
| POST | `/conversations/{id}/attachments` | Image / file |
| POST | `/conversations/{id}/read` | Mark read |
| POST | `/ai/geochat/sessions` | Open AI session |
| GET | `/ai/geochat/sessions/{id}/messages` | AI history |
| POST | `/ai/geochat/sessions/{id}/messages` | User prompt |
| POST | `/ai/geochat/sessions/{id}/actions` | Suggested actions |
| GET | `/ai/geochat/summary` | Session summary |
| POST | `/ai/suggestions/viewing-notes` | Schedule-screen AI chips |

**POST `/conversations/{id}/messages`**

```json
{ "type": "text", "text": "I'd like to schedule a viewing." }
```

**POST `/ai/suggestions/viewing-notes`**

```json
{ "property_id": "p_marina_tower", "user_id": "u_noha_ali" }
```

---

### Viewings (schedule)

| Method | Path | Notes |
|---|---|---|
| GET | `/viewings/upcoming` | Profile / home upcoming |
| GET | `/viewings/{id}` | Single booking |
| POST | `/viewings` | Create request |
| POST | `/viewings/{id}/cancel` | Cancel |
| POST | `/viewings/{id}/reschedule` | Change slot |

**POST `/viewings`**

```json
{
  "property_id": "p_riverside_apartment",
  "slot_start": "2026-07-22T10:00:00+04:00",
  "duration_minutes": 45,
  "type": "in_person",
  "note": "Please show parking and amenities."
}
```

`type`: `in_person` | `virtual`  
`status` on create: `requested`

---

### AR & routing

| Method | Path | Notes |
|---|---|---|
| GET | `/ar/readiness` | Device / VPS readiness |
| GET | `/ar/properties` | Overlays within radius |
| GET | `/ar/properties/{id}/eligibility` | In-range vs out-of-range |
| POST | `/ar/sessions` | Start AR session |
| POST | `/ar/vps/scans` | VPS scan result |
| GET | `/routing/estimate` | Walk / drive ETA |
| POST | `/routing/directions` | Turn-by-turn steps |

Default demo eligibility for Marina Tower is **out of range**. Other IDs use the in-range fixture.

**POST `/routing/directions`**

```json
{
  "origin": { "latitude": 29.58, "longitude": 31.09 },
  "destination": { "latitude": 29.582875, "longitude": 31.087646 },
  "mode": "walk"
}
```

Response `data`:

```json
{
  "distance_m": 320,
  "duration_s": 420,
  "polyline": "}_ulF~hvbM??iBuB??",
  "mode": "walk",
  "progress": { "percent_complete": 38 },
  "steps": [
    { "instruction": "Head north on Front St", "distance_m": 90, "maneuver": "straight" }
  ],
  "gps_accuracy_m": 3
}
```

`maneuver`: `straight` | `turn-left` | `turn-right` | `uturn` | `arrive`

---

### Agents, devices, support

| Method | Path | Notes |
|---|---|---|
| GET | `/agents/a_james_hartwell` | Assigned agent |
| POST | `/devices/permissions` | Persist permission flags after setup |
| POST | `/support/tickets` | Help / contact form |

**POST `/devices/permissions`**

```json
{
  "camera": "authorized",
  "location": "when_in_use",
  "notifications": "denied",
  "visual_positioning": "ready",
  "ar_engine": "ready"
}
```

---

## 6. App repository map (swap point)

| Protocol | Mock impl | Primary endpoints |
|---|---|---|
| `AuthRepository` | `MockAuthRepository` | `/auth/*` |
| `HomeRepository` | `MockHomeRepository` | `GET /home/feed` |
| `PropertyRepository` | `MockPropertyRepository` | `/properties/*` |
| `SearchRepository` | `MockSearchRepository` | `GET /properties/search` |
| `UserRepository` | `MockUserRepository` | `/me/*` |
| `MessagingRepository` | `MockMessagingRepository` | `/conversations/*` |
| `AIChatRepository` | `MockAIChatRepository` | `/ai/geochat/*` |
| `ViewingRepository` | `MockViewingRepository` | `/viewings/*` |
| `ArExperienceRepository` | `MockArRepository` | `GET /ar/properties` |
| `DirectionsRepository` | `MockDirectionsRepository` | `POST /routing/directions` |

To switch to the real API:

1. Keep the protocols above unchanged.
2. Add `Remote*Repository` implementations using the shared HTTP client + this contract.
3. Bind them in `AppContainer` (iOS) / the Android DI graph.
4. Point the client at the real `baseUrl`.
5. Do not change ViewModels or SwiftUI / Compose screens.

---

## 7. Fixture file naming

Xcode flattens resource folders. On disk:

```text
content/onboarding.success  →  content__onboarding.success.json
auth/login.error            →  auth__login.error.json
```

The Node server accepts either slash or `__` form.

---

## 8. Status codes used by fixtures

| Code | When |
|---|---|
| 200 | Most GET / PUT / POST success |
| 201 | `POST /viewings` |
| 400 | Validation (`auth/register`, generic error fixtures) |
| 401 | Invalid login / refresh |
| 404 | Missing resource fixtures where present |

Clients should treat any missing `data` + present `error` as failure, regardless of status.
