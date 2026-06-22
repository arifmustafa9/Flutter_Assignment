# Flutter Course Management App

A Flutter application demonstrating full **CRUD operations** using the [JSONPlaceholder](https://jsonplaceholder.typicode.com/) REST API, built with a clean service-layer architecture.

---

## Branch

```
feature/course-api-integration
```

---

## API Used

**JSONPlaceholder** — `https://jsonplaceholder.typicode.com/posts`

JSONPlaceholder's `/posts` endpoint is used to represent **courses**:
| JSON field | App meaning |
|------------|-------------|
| `id`       | Course ID   |
| `title`    | Course title |
| `body`     | Course description |
| `userId`   | Author/user ID |

---

## Documentation Followed

- [JSONPlaceholder Guide](https://jsonplaceholder.typicode.com/guide/)
- [Flutter `http` package](https://pub.dev/packages/http)
- [Flutter `provider` package](https://pub.dev/packages/provider)
- [Flutter official docs](https://docs.flutter.dev/)

---

## Features

| Feature | HTTP Method | Endpoint |
|---------|-------------|----------|
| Fetch all courses | GET | `/posts?_limit=10` |
| Add a course | POST | `/posts` |
| Update a course | PUT | `/posts/:id` |
| Delete a course | DELETE | `/posts/:id` |

---

## Architecture

```
lib/
├── main.dart                    # App entry point
├── models/
│   └── course.dart              # Course data model
├── services/
│   └── course_service.dart      # API layer (all HTTP calls)
├── providers/
│   └── course_provider.dart     # State management (loading/success/error)
├── screens/
│   ├── course_list_screen.dart  # List view with delete + edit actions
│   └── course_form_screen.dart  # Add/Edit form (dual mode)
└── Screens/                     # Original screens
    ├── login.dart
    ├── register.dart
    └── dashboard.dart           # Updated with Course Management entry
```

**Key architecture decisions:**
- `CourseService` contains *all* HTTP logic — UI never calls `http` directly.
- `CourseProvider` (ChangeNotifier) manages `ViewState` (idle / loading / success / error).
- Screens consume state via `Consumer<CourseProvider>` — no business logic in widgets.

---

## Screenshots

### Dashboard
- Welcome banner with user avatar
- "Course Management" quick-access card

### Course List
- Cards showing Course ID, title, and description
- Edit ✏️ and Delete 🗑️ icons per card
- FAB to add a new course
- Pull-to-refresh support
- Loading spinner while fetching
- Error state with retry button

### Add / Edit Course Form
- Pre-filled fields when editing
- Validation on title and description
- Loading indicator on submit button
- Success/error SnackBar feedback

---

## Getting Started

```bash
# Install dependencies
flutter pub get

# Run the app
flutter run
```

> **Note:** JSONPlaceholder is a fake REST API — POST/PUT/DELETE calls return
> simulated responses. The UI is updated locally after a successful API response
> to reflect real-world behavior.
