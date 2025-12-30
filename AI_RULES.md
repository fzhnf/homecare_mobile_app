# Flutter Development Guidelines - Initial Setup

## Core Philosophy
- Favor explicitness over magic
- Use standard patterns over clever abstractions
- Prefer maintainability and testability
- Stick to Flutter/Dart conventions
- Avoid global state and service locators
- Choose transferable skills (SQL over custom databases)

---

## ✅ APPROVED Packages

### State Management
- `bloc` / `flutter_bloc` - For complex state management
- `provider` - For simpler state needs
- Vanilla Flutter (`setState`, `InheritedWidget`) - For basic cases

### Storage
- `shared_preferences` - Key-value storage
- `sqflite` - Relational database
- `drift` (moor) - Type-safe SQLite wrapper

### Localization
- `intl` - With Flutter's built-in l10n generation
- Use `flutter gen-l10n` for type-safe translations

### Networking
- `http` or `dio` - HTTP clients
- `json_serializable` - JSON parsing

### Common Utilities
- `freezed` - Immutable models and unions
- `equatable` - Value equality
- `path_provider` - File system paths
- `url_launcher` - Open URLs
- `image_picker` - Pick images

---

## ❌ AVOID These Packages

### State Management
- `get` / `get_storage` / `get_cli` / `get_server`
- `riverpod`
- `stacked`
- `mobx`
- `hydrated_bloc`

### Dependencies
- `get_it`
- Any service locator pattern

### Storage
- `hive`
- `isar`

### Utilities
- `flutter_hooks`
- `easy_localization`
- `flutter_screenutil`
- `mix`

---

## Architecture Guidelines

### Dependency Injection
**Use Constructor Injection with Composition Root**
```dart
// main.dart - Composition Root
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize dependencies
  final prefs = await SharedPreferences.getInstance();
  final database = await openDatabase('app.db');
  final apiClient = ApiClient(baseUrl: 'https://api.example.com');
  
  final authRepository = AuthRepository(
    storage: prefs,
    apiClient: apiClient,
  );
  
  final userRepository = UserRepository(
    database: database,
    apiClient: apiClient,
  );
  
  runApp(MyApp(
    authRepository: authRepository,
    userRepository: userRepository,
  ));
}

// Pass dependencies down through constructors
class MyApp extends StatelessWidget {
  final AuthRepository authRepository;
  final UserRepository userRepository;
  
  const MyApp({
    required this.authRepository,
    required this.userRepository,
  });
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: HomePage(
        authRepository: authRepository,
        userRepository: userRepository,
      ),
    );
  }
}
```

### Project Structure
```
lib/
├── main.dart                    # Composition root
├── app.dart                     # App widget
├── features/
│   ├── auth/
│   │   ├── presentation/       # UI, Blocs, Pages
│   │   │   ├── bloc/
│   │   │   ├── pages/
│   │   │   └── widgets/
│   │   ├── domain/             # Business logic, Models
│   │   │   ├── models/
│   │   │   └── repositories/   # Interfaces
│   │   └── data/               # Data layer
│   │       ├── repositories/   # Implementations
│   │       ├── data_sources/
│   │       └── models/         # DTOs
│   └── [other_features]/
├── core/
│   ├── widgets/                # Shared widgets
│   ├── theme/                  # Theme data
│   ├── utils/                  # Helpers
│   └── errors/                 # Error handling
└── l10n/                       # Localization files
```

### State Management with Bloc
```dart
// Event
abstract class AuthEvent {}
class LoginRequested extends AuthEvent {
  final String email;
  final String password;
  LoginRequested(this.email, this.password);
}

// State
abstract class AuthState {}
class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthAuthenticated extends AuthState {
  final User user;
  AuthAuthenticated(this.user);
}
class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

// Bloc
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repository;
  
  AuthBloc({required this.repository}) : super(AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
  }
  
  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final user = await repository.login(event.email, event.password);
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}

// Usage in Widget
class LoginPage extends StatelessWidget {
  final AuthRepository authRepository;
  
  const LoginPage({required this.authRepository});
  
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthBloc(repository: authRepository),
      child: LoginView(),
    );
  }
}
```

---

## Storage Guidelines

### Use SharedPreferences for Simple Data
```dart
class SettingsRepository {
  final SharedPreferences prefs;
  
  SettingsRepository(this.prefs);
  
  Future<void> saveThemeMode(String mode) async {
    await prefs.setString('theme_mode', mode);
  }
  
  String? getThemeMode() {
    return prefs.getString('theme_mode');
  }
}
```

### Use SQLite for Structured Data
```dart
class TodoDatabase {
  final Database db;
  
  TodoDatabase(this.db);
  
  Future<void> insertTodo(Todo todo) async {
    await db.insert('todos', todo.toMap());
  }
  
  Future<List<Todo>> getTodos() async {
    final List<Map<String, dynamic>> maps = await db.query('todos');
    return List.generate(maps.length, (i) => Todo.fromMap(maps[i]));
  }
}
```

---

## Localization Setup

### 1. Add to `pubspec.yaml`
```yaml
dependencies:
  flutter_localizations:
    sdk: flutter
  intl: any

flutter:
  generate: true
```

### 2. Create `l10n.yaml`
```yaml
arb-dir: lib/l10n
template-arb-file: app_en.arb
output-localization-file: app_localizations.dart
```

### 3. Create ARB files
```
lib/l10n/
├── app_en.arb
└── app_es.arb
```

### 4. Run generation
```bash
flutter gen-l10n
```

---

## Code Style Preferences

### Widgets
- Use `const` constructors wherever possible
- Keep widgets small and focused
- Extract reusable widgets into separate files
- Prefer composition over inheritance

### Naming
- `UpperCamelCase` for classes
- `lowerCamelCase` for variables, methods
- `snake_case` for file names
- Suffix repository classes with `Repository`
- Suffix bloc classes with `Bloc`

### Error Handling
```dart
// Use Result pattern or similar
class Result<T> {
  final T? data;
  final String? error;
  
  Result.success(this.data) : error = null;
  Result.failure(this.error) : data = null;
  
  bool get isSuccess => data != null;
}
```

---

## Testing Strategy

- Write unit tests for blocs and repositories
- Use constructor injection to make testing easy
- Mock dependencies using `mockito` or `mocktail`
- Write widget tests for complex UI logic
- Integration tests for critical user flows

---

## Remember

1. **No global state** - Pass dependencies explicitly
2. **No magic** - Code should be clear and traceable
3. **Standard patterns** - Use well-known Flutter patterns
4. **Separation of concerns** - Each layer has clear responsibilities
5. **Type safety** - Leverage Dart's type system
6. **Explicit is better than implicit**

---

## Quick Commands
```bash
# Generate localizations
flutter gen-l10n

# Generate code (freezed, json_serializable)
flutter pub run build_runner build --delete-conflicting-outputs

# Run tests
flutter test

# Analyze code
flutter analyze
```