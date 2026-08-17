# GeoMeNow iOS – latest implementation

> Historical working notes. Canonical setup: `IOS_DELIVERY_NOTES.md`. Architecture: `MOCK_API_AND_ARCHITECTURE.md`. QA: `DESIGN_QA_CHECKLIST.md`.

## Requested changes
- Onboarding is shown only on the first app launch using `@AppStorage("geomenow.has_completed_onboarding")`.
- Onboarding `Next` button content is centered to match Figma.
- Home, Explore, and Messages were redesigned around the supplied Figma references.
- Home includes the AR card, AI card, nearby map, continue-exploring cards, and nearby property cards.
- Explore includes location header, recent/saved search chips, filters, property result cards, AR and Navigate actions.
- Messages includes the teal Figma-style header, search, GeoChat card, conversation cards, upcoming viewings and quick actions.
- Mock map/user coordinate is fixed to latitude `29.58`, longitude `31.09`.
- Property mock coordinates were shifted to the same map area so the fixture-backed property pins are visible around the requested test location.
- Login now reads `auth__login.success.json` through the mock layer and has a resilient fallback for Xcode resource-index refresh issues. Credentials remain `nohagomaa@gmail.com` / `test@123` from the mock fixture.
- Authentication is session-scoped; onboarding alone persists between launches.

## Mock architecture
View -> ViewModel -> Repository -> MockDataSource -> MockNetworkLayer -> JSON fixture

All 161 JSON fixtures remain under `Resources/Mock` with unique flattened names to avoid Xcode duplicate-resource collisions.


## GeoMeNow 3.1 Fixes
- Property detail decoder now supports the Android mock `media.images` object shape.
- Search supports query + property type + price + beds/baths + AR-ready filters.
- Navigation is centered around the required mock location (29.58, 31.09) and draws a focused route line to the selected property.
- Messages load from `conversations/messages.success.page1.json` and send through the mock POST fixture.
- GeoChat loads from `ai/geochat.messages.get.success.json` and sends through the mock POST fixture with deterministic assistant replies.
- English/Arabic language selection is persisted and applied to locale + RTL/LTR layout from the profile and login screens.
- Sign out is wired to the session.
