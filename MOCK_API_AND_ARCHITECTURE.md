# GeoMeNow iOS – Mock API & Architecture

## Architecture

```text
SwiftUI View
  -> ViewModel (@MainActor)
  -> Domain Use Case / Repository protocol
  -> Mock Repository
  -> MockDataSource
  -> MockNetworkLayer
  -> JSON fixture
```

The mock layer is intentionally isolated behind repository protocols so the real backend can replace it without changing presentation code.

## Mock data

Application fixtures live in:

`GeoARLearning/Resources/Mock/`

They follow the Android fixture naming convention. Because Xcode resource bundles flatten copied files, path separators are represented as `__` (for example `auth__login.success.json`).

The current project contains the Android-compatible fixture set and `MockFixtureCatalog.swift`.

## Local mock server

A dependency-free Node.js mock server is included in `MockServer/`.

```bash
cd MockServer
npm start
```

No npm dependencies are required.

Environment variables:

```bash
PORT=8080
MOCK_DELAY_MS=250
```

Scenario testing is supported on every mapped route where a corresponding fixture exists:

```text
?scenario=success
?scenario=empty
?scenario=error
?delay=1000
```

Example:

```text
http://localhost:8080/home/feed?delay=800
http://localhost:8080/properties/search?scenario=empty
http://localhost:8080/auth/login?scenario=error
```

The full route mapping is in `MockServer/routes.json`. The handoff contract is in:

- `docs/MOCK_API.md` — endpoints, envelopes, sample payloads
- `MockServer/openapi.yaml` — OpenAPI 3
- `MockServer/GeoMeNow.postman_collection.json` — Postman collection
- `DESIGN_QA_CHECKLIST.md` — Figma vs implemented screens

**Runtime note:** the iOS app never calls `localhost:8080`. `AppContainer` always constructs `Mock*Repository` + `MockDataSource`. Use the Node server only for Postman / backend alignment.

## Switching to the real backend

There is no HTTP client in the app target today.

1. Keep the existing `Domain/Repository` protocols (`GeoARLearning/Domain/Repository/Repositories.swift`).
2. Implement a `Remote*Repository` for each protocol (URLSession or similar) against `docs/MOCK_API.md`.
3. Replace the bindings in `GeoARLearning/Core/DI/AppContainer.swift` (today every repository is `Mock*`).
4. Keep the ViewModels and SwiftUI screens unchanged.
5. Configure the real API base URL on that client (documented production host: `https://api.geomenow.com/v1`). Send `Authorization: Bearer` from login/register.
6. Saved IDs today persist in `SavedPropertyStore`. A real `UserRepository` should use `PUT/DELETE /me/saved-properties/{id}` and can drop the UserDefaults store.

## Localization

English and Arabic resources are under:

- `en.lproj/Localizable.strings`
- `ar.lproj/Localizable.strings`

SwiftUI literal UI strings are backed by `Localizable.strings`; the project includes aliases for legacy hard-coded UI copy so existing views localize without changing their visual structure. Arabic uses the normal iOS right-to-left layout behavior.

## Location test coordinate

The default mock map location is:

- Latitude: `29.58`
- Longitude: `31.09`

## Design / accessibility

The project keeps the Figma light-theme visual system and adds accessibility labels to shared controls. Dynamic type is supported by using SwiftUI text styles where practical. Camera and location permission state comes from the actual iOS permission APIs while the mock API records the permission update.

## Build note

The project uses Xcode's file-system-synchronized group. New Swift files placed inside `GeoARLearning/` are automatically part of the application target. This avoids the previous missing `ContinuePropertyCard` target-membership issue.

## Saved properties while the backend is mocked

Saved state is persisted locally through:

```text
UserRepository
  -> MockUserRepository
  -> MockDataSource
  -> SavedPropertyStore
  -> UserDefaultsSavedPropertyStore
```

`SavedPropertyStore` is a small replaceable abstraction. The current UserDefaults implementation is intentionally dependency-free and persists an explicit initialized flag so an intentionally empty saved list is not replaced by the fixture defaults on the next launch. A Core Data implementation or server-backed store can later implement the same protocol.

The property detail and search screens optimistically update the saved state and roll back if the repository call fails. The Profile → Saved Properties screen reads from the same repository, so add/remove behavior is consistent across the app.

## AR eligibility demo state

`MockFixtureCatalog` still maps `GET /ar/properties/p_marina_tower/eligibility` to:

`GeoARLearning/Resources/Mock/ar__eligibility.success.out_of_range.json`

**The AR tab does not load that fixture.** `ArExperienceRepository` only exposes overlay fetch. The default AR UI is the HUD placeholder (`ArDiscoveryScreen` / photo fallback on Simulator). The Figma “AR Not Available Yet” sheet is **not** the default tab.

Physical-device `ARView` is compiled only when `ARKit` is available and `controller.isSupported` is true. `CMMotionManager` is unused.
