# GeoMeNow iOS — Android-parity restructure

> Historical folder-restructure note. Canonical setup: `IOS_DELIVERY_NOTES.md`.

This project uses the supplied `GeoARLearning` Xcode project as the base and restructures its source tree to mirror the Android GeoMeNow project responsibilities.

## Android → iOS mapping

- `domain/model` → `Domain/Model`
- `domain/geomenow/repository` → `Domain/Repository`
- `domain/usecase` → `Domain/UseCase` (the iOS repositories expose the same responsibilities)
- `data/geomenow/datasource` → `Data/Mock`
- `data/geomenow/repository` → `Data/Repository`
- `data/geomenow/remote` → `Data/Network`
- `data/session` → `Core/Session`
- `designsystem/theme` → `DesignSystem/Theme`
- `designsystem/component` → `DesignSystem/Components`
- `navigation/*` → `Navigation`
- `presentation/*` → `Presentation/*`
- `geoar-core/*` → `Core/AR` + `Core/Location`

## Screen parity

The SwiftUI presentation tree contains counterparts for:
Onboarding, Sign In, Create Account, Forgot Password, Setup/permissions, Home, Explore/Search,
Property Details, AR Discovery, Property AR, Property Navigation, Messages, Agent Chat, AI Chat,
Profile, Profile Edit, Saved Properties, AR History, and the 3-step Schedule Viewing flow.

## Mock data

All 161 JSON fixtures from Android `app/src/main/assets/mock` are copied into:
`GeoARLearning/Resources/Mock`.

`MockNetworkLayer` / `MockDataSource` keep endpoint-to-fixture behavior isolated from repositories and views.

## AR

The AR layer uses ARKit/RealityKit. The navigation marker is a camera-facing SwiftUI shape so it remains
visually readable instead of becoming an edge-on 3D strip. Its silhouette is intentionally based on the
GeoLearner reference marker.

## Validation

All Swift sources pass `swiftc -parse` syntax validation in the build environment. A final Xcode device/simulator
build should still be performed on macOS/Xcode because this environment does not contain Apple's SDKs.


## Latest fixes
- Fixed `ContinuePropertyCard` compile error by using `PropertySummary` and an optional action closure; renamed the file with consistent Swift casing.
- Added English/Arabic localization aliases for the existing SwiftUI UI copy and localized shared component string parameters.
- Added robust mock fixture resolution for preferences, error/empty scenarios, and resource-bundle flattening.
- Added a dependency-free local Mock API server and OpenAPI contract under `../MockServer`.
