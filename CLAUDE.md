# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
flutter pub get                          # install dependencies
flutter run                              # run on attached device/simulator
flutter analyze                          # static analysis (uses flutter_lints)
flutter test                             # run all tests
flutter test test/widget_test.dart       # run a single test file
flutter test --plain-name 'normalizes'   # run a single test by name pattern
```

Dart SDK: `^3.9.2`. Flutter app uses Material 3 (`AppTheme.light`).

## Architecture

The app follows **Clean Architecture + MVVM**. Dependencies point inward: `presentation` → `domain` ← `data`. The `domain` layer has no Flutter or package imports.

```
lib/
├── core/          # constants, failures, theme, utilities (Result), services (image picker)
├── domain/        # entities (User, Message), repository contracts, use cases
├── data/          # mock data sources + repository implementations
├── presentation/  # screens, ChangeNotifier view models (MVVM), widgets
├── injection/     # service_locator.dart — manual composition root (singleton)
├── app.dart       # MaterialApp shell
└── main.dart      # WidgetsFlutterBinding + ServiceLocator.init + runApp
```

### Key cross-file conventions

- **`Result<T>` (sealed) over throwing**: all repository methods and use cases return `Result<T>` (`Success(value)` | `Error(Failure)`). View models switch on this with pattern matching. New use cases must follow this pattern — do not propagate exceptions to view models. See [result.dart](lib/core/utils/result.dart) and [failures.dart](lib/core/errors/failures.dart).
- **Manual DI via `ServiceLocator.instance`**: no `get_it` / `provider` injection. View models are constructed via `ServiceLocator.instance.createXxxViewModel(...)` factories in [service_locator.dart](lib/injection/service_locator.dart). The locator owns long-lived singletons (data sources, repositories, `ImageAttachmentService`); call its `init()` once in `main.dart` before `runApp`.
- **View models are `ChangeNotifier`s**, held by the `State` of their screen (not provided at root). The screen calls `_viewModel.addListener` + `setState`, then exposes the VM to descendants via `ChangeNotifierProvider.value`. View models own their own lifecycle (`initialize()`, `dispose()`).
- **Use case = single callable** with `call(...)`. Each use case wraps one repository call; view models depend on use cases, not repositories directly.

### Mock data layer (important quirks)

The `data/` layer is intentionally an in-memory fake — there is **no real backend**.

- [mock_chat_datasource.dart](lib/data/datasources/mock_chat_datasource.dart) generates 75 seed messages on construction and starts a `Timer.periodic` (~18s) that pushes simulated incoming messages onto a broadcast `StreamController`. Tests or hot-reload paths that recreate this data source will leak the timer unless `dispose()` is called — `ServiceLocator.dispose()` forwards to the repository which forwards here.
- [mock_auth_datasource.dart](lib/data/datasources/mock_auth_datasource.dart) only accepts the three hard-coded phones in [app_constants.dart](lib/core/constants/app_constants.dart) (`+1 555 000 1001` / `123456`, etc.). Phone numbers are normalized to digits-only before lookup via `PhoneValidator.normalize`.
- Pagination: `fetchPage` sorts **newest first** and slices by `page * pageSize`. `messagePageSize = 20`. The chat `ListView` is `reverse: true`, so `maxScrollExtent` is the *top* (older messages) — `_loadOlderWithScrollPreserved` in [chat_screen.dart](lib/presentation/chat/chat_screen.dart) snapshots `maxScrollExtent` before loading and jumps by the delta after to keep scroll position stable. Preserve this pattern when changing pagination.

### Image attachments

[ImageAttachmentService](lib/core/services/image_attachment_service.dart) wraps `image_picker` + `permission_handler` and returns `Result<String>` (local file path). Outgoing messages distinguish `imageUrl` (remote, seeded) from `imagePath` (local file); message bubbles must handle both.
