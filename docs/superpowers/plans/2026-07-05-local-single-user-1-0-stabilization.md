# Local Single-User 1.0 Stabilization Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship a stable 1.0 local-first household inventory app that supports local registration/login/logout, hides Explore and Family from the current product, keeps the core loop fully usable without a self-hosted backend, and preserves AI import as an optional external-service-powered enhancement.

**Architecture:** This release is a product-surface contraction, not a backend rewrite. Keep the existing Riverpod + GoRouter + Hive + SharedPreferences structure, preserve dormant upgrade-path code where safe, and make the current runtime explicitly single-user by removing Family and Explore from the active UI, routes, and foreground dependency chain while keeping local auth/session, inventory, shopping, statistics, notifications, and theme working.

**Tech Stack:** Flutter, Riverpod, GoRouter, Hive, SharedPreferences, flutter_local_notifications, DashScope/Qwen VL, flutter_test

---

## Scope and product definition

### Included in 1.0
- Local registration with **phone number + username + password**
- Local login with **phone number or username + password**
- Logout and subsequent re-login
- Local session restore after app restart
- Home / Inventory / Shopping / Profile as the only bottom-nav destinations
- Manual item add/edit/import review/inventory/detail/shopping/statistics/profile flows
- Theme selection and persistence
- Local notifications and safe notification-tap routing
- AI image import kept as an optional capability that depends on external AI service availability

### Explicitly excluded from 1.0 foreground product surface
- Realtime verification code login/register/reset flows
- Explore tab and Explore route exposure
- Family UI, family invitation/share flows, family route exposure, and foreground family runtime dependency
- Any requirement for a self-hosted backend or cloud sync in the core user journey

### Product truth statement for docs and release notes
> The 1.0 release is a **single-user local-first household inventory app**. Core registration, login, inventory, shopping, statistics, notifications, and settings work locally on-device. AI image import remains available but depends on an external AI service and is not part of the offline/local-only guarantee.

---

## File map before implementation

### Expected code paths to modify
- `lib/features/auth/screens/login_screen.dart`
- `lib/data/providers/auth_providers.dart`
- `lib/data/repositories/auth_repository.dart`
- `lib/data/providers/session_providers.dart`
- `lib/app.dart`
- `lib/widgets/bottom_nav.dart`
- `lib/features/profile/screens/profile_screen.dart`
- `lib/core/constants/app_constants.dart`
- `README.md`
- `docs/overview/project-overview.md`
- `docs/overview/development-status.md`
- `docs/architecture/current-architecture.md`
- `docs/architecture/data-model-and-storage.md`
- `docs/product/feature-scope.md`
- `docs/product/supported-platforms-and-limitations.md`

### Existing tests to update or extend
- `test/widget_test.dart`
- `test/navigation_shell_regression_test.dart`
- `test/theme_provider_test.dart`
- `test/notification_service_test.dart`

### Recommended new tests
- `test/auth_repository_local_auth_test.dart`
- `test/profile_single_user_regression_test.dart`
- `test/session_providers_single_user_test.dart`

---

## Task 1: Freeze 1.0 auth behavior as local register/login/logout/session-restore

**Files:**
- Modify: `lib/features/auth/screens/login_screen.dart`
- Modify: `lib/data/providers/auth_providers.dart`
- Modify: `lib/data/repositories/auth_repository.dart`
- Test: `test/widget_test.dart`
- Test: `test/auth_repository_local_auth_test.dart`

- [ ] **Step 1: Document the target auth behavior at the top of the working notes / task branch**

Definition to enforce:
- Register remains available
- Verification-code-based register/login/reset is removed from the 1.0 UI
- Login accepts phone number or username plus password
- Logout remains available
- Session restore remains available

- [ ] **Step 2: Write repository-level failing tests for local auth**

Create `test/auth_repository_local_auth_test.dart` covering:
- register local account with phone + username + password
- login using phone + password
- login using username + password
- logout clears active session
- restoreSession returns active session after persisted login
- verification-code-only UI is not required for account creation

Run:
```bash
flutter test test/auth_repository_local_auth_test.dart
```
Expected before implementation: at least one failing test that proves missing/incorrect local-register behavior.

- [ ] **Step 3: Add or finalize explicit local registration API in `AuthRepository`**

Implementation target:
- keep existing password hash storage
- add or stabilize a direct local registration path that does not depend on sending/validating realtime verification codes
- reject duplicate phone number and duplicate username
- normalize phone and username consistently with login lookup
- persist registered user into current local user store
- optionally sign the user in immediately after successful registration, as long as behavior is documented and tested

- [ ] **Step 4: Surface local registration through `AuthNotifier` without deleting dormant OTP methods**

Implementation target in `auth_providers.dart`:
- add a notifier method dedicated to local registration (for example `registerLocally(...)`)
- keep OTP-related methods in code only if they are no longer used by the 1.0 UI and do not interfere with state transitions
- ensure auth state transitions remain stable on success/failure/logout

- [ ] **Step 5: Simplify `LoginScreen` to the 1.0 auth surface**

UI target:
- visible modes: password login + local registration
- hidden modes from 1.0 foreground UI: phone-code login, phone-code registration, reset-password-by-code
- keep copy aligned with “local account” semantics rather than SMS semantics
- keep debug-code display strategy only if dormant OTP methods remain reachable in tests/internal flows; otherwise remove from current screen path

Required UX behaviors:
- user can switch between “登录 / 注册” (or corresponding EN copy)
- registration fields include phone, username, password
- login fields include login identifier, password
- success path reaches main app
- failure path stays local and readable, no fake “SMS sent” language

- [ ] **Step 6: Run the auth-focused test slice**

Run:
```bash
flutter test test/auth_repository_local_auth_test.dart test/widget_test.dart
```
Expected after implementation: all auth-related assertions pass.

- [ ] **Step 7: Commit checkpoint**

Suggested commit message:
```bash
git commit -m "feat: switch 1.0 auth to local register and password login"
```

---

## Task 2: Remove Explore from the active shell, routes, and tests

**Files:**
- Modify: `lib/widgets/bottom_nav.dart`
- Modify: `lib/app.dart`
- Modify: `lib/core/constants/app_constants.dart`
- Test: `test/navigation_shell_regression_test.dart`
- Test: `test/widget_test.dart`

- [ ] **Step 1: Write/update failing navigation tests for a four-tab shell**

Coverage target:
- bottom navigation exposes only Home / Inventory / Shopping / Profile
- Explore label/icon is absent
- shell tab routing still works after index remap

Run:
```bash
flutter test test/navigation_shell_regression_test.dart
```
Expected before implementation: current test coverage does not enforce the four-tab product surface.

- [ ] **Step 2: Update `AppBottomNav` to a four-destination layout**

Implementation target:
- remove Explore nav item from visible UI
- remap tap indexes to:
  - 0 -> `/`
  - 1 -> `/inventory`
  - 2 -> `/shopping`
  - 3 -> `/profile`
- keep spacing/readability stable in light and dark themes

- [ ] **Step 3: Remove Explore from active router registration in `app.dart`**

Implementation target:
- remove `AppRoutes.explore` from the ShellRoute route list for 1.0
- update `_MainShell._currentIndex` mapping to the new four-tab shape
- leave Explore code on disk if not otherwise harmful, but make it unreachable from the current runtime

- [ ] **Step 4: Decide route-constant policy and apply consistently**

Recommended policy:
- keep `AppRoutes.explore` constant only if dormant code still imports it and removing it would create noise disproportionate to the value
- if kept, document that it is not part of the 1.0 route graph
- if removed, update all compile references in the same change

- [ ] **Step 5: Re-run navigation tests**

Run:
```bash
flutter test test/navigation_shell_regression_test.dart test/widget_test.dart
```
Expected after implementation: Explore is absent and shell navigation remains stable.

- [ ] **Step 6: Commit checkpoint**

Suggested commit message:
```bash
git commit -m "feat: remove explore from 1.0 navigation"
```

---

## Task 3: Remove Family from the active runtime, not only from the UI

**Files:**
- Modify: `lib/features/profile/screens/profile_screen.dart`
- Modify: `lib/data/providers/session_providers.dart`
- Modify: `lib/app.dart`
- Optional modify: any foreground screen still directly watching family providers after grep confirmation
- Test: `test/profile_single_user_regression_test.dart`
- Test: `test/session_providers_single_user_test.dart`
- Test: `test/widget_test.dart`

- [ ] **Step 1: Inventory all foreground Family dependencies before changing behavior**

Run:
```bash
Get-ChildItem -Path lib -Recurse -Filter *.dart | Select-String -Pattern 'currentFamilyProvider|familyMembersProvider|memberNameByIdProvider|FamilyScreen|/family|familyRepositoryProvider'
```
Expected output: exact list of screens/providers still tied to Family in the active foreground runtime.

- [ ] **Step 2: Write failing tests for single-user profile/runtime behavior**

Coverage target:
- Profile renders without family name/member count/invite affordances
- `/family` route is not reachable in the 1.0 app router
- session/user-derived providers still return safe values for the current user without requiring family UI participation

Run:
```bash
flutter test test/profile_single_user_regression_test.dart test/session_providers_single_user_test.dart
```
Expected before implementation: tests fail or do not yet exist, proving this runtime behavior is not locked.

- [ ] **Step 3: Strip family presentation from `ProfileScreen`**

Implementation target:
- remove family summary chips, family member count, family invitation/entry actions, and family-oriented copy from Profile
- keep personal account/settings/storage preset/theme/logout behaviors intact
- ensure the screen no longer needs `currentFamilyProvider` or `familyMembersProvider` just to render

- [ ] **Step 4: Make session providers safe for single-user 1.0 runtime**

Implementation target in `session_providers.dart`:
- keep current-user providers authoritative for foreground runtime
- ensure `currentUserIdProvider`, `currentUserNameProvider`, `currentUserPhoneProvider`, `currentUserAvatarProvider`, and `currentUserNeedsProfileSetupProvider` work without family UI dependencies
- if `memberNameByIdProvider` must remain for item-detail history rendering, provide a safe current-user-first fallback rather than requiring live family participation
- reduce or isolate family repository reads so foreground 1.0 screens do not depend on family state to start or render

- [ ] **Step 5: Remove `/family` from the active router graph**

Implementation target:
- remove the explicit Family route from `lib/app.dart`
- remove imports that become unused
- keep `FamilyScreen` code on disk if you want to preserve it for future versions, but make it unreachable from 1.0 runtime

- [ ] **Step 6: Re-run the single-user regression slice**

Run:
```bash
flutter test test/profile_single_user_regression_test.dart test/session_providers_single_user_test.dart test/widget_test.dart
```
Expected after implementation: family is absent from 1.0 runtime behavior and no foreground screen crashes because family UI is gone.

- [ ] **Step 7: Commit checkpoint**

Suggested commit message:
```bash
git commit -m "feat: decouple family from 1.0 foreground runtime"
```

---

## Task 4: Align single-user semantics across active item/session flows

**Files:**
- Modify: `lib/data/providers/session_providers.dart`
- Modify: `lib/data/repositories/item_repository.dart` (only if needed after code audit)
- Modify: `lib/features/add_item/screens/add_item_screen.dart` (only if needed after code audit)
- Modify: `lib/features/item_detail/screens/item_detail_screen.dart` (only if needed after code audit)
- Modify: `lib/features/shopping/screens/shopping_screen.dart` (only if needed after code audit)
- Test: `test/widget_test.dart`
- Test: `test/session_providers_single_user_test.dart`

- [ ] **Step 1: Audit active use of `familyId`, `ownerId`, and `addedBy` in the current product surface**

Run:
```bash
Get-ChildItem -Path lib -Recurse -Filter *.dart | Select-String -Pattern 'familyId|ownerId|addedBy'
```
Expected output: exact locations where single-user-safe defaults or fallbacks must be preserved.

- [ ] **Step 2: Decide the 1.0 runtime rule and document it in code comments where necessary**

Recommended runtime rule:
- current authenticated user is the sole active owner in 1.0
- `addedBy` continues to use current user id
- `familyId` may remain in persisted models for compatibility, but active 1.0 UI must not require the Family feature surface to interpret it

- [ ] **Step 3: Patch only the necessary foreground paths**

Implementation target:
- avoid broad data-model rewrites
- add minimal fallbacks so add/edit/detail/shopping/statistics flows remain stable for a single local user
- keep compatibility with existing stored records where `familyId` already exists

- [ ] **Step 4: Run focused regression tests**

Run:
```bash
flutter test test/widget_test.dart test/session_providers_single_user_test.dart
```
Expected after implementation: active single-user flows still render and use safe ownership defaults.

- [ ] **Step 5: Commit checkpoint**

Suggested commit message:
```bash
git commit -m "refactor: stabilize single-user runtime semantics"
```

---

## Task 5: Preserve AI import but define it as optional external-service behavior

**Files:**
- Review: `lib/core/services/glm_vision_service.dart`
- Review: `lib/features/add_item/screens/add_item_screen.dart`
- Review: `lib/features/add_item/screens/batch_review_screen.dart`
- Modify: docs listed in Task 6
- Test: existing widget coverage only if copy/UI changes require it

- [ ] **Step 1: Confirm AI stays in the product, but outside the local-only guarantee**

Decision to encode:
- do not remove AI import entry in this phase
- do not describe AI as pure local/offline capability
- ensure manual add/edit remains a complete fallback when AI is unavailable

- [ ] **Step 2: Verify current failure handling around AI-assisted import**

Run targeted manual/code audit:
- confirm add-item screen still supports manual creation without AI
- confirm AI failure states do not trap the user or block inventory entry
- if necessary, add lightweight UI copy clarifying that AI import depends on external service/network

- [ ] **Step 3: Add or update tests only if current copy or branching changes**

Possible test target:
- manual add flow remains renderable even if AI service path is not invoked

- [ ] **Step 4: Commit checkpoint if code changed**

Suggested commit message:
```bash
git commit -m "docs: clarify ai import as optional external service"
```

---

## Task 6: Rewrite README and docs to match the real 1.0 product shape

**Files:**
- Modify: `README.md`
- Modify: `docs/overview/project-overview.md`
- Modify: `docs/overview/development-status.md`
- Modify: `docs/architecture/current-architecture.md`
- Modify: `docs/architecture/data-model-and-storage.md`
- Modify: `docs/product/feature-scope.md`
- Modify: `docs/product/supported-platforms-and-limitations.md`

- [ ] **Step 1: Replace outdated auth/family/explore claims**

Required doc truth:
- registration exists, but as local registration using phone + username + password
- login exists, using phone or username + password
- logout and session restore are supported
- OTP/realtime verification is not part of 1.0 foreground product
- Explore is not part of 1.0 foreground product
- Family is preserved in code only, not shown or called in 1.0 foreground product

- [ ] **Step 2: Replace any misleading “fully offline / fully local AI” wording**

Required wording:
- core app is local-first and does not require a self-hosted backend
- AI image import remains an external-service-backed enhancement
- manual core flows remain available without AI success

- [ ] **Step 3: Update architecture descriptions to reflect runtime contraction rather than deletion**

Required wording:
- dormant future-upgrade code may remain in repository
- 1.0 active runtime is intentionally smaller than the historical prototype scope
- archive docs remain historical only

- [ ] **Step 4: Review docs for consistency and commit**

Run:
```bash
git diff -- README.md docs
```
Expected result: docs consistently describe the same 1.0 product.

Suggested commit message:
```bash
git commit -m "docs: align repository docs with 1.0 single-user release scope"
```

---

## Task 7: Verification, release hardening, and Android smoke test

**Files:**
- No primary code target; this is verification across the working tree

- [ ] **Step 1: Run static analysis**

Run:
```bash
flutter analyze
```
Expected: 0 errors, 0 warnings acceptable for release baseline.

- [ ] **Step 2: Run the full test suite**

Run:
```bash
flutter test
```
Expected: all tests pass, including new local-auth/single-user regressions.

- [ ] **Step 3: Execute Android smoke validation on a Pixel 8 emulator**

Minimum manual checklist:
- launch app
- register a local account
- logout
- login again using phone or username + password
- confirm bottom nav shows only Home / Inventory / Shopping / Profile
- confirm no Explore entry exists
- confirm no Family entry/page is exposed
- open Add Item and verify manual add still works
- if AI import remains visible, confirm failure does not break manual entry
- switch theme in Profile and restart app to confirm persistence
- trigger at least one notification tap path and confirm safe navigation or safe degradation

- [ ] **Step 4: Capture release readiness notes**

Record:
- what was intentionally hidden but preserved in code
- known non-blocking follow-up items for post-1.0
- any remaining AI/network caveats

---

## Acceptance criteria

### Product acceptance
- User can locally register with phone + username + password
- User can login with phone + password or username + password
- User can logout and later login again
- Session restores correctly on restart
- Bottom navigation shows only Home / Inventory / Shopping / Profile
- Explore is not visible and not routable in 1.0 runtime
- Family is not visible in UI and not part of current foreground runtime calls
- Manual inventory workflows remain stable
- AI import, if present, is optional and failure-safe

### Engineering acceptance
- `flutter analyze` passes cleanly
- `flutter test` passes cleanly
- Docs consistently describe the same 1.0 product shape
- No real API keys are committed
- Hidden future-version code remains preserved where intended but does not interfere with 1.0 runtime

---

## Recommended implementation order

1. **Auth first** — local register/login/logout/session restore
2. **Explore removal** — bottom nav + router cleanup
3. **Family runtime decoupling** — UI removal plus provider/runtime isolation
4. **Single-user semantic stabilization** — compatibility fallbacks only where needed
5. **Docs alignment** — lock product truth before release
6. **Verification + Android smoke** — prove the release baseline

---

## Risks and guardrails

### Risk: hidden OTP flows still mutate auth state unexpectedly
Guardrail:
- keep dormant methods out of UI
- regression-test auth state transitions directly

### Risk: Family provider removal breaks unrelated foreground screens
Guardrail:
- grep active dependencies before edits
- patch only the active dependency chain
- add single-user regression tests before removal

### Risk: Explore index remap breaks shell navigation
Guardrail:
- lock four-tab behavior in test before editing nav/router mapping

### Risk: AI wording overpromises offline/local behavior
Guardrail:
- explicitly separate “local-first core loop” from “external-service AI import” in docs and UI copy

---

## Notes for the next implementation phase

After this plan lands, the next safe phase is not cloud expansion. The next safe phase is **release polish and targeted bug fixing** on top of the stabilized 1.0 single-user local baseline.
