# Android parity implemented in iOS

This build aligns the iOS property/search/auth/scheduling flows with the GeoMeNow Android 3.8 reference project.

## Auth
- Email/password login validates `auth/login.success.json` mock credentials.
- Apple/Google buttons use the corresponding mock OAuth fixtures.
- Loading/error state is shown and successful authentication updates the shared session.

Demo email: `nohagomaa@gmail.com`
Demo password: `test@123`

## Explore / Search
- Query searches title, address, property type and badges.
- Type, max price, minimum beds/baths and AR-ready filters are applied.
- Sort toggles price ascending.
- Empty/error states and retry are handled.
- Save/unsave calls the mock saved-property endpoints and updates optimistically with rollback on failure.

## Property details
- Detail data is decoded from `properties/detail.success.json`.
- Save button uses PUT/DELETE mock endpoints and persists within the shared mock session.
- Share button opens the native iOS share sheet with the Android-equivalent property text/link.
- Back, AR, navigation and schedule actions are wired.

## Scheduling
- Three-step schedule flow mirrors the Android flow.
- Date, time, duration, viewing type and note are retained across steps using the shared `ScheduleDraftStore`.
- Confirmation calls `POST /viewings` through `viewings/create.success.json` and displays a confirmation state.

## Mock state
The same `AppContainer` owns the mock data source, so save state and scheduling state are shared across screens during the app session.

## Remaining Android / iOS differences (honest)

| Topic | Android | iOS |
|-------|---------|-----|
| Runtime mock | In-app `MockApiService` + `assets/mock/` | In-app `MockNetworkLayer` + `Resources/Mock/` |
| HTTP MockServer | Not used | Present under `MockServer/`, **not called by the app** |
| Maps | Google Maps + ORS/OSRM geometry | MapKit + fixture / synthetic polyline |
| User location on nav | Fused location when permitted | Forced demo coordinate `29.58, 31.09` |
| AR | ARCore Geospatial HUD + property sheet | ARKit `ARView` when supported; otherwise photo HUD. Eligibility unused |
| Schedule | Three nav steps + confirmation dialog | One scroll + overlay |
| Profile AR History | `GET /me/ar-history` | Hardcoded stub |
| Profile permissions | Camera / Location / VPS / AR Ready in setup | Same first-run; Profile only Camera + Location |
| Saved persistence | `MockCredentialStore` SharedPreferences | `UserDefaultsSavedPropertyStore` |
| Register | Persists mock account in credential store | Session sign-in only; demo login still the fixture user |
| Logout | Clears mock session + credential overlay | Keeps onboarding; does not reset setup/permissions |
| applicationId / bundle | `com.noha.geoarlearning` | `IT-Corner.GeoARLearning` |

Same demo login (`nohagomaa@gmail.com` / `Noha Ali` / `test@123`) and the same property / conversation IDs (`p_riverside_apartment`, `c_lumina`, …).
