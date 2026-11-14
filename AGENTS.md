# AGENTS.md

This document provides operational context, architectural details, constraints, and conventions for AI agents and developers working on the **Pesquisador de Hinos** ("Qual é o hino?") codebase.

---

## 1. Project Overview

- **App Name:** Pesquisador de Hinos / "Qual é o hino?"
- **Package ID / Namespace:** `com.trabalhosgerais.pesquisadorhinos`
- **Framework:** Flutter (Android-focused, published to Google Play Store).
- **Core Purpose:** Fast search and full-text browsing of Christian hymns across multiple hymnals and collections by hymn number, title, lyrics keywords, and categories.

---

## 2. Architecture & Directory Structure

The application follows a lightweight MVC pattern:

```
lib/
├── controller/            # Business logic, query construction, and UI state controllers
│   ├── controlaPesquisa.dart          # SQL query generation and search filtering
│   ├── processaHinos.dart             # Database query coordination
│   ├── controlaSelecoes.dart          # Category/collection listings
│   ├── controlaResultadosSelecoes.dart # Results parsing
│   ├── controlaExibicaoTexto.dart     # Lyric display sizing and state
│   ├── debouncer.dart                 # Keystroke debounce for search input
│   └── requisitaEstilos.dart          # Colors, theme, and styling utilities
├── database/              # SQLite layer
│   ├── conectaBancoDeDados.dart       # Copies bundled asset DB to device storage
│   └── consultaBanco.dart             # Executes SQL queries via sqflite
├── model/                 # Domain data models
│   ├── Hino.dart                      # Hymn entity
│   ├── Estilo.dart                    # UI theme styling model
│   └── SelecoesDisponiveis.dart       # Category/group item model
├── view/                  # Screen widgets
│   ├── inicial.dart                   # Home screen with search bar, speed dial & coach marks
│   ├── pesquisando.dart               # Live search screen
│   ├── resultados.dart                # Query result lists
│   ├── exibicaoLetra.dart             # Full hymn lyrics display (rendered via flutter_widget_from_html_core)
│   ├── selecoes.dart                  # Categories & collections view
│   ├── subselecoes.dart               # Subcategory items
│   ├── sobre.dart                     # About screen with app version info
│   └── components/                    # Reusable widgets (itemHino, itemSelecao, carregando)
└── main.dart              # Entrypoint initializing Firebase and launching Pesquisador()
```

### Pre-bundled SQLite Database
- The database is stored at `assets/database/pesquisadorHinos_v2.db`.
- At startup, `conectaBancoDeDados.dart` checks if the database exists in the app's local database directory and copies the asset file if needed.
- **Agent Warning:** Never alter the database path or copying mechanism without verifying that existing user installs will not lose or corrupt database access.

---

## 3. Toolchain & Environment Constraints

- **Flutter SDK:** Flutter `3.47.7+` (Channel `stable`), Dart `3.13.5+`.
- **Target OS / Environment:** Windows (PowerShell shell).
  - Standard Sandbox Mode runs commands locally inside the repo workspace.
  - To invoke the Flutter SDK when running unsandboxed, use `cmd.exe /c flutter <command>` (`flutter.bat` is located in `C:\Users\lucas\flutter\bin\flutter.bat`).
- **Android Target SDK:** `36` (Google Play compliance).
  - `compileSdk = 36` and `targetSdk = 36` in `android/app/build.gradle.kts`.
- **Gradle & Kotlin DSL:**
  - `android/settings.gradle.kts` and `android/app/build.gradle.kts` use Kotlin DSL.
  - Current Gradle wrapper: `8.14.3` (Flutter 3.47 warns to upgrade to `9.1.0+`).
  - Current AGP: `8.11.1` (upgrade to `9.0.1+`).
  - Current Kotlin: `2.2.20` (upgrade to `2.3.20+`).

---

## 4. Documentation & Planning Workflow

Agents must maintain internal technical documentation in the `documentation/` folder according to the following conventions:

- **`documentation/follow-ups/`**:
  - Contains plans, audits, architecture proposals, and upgrade blueprints that are **planned or in-progress**.
  - Example: `documentation/follow-ups/dependency-audit-and-upgrade-plan.md`.
- **`documentation/plans/`**:
  - Contains **completed** technical interventions, upgrades, or major refactorings.
  - When an upgrade or plan is finished and verified, document the execution and save it here with a date prefix: `YYYY-MM-DD-<plan-name>.md`.
- **`documentation/README.md`**:
  - Documents the structure and purpose of internal technical docs.
- **`docs/` (Root Web Assets)**:
  - Contains the GitHub Pages static landing page and privacy policy (`index.html`, `politica-privacidade.html`). Do NOT store internal engineering docs here; keep strictly for website assets.

---

## 5. Coding & Dependency Guidelines for Agents

1. **Prefer Native Dart/Flutter APIs Over Extra Dependencies:**
   - Do not pull in third-party libraries for trivial logic (e.g. `int.tryParse()` instead of the unmaintained `validators` library).
2. **Explicit Dependency Declarations:**
   - Any package imported in `lib/` must be explicitly listed in `pubspec.yaml` (e.g. `path`).
3. **Decouple Native Firebase from Gradle:**
   - Do not hardcode native Firebase BoM versions in `android/app/build.gradle.kts` (`implementation(platform("..."))`); let FlutterFire's Flutter plugins manage native dependencies.
4. **Linting and Static Analysis:**
   - Ensure `flutter_lints` is in `dev_dependencies`.
   - Before completing tasks, always run `flutter analyze` and ensure 0 errors/warnings are introduced.
5. **Testing:**
   - All tests in `test/` must compile and pass (`flutter test`). Do not leave broken template tests (e.g. references to `MyApp`).
6. **Git Commit Conventions:**
   - Never include co-author trailers (`Co-authored-by:`), AI generation disclaimers, or attribution tags in commit messages. Keep commit messages concise, imperative, and professional.
