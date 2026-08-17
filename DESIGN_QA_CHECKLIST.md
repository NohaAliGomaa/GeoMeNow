# GeoMeNow Design QA Checklist (iOS)

**Figma:** [GeoMeNow](https://www.figma.com/design/cZeAhZsZVnd1bXwlxiTfCh/GeoMeNow?node-id=0-1&p=f)  
**Runtime:** bundled `Resources/Mock` (the app does **not** call `MockServer`)  
**Android:** sibling `GeoMeNow3.8/docs/FIGMA_QA_CHECKLIST.md`

Statuses are from **code inspection**, not a signed-off Simulator/device screenshot pass.

| Mark | Meaning |
|------|---------|
| **DONE** | Implemented in code and wired in navigation |
| **NEEDS REVIEW** | Implemented; device / Figma pixel / EN+AR visual pass not verified here |
| **MISSING** | Not built, stub, or claim does not match code |

---

## Screen matrix

| Screen | UI | Figma | Nav | Interaction | Loading | Empty | Error | Perms | Safe area | A11y | Android parity |
|--------|----|-------|-----|-------------|---------|-------|-------|-------|-----------|------|----------------|
| Onboarding 1–4 | DONE | NEEDS REVIEW | DONE | DONE | N/A | N/A | N/A | N/A | NEEDS REVIEW | NEEDS REVIEW | DONE |
| Sign In / Register / Forgot | DONE | NEEDS REVIEW | DONE | DONE | DONE | N/A | DONE | N/A | NEEDS REVIEW | NEEDS REVIEW | DONE |
| Personalize + Camera / Location / VPS / Ready | DONE | NEEDS REVIEW | DONE | DONE | N/A | N/A | NEEDS REVIEW | DONE | NEEDS REVIEW | NEEDS REVIEW | DONE (4-step first-run) |
| Home | DONE | NEEDS REVIEW | DONE | NEEDS REVIEW | MISSING | NEEDS REVIEW | MISSING | N/A | NEEDS REVIEW | NEEDS REVIEW | NEEDS REVIEW |
| Explore / Search | DONE | NEEDS REVIEW | DONE | DONE | DONE | DONE | DONE | N/A | NEEDS REVIEW | NEEDS REVIEW | DONE |
| Saved | DONE | NEEDS REVIEW | DONE | DONE | DONE | DONE | NEEDS REVIEW | N/A | NEEDS REVIEW | NEEDS REVIEW | DONE |
| Property Details | DONE | NEEDS REVIEW | DONE | NEEDS REVIEW | DONE | N/A | DONE | N/A | NEEDS REVIEW | NEEDS REVIEW | NEEDS REVIEW |
| AR tab | NEEDS REVIEW | NEEDS REVIEW | DONE | NEEDS REVIEW | NEEDS REVIEW | NEEDS REVIEW | NEEDS REVIEW | DONE | NEEDS REVIEW | NEEDS REVIEW | NEEDS REVIEW (Android has richer ARCore HUD) |
| Map navigation | DONE | NEEDS REVIEW | DONE | DONE | NEEDS REVIEW | N/A | NEEDS REVIEW | NEEDS REVIEW | NEEDS REVIEW | NEEDS REVIEW | NEEDS REVIEW (MapKit vs Google Maps) |
| Schedule | DONE | NEEDS REVIEW | DONE | NEEDS REVIEW | DONE | N/A | DONE | N/A | NEEDS REVIEW | NEEDS REVIEW | NEEDS REVIEW (one scroll vs 3 steps) |
| Messages + GeoChat | DONE | NEEDS REVIEW | DONE | DONE | DONE | DONE | DONE | N/A | NEEDS REVIEW | NEEDS REVIEW | DONE |
| Profile | DONE | NEEDS REVIEW | DONE | NEEDS REVIEW | NEEDS REVIEW | N/A | NEEDS REVIEW | NEEDS REVIEW | NEEDS REVIEW | NEEDS REVIEW | NEEDS REVIEW |
| Profile Help / Privacy / Contact | MISSING | MISSING | MISSING | MISSING | MISSING | MISSING | MISSING | N/A | N/A | N/A | MISSING |
| AR History (live API) | MISSING | MISSING | NEEDS REVIEW | MISSING | MISSING | MISSING | MISSING | N/A | N/A | N/A | NEEDS REVIEW (Android loads `GET /me/ar-history`) |
| AR Not Available sheet as default | MISSING | MISSING | MISSING | MISSING | N/A | N/A | N/A | N/A | N/A | N/A | NEEDS REVIEW (Android has dialog route) |

---

## 0. Global design system

| Check | Status | Notes |
|---|---|---|
| Teal / neutral / AI-purple tokens | DONE | `GeoMeNowTheme` |
| Shared buttons, chips, cards, search, top bars | DONE | `GeoComponents` |
| Light theme | DONE | No dark-mode Figma frames |
| Safe areas / home indicator | NEEDS REVIEW | Used in layout; no device pass |
| Bottom tab bar + center AR FAB | DONE | |
| English + Arabic + RTL | DONE | Profile → Language |
| Dynamic Type | NEEDS REVIEW | System fonts (Inter files not in repo) |
| VoiceOver | NEEDS REVIEW | Shared buttons labeled |
| Loading / empty / error | NEEDS REVIEW | Search/Saved/Messages/Details yes; Home error UI **MISSING**; `?scenario=` is MockServer-only |
| Session persists until logout | DONE | `GeoMeNowSession` |

---

## 1–5. Onboarding, auth, setup, Home, Explore

Onboarding pages, demo login `nohagomaa@gmail.com` / `test@123`, mock OAuth, Camera → Location → VPS → Ready first-run, Home cards, Explore search/filters/empty: **DONE** in code, **NEEDS REVIEW** for pixel match.

Corrections vs older checklist:

- First-run is **not** four distinct Camera **and** GPS **and** Location **and** VPS permission pages. GPS and Location are the same Location step (`GPSAccessRoute` wraps `LocationAccessRoute`).
- Profile deep-links **Camera + Location only**.
- Home category chips are visual; `categoryIndex` is unused.
- Home does not render `isLoading` / `error` from the ViewModel.

---

## 6. Property details

| Check | Status |
|---|---|
| Hero, badges, specs, AI, amenities | DONE |
| Save / share sheet | DONE (share URL is local `geomenow.app`, not `POST /share-link`) |
| Start AR / Navigate / Schedule | DONE (AR opens HUD placeholder) |
| Agent Message | NEEDS REVIEW — always `agentChat("c_lumina")` |
| Full 12-image / 3D gallery | MISSING |

---

## 7. AR screen

| Check | Status |
|---|---|
| Simulator photo fallback / no ARView crash | DONE |
| Device ARKit world tracking | NEEDS REVIEW |
| GPS card / radar / arrow HUD | NEEDS REVIEW — mock coordinates; dummy radar dots if overlays empty |
| Details + Navigate from AR **tab** | NEEDS REVIEW — hardcodes `p_riverside_apartment` |
| Figma “AR Not Available Yet” as default | MISSING — eligibility fixture unused |

`CMMotionManager` is not in the project.

---

## 8. Map / navigation

| Check | Status |
|---|---|
| Destination bar, teal route, stats, Start Navigation | DONE |
| Live user GPS on the map | MISSING — pin uses `29.58, 31.09` |
| Recalculating / arrived | MISSING |
| Google-Maps-identical chrome | MISSING (Apple MapKit) |

---

## 9. Schedule

| Check | Status |
|---|---|
| Date, slots, duration, type, note, confirm overlay | DONE |
| Three separate Figma frames | NEEDS REVIEW — combined into one scroll |
| View in Messages | NEEDS REVIEW — both CTAs call `onFinish` → root, not Messages |

---

## 10. Saved

Search, count, cards, empty, persist, Explore in AR / Navigate: **DONE**. Explore-More AR still opens the HUD placeholder.

---

## 11. Messages & AI

Inbox, GeoChat, send: **DONE** (canned replies; conversation fetch is fixture-based). Attachment/scheduling cards: **NEEDS REVIEW**.

---

## 12. Profile

| Check | Status |
|---|---|
| Header, Premium / Since, language, logout | DONE |
| Preferences summary + editor | NEEDS REVIEW — setup wizard does not always call `savePreferences` |
| Saved Properties | DONE |
| AR History | MISSING as live data (hardcoded 3 titles) |
| Camera / GPS / Location / VPS rows | MISSING as four rows — Camera + Location only |
| Privacy / Help / Contact | MISSING — empty actions |

---

## Still open

1. Pixel pass on iPhone vs Figma (EN + AR).  
2. Physical-device ARKit + permission dance.  
3. Full gallery / 3D tour.  
4. Wire eligibility / out-of-range sheet.  
5. Wire Message → `POST /conversations`.  
6. Home loading/error UI.  
7. Optional Inter fonts if brand type is required.
