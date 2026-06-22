# Flutter Course Management App
### Branch: `feature/offline-cache-and-state-manangement`

A Flutter application with full **CRUD**, **offline support**, **Hive local storage**, **Repository Pattern**, and **Optimistic UI Updates**.

---

## API Used

**JSONPlaceholder** — `https://jsonplaceholder.typicode.com/posts`

| JSON field | App meaning        |
|------------|--------------------|
| `id`       | Course ID          |
| `title`    | Course title       |
| `body`     | Course description |
| `userId`   | Author ID          |

---

## Documentation Followed

- [JSONPlaceholder Guide](https://jsonplaceholder.typicode.com/guide/)
- [Flutter `http` package](https://pub.dev/packages/http)
- [Flutter `provider` package](https://pub.dev/packages/provider)
- [Hive Flutter docs](https://docs.hivedb.dev/)
- [connectivity_plus](https://pub.dev/packages/connectivity_plus)
- [Flutter official docs](https://docs.flutter.dev/)

---

## Architecture

```
UI (Screens)
    ↓
CourseProvider  (state: loading / success / error / empty)
    ↓
CourseRepository  (decides: API or local cache)
    ↙               ↘
CourseService     CourseLocalDataSource
(HTTP only)       (Hive local DB)
```

### Folder structure

```
lib/
├── main.dart                         # Hive init + app entry
├── models/
│   ├── course.dart                   # @HiveType model
│   └── course.g.dart                 # Generated adapter
├── services/
│   └── course_service.dart           # HTTP only
├── local/
│   └── course_local_datasource.dart  # Hive read/write
├── repository/
│   └── course_repository.dart        # API-vs-cache logic
├── providers/
│   └── course_provider.dart          # State + optimistic updates + search
├── screens/
│   ├── course_list_screen.dart       # List UI + search + offline banner
│   └── course_form_screen.dart       # Add / Edit form
└── Screens/                          # Original auth screens
    ├── login.dart
    ├── register.dart
    └── dashboard.dart
```

---

## Features

| Feature | Details |
|---------|---------|
| **Fetch (GET)** | Loads from API; caches to Hive |
| **Add (POST)** | Optimistic insert; rollback on failure |
| **Update (PUT)** | Optimistic update; rollback on failure |
| **Delete (DELETE)** | Optimistic remove; rollback on failure |
| **Offline support** | Serves Hive cache when no internet |
| **Offline banner** | Orange banner shown when offline |
| **Search / Filter** | Real-time filter by title, description, or ID |
| **Pull-to-refresh** | Swipe down to re-fetch |
| **Empty state** | Friendly message + CTA |
| **Error state** | Retry button shown |
| **Loading state** | Spinner with message |

---

## State Management

`CourseProvider` (Provider package) manages five states:

```dart
enum ViewState { idle, loading, success, error, empty }
```

All UI state is separated from business logic via the repository layer.

---

## Optimistic UI

| Action | Behaviour |
|--------|-----------|
| Delete | Item removed from list immediately; re-inserted if API fails |
| Update | Changes shown immediately; reverted if API fails |
| Add    | Placeholder shown immediately; replaced/removed on API result |

---

## Getting Started

```bash
flutter pub get
flutter run
```

---

## Branch Name

```
feature/offline-cache-and-state-manangement
```
