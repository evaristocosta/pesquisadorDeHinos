# Dependency Audit & Upgrade Plan

## Executive Summary

The application **Pesquisador de Hinos** has undergone piecemeal upgrades primarily to maintain Google Play Store compliance (e.g. recent updates to API level 36, replacing `flutter_html` with `flutter_widget_from_html_core`, and bumping AGP to 8.11.1). However, the app accumulates significant technical debt across:
1. **Flutter / Dart Dependencies**: Several packages are pinned to outdated major versions (notably the entire Firebase suite and `package_info_plus`), while some are unmaintained (`validators`) or completely redundant (`characters`).
2. **Missing & Undeclared Dependencies**: `flutter_lints` is configured in `analysis_options.yaml` but missing from `pubspec.yaml`; `path` is directly imported in code but only resolved transitively.
3. **Android Build Toolchain**: Flutter 3.47.7 is currently warning that support for Gradle 8.14.3, AGP 8.11.1, and Kotlin 2.2.20 will soon be dropped in favor of Gradle 9.1.0+, AGP 9.0.1+, and Kotlin 2.3.20+.
4. **Code & Test Health**: The default test suite (`test/widget_test.dart`) fails to compile due to lingering template code (`MyApp`), and static analysis reveals dead code in `controlaSelecoes.dart`.

---

## 1. Current State Inventory

### 1.1 Environment Baseline
- **Flutter SDK**: `3.47.7` (channel `stable`)
- **Dart SDK**: `3.13.5` (DevTools `2.60.0`)
- **pubspec SDK constraint**: `sdk: '>=3.2.4 <4.0.0'` (Resolved lockfile floor is `>=3.12.0`)
- **Android compileSdk / targetSdk**: `36`
- **Gradle Version**: `8.14.3`
- **Android Gradle Plugin (AGP)**: `8.11.1`
- **Kotlin**: `2.2.20`

---

### 1.2 Direct Dependencies Status Table

| Dependency | Declared in `pubspec.yaml` | Resolved (`pubspec.lock`) | Latest on pub.dev | Risk / Upgrade Category | Notes |
|---|---|---|---|---|---|
| **`firebase_core`** | `^3.15.1` | `3.15.2` | **`5.1.0`** | 🔴 High (Major) | Major version jump across FlutterFire. |
| **`firebase_analytics`** | `^11.5.2` | `11.6.0` | **`13.0.1`** | 🔴 High (Major) | Breaking changes across major versions. |
| **`firebase_messaging`** | `^15.2.9` | `15.2.10` | **`17.0.1`** | 🔴 High (Major) | Permissions, token handling, background handlers. |
| **`package_info_plus`** | `^8.2.1` | `8.3.1` | **`10.2.2`** | 🟡 Medium (Major) | Used in `lib/view/sobre.dart` for version display. |
| **`cupertino_icons`** | `^1.0.6` | `1.0.9` | **`2.0.0`** | 🟡 Medium (Major) | Breaking icon asset map updates. |
| **`validators`** | `^3.0.0` | `3.0.0` | `3.0.0` | 🗑️ **Remove** | Unmaintained package. Used **only** for `isInt()` in 2 files. Replace with native Dart `int.tryParse() != null`. |
| **`characters`** | `^1.3.0` | `1.4.1` | `1.4.1` | 🗑️ **Remove** | Redundant. Never directly imported in `lib/` or `test/`. Handled by SDK. |
| **`path`** | *Undeclared* | `1.9.1` | `1.9.1` | 🟢 Low (Add) | Directly imported in `lib/database/conectaBancoDeDados.dart`; should be explicit. |
| **`sqflite`** | `^2.3.3` | `2.4.4+1` | `2.4.6` | 🟢 Low (Patch) | Safe upgrade. |
| **`shared_preferences`** | `^2.2.3` | `2.5.6` | `2.5.6` | 🟢 Low (Spec bump) | Already resolved to 2.5.6 in lockfile. |
| **`url_launcher`** | `^6.2.6` | `6.3.3` | `6.3.3` | 🟢 Low (Spec bump) | Already resolved to 6.3.3 in lockfile. |
| **`tutorial_coach_mark`**| `^1.2.11` | `1.3.4` | `1.3.4` | 🟢 Low (Spec bump) | Already resolved to 1.3.4 in lockfile. |
| **`flutter_speed_dial`** | `^7.0.0` | `7.0.0` | `7.0.0` | 🟢 Up-to-date | Current version is up-to-date. |
| **`flutter_widget_from_html_core`** | `^0.17.4` | `0.17.4` | `0.17.4` | 🟢 Up-to-date | Recently migrated from unmaintained `flutter_html`. |
| **`flutter_launcher_icons`** | `^0.14.4` | `0.14.4` | `0.14.4` | 🟢 Up-to-date | Dev dependency up-to-date. |
| **`flutter_lints`** | *Missing* | *Missing* | `^5.0.0` | 🟢 Low (Add dev) | Referenced in `analysis_options.yaml` but absent in `pubspec.yaml`. |

---

### 1.3 Native Android & Gradle Toolchain Issues

1. **Gradle / AGP / Kotlin Deprecation Warnings**:
   - Flutter 3.47+ warns that support for Gradle `< 9.1.0`, AGP `< 9.0.1`, and Kotlin `< 2.3.20` will soon be dropped.
2. **Duplicate Firebase Management**:
   - In `android/app/build.gradle.kts`, Firebase BoM `33.16.0` is imported manually. When upgrading FlutterFire plugins (`firebase_core` 5.x, etc.), this manual native dependency specification can cause duplicate class conflicts or version divergence with FlutterFire's internal native dependencies.
3. **Legacy Flags in `gradle.properties`**:
   - `android.enableJetifier=true`: Deprecated flag that slows down builds.
   - `android.builtInKotlin=false` and `android.newDsl=false`: Legacy flags added during earlier migrations.

---

### 1.4 Code Quality & Static Analysis Issues

`flutter analyze` revealed 9 issues:
1. `include_file_not_found`: `package:flutter_lints/flutter.yaml` cannot be found because `flutter_lints` is missing from `dev_dependencies`.
2. `creation_with_non_type`: `test/widget_test.dart` references `const MyApp()`, but `lib/main.dart` runs `Pesquisador()`.
3. `dead_code`: Dead code in `lib/controller/controlaSelecoes.dart` at lines 46, 57, 71, 83, 95.
4. `unnecessary_import`: `lib/database/conectaBancoDeDados.dart` has an unnecessary `dart:typed_data` import.
5. `unnecessary_null_comparison`: `lib/view/pesquisando.dart` has a redundant `notNull` check.

---

## 2. Upgrade Plan

A phased upgrade strategy to ensure each step can be verified independently:

### Phase 1: Quick Wins & Dependency Hygiene (Low Risk)
**Goal:** Eliminate unmaintained code, align specs, fix static analyzer warnings, and prune dead dependencies.

1. **Eliminate `validators` package**:
   - In `lib/controller/controlaPesquisa.dart`:
     Replace `isInt(chave)` with `int.tryParse(chave) != null`.
   - In `lib/view/pesquisando.dart`:
     Replace `(isInt(texto) || texto.length >= 3)` with `(int.tryParse(texto) != null || texto.length >= 3)`.
   - Remove `validators: ^3.0.0` from `pubspec.yaml`.
2. **Remove redundant `characters`**:
   - Remove `characters: ^1.3.0` from `pubspec.yaml` (it is not imported and already provided by Flutter SDK).
3. **Add undeclared direct dependencies**:
   - Add `path: ^1.9.1` under `dependencies` (used in `conectaBancoDeDados.dart`).
   - Add `flutter_lints: ^5.0.0` under `dev_dependencies` (satisfies `analysis_options.yaml`).
4. **Align minor/patch versions in `pubspec.yaml`**:
   - Update `sqflite: ^2.4.6`.
   - Update `shared_preferences: ^2.5.6`.
   - Update `url_launcher: ^6.3.3`.
   - Update `tutorial_coach_mark: ^1.3.4`.
   - Bump SDK lower bound: `sdk: '>=3.12.0 <4.0.0'`.
5. **Fix static analysis warnings**:
   - Fix `test/widget_test.dart` to test `Pesquisador` instead of non-existent `MyApp`.
   - Clean up dead code in `controlaSelecoes.dart` and unnecessary imports.

---

### Phase 2: Android Toolchain Modernization (Medium Risk)
**Goal:** Future-proof Android builds and eliminate Flutter's Gradle/AGP/Kotlin deprecation warnings.

1. **Update Gradle Wrapper**:
   - Update `android/gradle/wrapper/gradle-wrapper.properties`:
     ```properties
     distributionUrl=https\://services.gradle.org/distributions/gradle-9.1.0-all.zip
     ```
2. **Update AGP and Kotlin plugins**:
   - Update `android/settings.gradle.kts`:
     ```kotlin
     id("com.android.application") version "9.0.1" apply false
     id("org.jetbrains.kotlin.android") version "2.3.20" apply false
     ```
3. **Clean up `gradle.properties`**:
   - Remove `android.enableJetifier=true`.
   - Evaluate `android.builtInKotlin` compatibility with AGP 9.
4. **Decouple Firebase BoM from `app/build.gradle.kts`**:
   - Remove manual `implementation(platform("com.google.firebase:firebase-bom:..."))` and let FlutterFire manage native Firebase versions.

---

### Phase 3: Major Dependency Upgrades (Higher Risk / Breaking Changes)
**Goal:** Bring core plugins up to latest stable releases.

1. **`package_info_plus` (8.3.1 -> 10.2.2)**:
   - Bump `package_info_plus: ^10.2.2`.
   - Verify usage in `lib/view/sobre.dart`.
2. **`cupertino_icons` (1.0.9 -> 2.0.0)**:
   - Bump `cupertino_icons: ^2.0.0`.
   - Check if any Cupertino icons used in the app changed names.
3. **Firebase Suite Upgrade**:
   - Bump `firebase_core: ^5.1.0`.
   - Bump `firebase_analytics: ^13.0.1`.
   - Bump `firebase_messaging: ^17.0.1`.
   - Verify `Firebase.initializeApp()` in `lib/main.dart`.
   - Verify FCM permission requesting and token retrieval in `lib/view/inicial.dart`.

---

### Phase 4: Validation & Release Verification
**Goal:** Verify compilation, test passing, and artifact generation.

1. Run `flutter analyze` to confirm 0 issues.
2. Run `flutter test` to ensure unit/widget tests pass.
3. Run `flutter build appbundle --release` to verify Play Store bundle creation.
4. Test on a physical Android device or emulator to verify runtime behavior.
