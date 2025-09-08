# Azodha Todo (Flutter + BLoC + Offline + Optimistic Updates)

A simple but production‑flavored Todo app built with Flutter that integrates with
[JSONPlaceholder](https://jsonplaceholder.typicode.com) and demonstrates:

- BLoC for state management
- REST API integration via `dio`
- Offline cache using `hive`
- Optimistic updates (add/complete/delete work instantly and sync later)
- Pull‑to‑refresh and search
- Optional mock login (hardcoded credentials)

> **Note:** JSONPlaceholder is a fake API; it accepts writes but doesn't persist them.
This app uses **optimistic UI** and a **sync queue** to replay pending operations
whenever the device is online.

## Credentials (Mock Login)
- Email: `demo@azodha.com`
- Password: `pass123`

## Setup
1. Ensure Flutter (3.22+ recommended) is installed.
2. From the project root, run:
   ```bash
   flutter pub get
   flutter run
   ```
3. On first launch the app initializes Hive boxes then shows a **Login** screen.

## BLoC Overview
- `AuthBloc` manages the trivial mock auth state.
- `TaskBloc` owns the Todo list state and handles events:
  - `LoadTasks` – loads from local cache, then tries remote. Merges and saves.
  - `AddTask` – creates a local task with a temp id, queues a `create` op, updates
    UI immediately (optimistic), and attempts sync.
  - `CompleteTask` – toggles completion; queues a `patch` op; optimistic update.
  - `DeleteTask` – removes the todo locally; queues a `delete` op; optimistic update.
  - `RefreshTasks` – pulls latest from server and reconciles while preserving unsynced items.
  - `SearchQueryChanged` – local filter in memory.
  - `ConnectivityChanged` – when network becomes available, triggers `SyncPending`.
  - `SyncPending` – flushes the pending queue to remote and reconciles ids.

## Offline Strategy
- **Storage**: `Hive` stores two boxes:
  - `todos` – all cached todos keyed by `id`.
  - `ops` – a FIFO list of pending operations `{type, localId, remoteId, payload}`.
- **Optimistic updates**: State updates immediately; failures roll back with a snackbar.
- **Reconciliation**: When a `POST` succeeds, a remote `id` replaces the temporary negative `id`.
  The repository updates both cache and in‑memory state accordingly.
- **Connectivity**: `connectivity_plus` watches network; when back online we replay the queue.

## Design Decisions / Assumptions
- JSONPlaceholder limits: writes are not persisted, so after a cold start remote list may not
  include previously created items. We therefore prioritize local cache first.
- IDs: locally created tasks get negative IDs to avoid clashes.
- Minimal error UI: snackbars and a retry button on the empty error state.

## Challenges
- Making optimistic updates feel correct with a non‑persistent API.
  - Solved with a separate pending queue and careful id reconciliation.
- Search without server support.
  - Implemented client‑side filter in `TaskState.filtered`.

## Endpoints used
- `GET /todos`
- `POST /todos`
- `PATCH /todos/:id`
- `DELETE /todos/:id`

## Project Structure
```
lib/
  app.dart
  main.dart
  core/
    connectivity_observer.dart
    dio_client.dart
    hive_boxes.dart
  data/
    models/todo.dart
    datasources/
      remote_api.dart
      local_cache.dart
    repositories/todo_repository.dart
  logic/
    auth/
      auth_bloc.dart
      auth_event.dart
      auth_state.dart
    task/
      task_bloc.dart
      task_event.dart
      task_state.dart
  presentation/
    screens/
      login_screen.dart
      todo_list_screen.dart
    widgets/
      todo_tile.dart
```

## Testing Tips
- Run on a device, go offline (airplane mode), add/complete/delete — then go online to see
  the sync flow.
- Pull down to refresh (server + reconcile).

## Video (optional)
If you'd like a demo video, record your screen and add a link here.

---

MIT License