# GeoMeNow iOS — delivery notes

**Product name:** GeoMeNow  
**Xcode project:** `GeoARLearning.xcodeproj`  
**Target / product:** `GeoARLearning` → `GeoMeNow.app`  
**Bundle id:** `IT-Corner.GeoARLearning`  
**This file is the iOS setup / submission entry.** There is no separate root README on purpose.

Android sibling: `GeoMeNow3.8`.

---

## Documentation map (canonical)

| Need | File |
|------|------|
| Setup, build, credentials, known limits (this file) | **`IOS_DELIVERY_NOTES.md`** |
| Architecture + mock → real API | **`MOCK_API_AND_ARCHITECTURE.md`** |
| Endpoint contract, envelopes, credentials | **`docs/MOCK_API.md`** |
| Node sidecar + OpenAPI + Postman | `MockServer/` |
| Figma vs implemented screens | `DESIGN_QA_CHECKLIST.md` |
| Auth / search / schedule parity notes | `ANDROID_PARITY_IMPLEMENTED.md` |
| Older implementation log | `GeoARLearning/IMPLEMENTATION_NOTES.md` (historical) |
| Folder-restructure notes | `GeoARLearning/README_RESTRUCTURE.md` (historical) |

---

## Requirements

- macOS with Xcode (iOS 17+ Simulator or a physical iPhone)
- Camera + location for the permission / AR device pass
- Node.js only if you want the optional `MockServer` for Postman

---

## How to build and run

1. Open `GeoARLearning.xcodeproj`.
2. Select the **GeoARLearning** scheme and an **iPhone Simulator** (or a device).
3. Build and run. Display name is **GeoMeNow**.

The project uses an Xcode file-system-synchronized group: Swift files under `GeoARLearning/` join the app target automatically.

**Do not select My Mac / visionOS for the product demo.** `SUPPORTED_PLATFORMS` still lists `macosx` and `xros`; ARKit UI is compiled out there (`#if os(iOS)` / `canImport(ARKit)`).

Unit tests: `GeoARLearningTests/` (session, repositories, view models, formatters, filters).

---

## Mock API (what the app actually uses)

Runtime data is **bundled JSON only**:

```
SwiftUI → ViewModel → Repository protocol
  → Mock*Repository → MockDataSource → MockNetworkLayer
  → GeoARLearning/Resources/Mock/*.json
```

Bindings live in `GeoARLearning/Core/DI/AppContainer.swift`.

### Optional Node server (Postman / contract only)

```bash
cd MockServer
npm start
```

Default: `http://localhost:8080`  
`?scenario=error|empty|success` · `?delay=1000` · `PORT` / `MOCK_DELAY_MS`

The running iOS app does **not** call this server.

### Demo credentials

| Field | Value |
|-------|--------|
| Email | `nohagomaa@gmail.com` |
| Name (also accepted) | `Noha Ali` |
| Password | `test@123` |

Register accepts any name + email-with-`@` + password length ≥ 6 (local validation). Apple/Google use mock OAuth fixtures.

---

## Session and saved properties

- `GeoMeNowSession` persists onboarding, auth, setup/permissions flags, language, and the current user (UserDefaults).
- Logout keeps onboarding complete and does **not** clear setup/permissions flags.
- Saved IDs persist in `UserDefaultsSavedPropertyStore` so an empty list stays empty after relaunch.

---

## Localization

- `GeoARLearning/en.lproj/Localizable.strings`
- `GeoARLearning/ar.lproj/Localizable.strings`
- `L10n` helper; Profile → Language switches EN/AR and RTL

---

## Features verified in code

| Area | Status |
|------|--------|
| Onboarding, sign in, register, forgot password | Implemented |
| Personalize + Camera / Location / VPS / Ready | Implemented (first-run is 4 steps; Profile only deep-links Camera + Location) |
| Home, Explore, Saved, Details, Messages, GeoChat | Implemented |
| Save / unsave (local store + mock fixtures) | Implemented |
| Schedule viewing (single scroll + overlay, not 3 stacked screens) | Implemented |
| Map navigation (MapKit + fixture directions) | Implemented (user pin uses mock coordinate `29.58, 31.09`) |
| AR tab | Placeholder HUD; live `ARView` on supported devices; eligibility fixture **not** wired |
| Profile Help / Privacy / Contact | Rows present, actions empty |
| AR History | Hardcoded stub, not `GET /me/ar-history` |

`CMMotionManager` is **not used**. Location/heading come from `CLLocationManager` (coordinates are overwritten with the mock origin for the demo map).

---

## How to switch Mock API → real API

See `MOCK_API_AND_ARCHITECTURE.md`. Short version: implement `Remote*Repository` for the protocols in `Domain/Repository/Repositories.swift`, rebind in `AppContainer`, add a URLSession/client with Bearer tokens. Do not change SwiftUI screens.

---

## Known limitations

- No device visual Figma sign-off in this environment (`xcodebuild` was not available here).
- AR tab is a HUD placeholder, not VPS property overlays. Docs that said “out-of-range by default” are outdated — that fixture is unused by the AR screen.
- Home ViewModel has loading/error fields the Home UI does not show.
- Property Details “Message” always opens `c_lumina`.
- Schedule “View in Messages” finishes to root, not the Messages tab.
- Inter font files are not in the repo (system fonts).
