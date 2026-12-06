# Implementation Analysis & Refactor Plan (2026-12-06)

## 1. Scope and Method

This analysis is based on the **current Flutter codebase** in `lib/`, project config files, and a baseline run of:

- `flutter analyze` (mostly style/info lints, but with meaningful architecture hints)
- `flutter test` (currently passing a single model test)

Legacy artifacts in `E:\Compartilhado\Projetos\pesquisaDeHinos` were inspected at file-list level. The Draw.io files are compressed blobs, so the actionable baseline for this document is the live implementation.

---

## 2. Current Architecture Assessment

### 2.1 What works today

The project has a recognizable MVC intent:

- **Views** in `lib/view/` are screen and component widgets.
- **Models** in `lib/model/` are basic entities (`Hino`, `SelecoesDisponiveis`, style model).
- **Controllers** in `lib/controller/` orchestrate search/filter behavior and output preparation.
- **Database layer** in `lib/database/` centralizes sqlite access.

This separation made the app evolvable and readable despite its age.

### 2.2 Main architecture gaps

1. **Controllers are mixing layers**
   - Controllers build SQL strings, call database directly, and also normalize presentation fields (`indicador`, text formatting).
   - This creates high coupling between UI behavior and persistence details.

2. **Data access is string-based and unsafe**
   - Queries are assembled with interpolation from user input.
   - Even with local DB, this is fragile (escaping bugs, malformed SQL, hard-to-test behavior).

3. **Database bootstrap rewrites file every call**
   - `conectaBancoDeDados.dart` always copies `pesquisadorHinos_v2.db` from assets.
   - This can overwrite local state and adds unnecessary I/O on frequent calls.

4. **No stable app state abstraction**
   - Screens instantiate controllers directly and control async lifecycle with booleans.
   - Hard to reuse logic, difficult to test, and easy to produce race conditions.

5. **Domain model is weakly typed for intent**
   - Core entities are mutable and nullable-heavy, with display fields embedded in model (`indicador`).
   - Domain and presentation concerns are mixed.

6. **Cross-cutting concerns live inside UI widgets**
   - Firebase messaging setup, analytics observer wiring, tutorial state checks, and navigation are embedded in screen classes.

7. **Naming and style drift impact maintainability**
   - Non-standard file naming and older Dart patterns increase lint noise and make onboarding harder.

---

## 3. Refactor Goals (Target State)

1. **Feature-first organization** with clear boundaries.
2. **Typed use-cases/services** for search and selections.
3. **Repository-based data access** with parameterized SQL.
4. **Immutable domain entities** and explicit mapping layers.
5. **Presentation state models** instead of ad-hoc booleans.
6. **Structured logging/error handling** replacing prints.
7. **Reliable tests at unit, widget, and integration levels**.

---

## 4. Proposed Code Reorganization

Suggested folder structure:

```text
lib/
  app/
    app.dart
    router.dart
    theme/
  core/
    error/
    logging/
    utils/
  features/
    hymns/
      domain/
        entities/
        repositories/
        usecases/
      data/
        datasources/
        models/
        repositories/
      presentation/
        controllers/ (or viewmodels/notifiers)
        pages/
        widgets/
    selections/
      domain/
      data/
      presentation/
    about/
      presentation/
  shared/
    widgets/
```

Migration guideline:

- Keep behavior stable first; move files incrementally.
- Create adapters to bridge old controllers while migrating screens.
- Rename files to snake_case once imports are settled.

---

## 5. Conceptual Refactor Plan (Phased)

## Phase 0: Baseline and Guardrails

1. Add CI steps for `flutter analyze` and `flutter test`.
2. Freeze current behavior with smoke tests before deep changes.
3. Add lightweight logging abstraction (`debugPrint`/logger wrapper).

## Phase 1: Data Layer Hardening

1. Introduce `DatabaseProvider` to open DB once and reuse connection safely.
2. Fix DB bootstrap logic:
   - Copy asset DB only if file does not exist, or on explicit version migration.
3. Replace raw string interpolation by parameterized queries (`whereArgs` / bound args).
4. Introduce `HymnDao` and `SelectionDao` with explicit query methods.

## Phase 2: Domain and Use Cases

1. Introduce immutable entities (`Hymn`, `SelectionItem`).
2. Move search logic into use cases:
   - `SearchHymnsUseCase`
   - `ListSelectionsUseCase`
   - `ListHymnsBySelectionUseCase`
   - `GetHymnLyricsUseCase`
3. Move text formatting/presentation shaping out of entities into mapper/presenter.

## Phase 3: Presentation State Refactor

1. Replace direct controller usage in views with typed state holders.
2. Introduce explicit state classes (`Idle`, `Loading`, `Success`, `Empty`, `Failure`).
3. Centralize navigation routes and route naming.
4. Move Firebase messaging setup to an app service initialized at startup.

## Phase 4: UI and Quality Cleanup

1. Remove obsolete patterns (`new`, mutable public fields, generic `var` where types are known).
2. Rename files/classes to Dart naming conventions.
3. Tighten nullability and constructor requirements.
4. Standardize text styles and theme access via app theme tokens.

## Phase 5: Performance and UX Reliability

1. Cache heavy assets/JSON selection maps in memory.
2. Ensure debounce cancellation and stale-response protection during rapid searches.
3. Add empty/error retry states for all async screens.

---

## 6. Testing Plan (New)

Current state: only one model parsing test exists.

### 6.1 Unit Tests (priority)

1. **Query/use-case tests**
   - Numeric query vs text query branch.
   - Selection id flows (`tema`, `alfabeto`, `coletanea`, `especiais`, `sugestoes`).
2. **Mapper tests**
   - DB row -> domain entity mapping.
   - Lyric formatting behavior for snippet/full modes.
3. **Service tests**
   - Debouncer behavior.
   - Tutorial preference logic.

### 6.2 Repository/DAO Tests

1. Use `sqflite_common_ffi` in tests for deterministic sqlite behavior.
2. Build small fixture DB with representative rows.
3. Validate DAO methods return expected order, filtering, and partial-text snippets.

### 6.3 Widget Tests

1. Search screen states:
   - idle prompt
   - loading spinner
   - list results
   - empty state
2. Selection and results list navigation.
3. Lyrics page font-size controls and content rendering.

### 6.4 Integration Tests

1. End-to-end flow:
   - open app -> search -> open hymn -> return -> selection flow.
2. Optional Firebase-disabled mode for deterministic runs.

### 6.5 Suggested Tooling

- `mocktail` for mocking interfaces.
- `sqflite_common_ffi` for database tests.
- `integration_test` for e2e scenarios.

---

## 7. Priority Backlog (Recommended Order)

1. DB bootstrap fix (copy-once + migration strategy).
2. Parameterized queries via DAO/repository.
3. Extract use-cases and immutable domain models.
4. Introduce presentation state classes and refactor search screen.
5. Add test suites (unit -> DAO -> widget -> integration).
6. Naming/style and lint cleanup sweep.

---

## 8. Risks and Mitigation

1. **Behavior regressions in search results**
   - Mitigate with query snapshot tests and fixture DB assertions.
2. **Routing breakages during screen refactor**
   - Mitigate with widget tests for navigation contracts.
3. **Data mismatches after mapper rewrite**
   - Mitigate with side-by-side old/new result comparisons in temporary tests.

---

## 9. Definition of Done for Refactor Initiative

1. All core flows run without behavior regressions.
2. Data access fully parameterized and repository-based.
3. No direct SQL construction in UI/presentation layer.
4. App startup services separated from page widgets.
5. Meaningful test pyramid in place and automated in CI.
6. `flutter analyze` and `flutter test` consistently green.
