# Employee Directory

A Laravel API and a Flutter app that list every employee and highlight, in green, those who are **active and have completed more than 5 years** with the organisation.

- **Spec:** [SPEC.md](SPEC.md), written before the code. It defines the rule, its edge cases, the API and the screen.
- **How AI was used:** [AI_WORKFLOW.md](AI_WORKFLOW.md)

| | |
|---|---|
| Backend | PHP 8.2+, Laravel 12, SQLite |
| Frontend | Flutter 3.29+, Provider, Dio |
| Tests | 14 PHPUnit tests (rule edge cases + API), 9 Flutter tests (model, state, widgets) |

![App screenshot](docs/screenshot.png)

## Try it without setting anything up

- **Live API:** https://employee-directory-api-rnez.onrender.com/api/employees
- **Android APK:** [Releases → v1.0.0](https://github.com/smk-1521/employee-directory/releases/tag/v1.0.0)

The API runs on Render's free tier, so the first request after a quiet period can take up to a minute while the server wakes up. The SQLite database is recreated and seeded on every start, with joining dates relative to that day, so the 5-year boundary examples stay correct. Deployment uses `backend/Dockerfile` and `backend/docker/start.sh`.

## Requirements

- PHP 8.2 or newer with the `pdo_sqlite` extension (included in XAMPP)
- Composer
- Flutter 3.29 or newer, and an Android emulator or phone

## 1. Run the backend

```bash
cd backend
composer install
cp .env.example .env              # Windows PowerShell: copy .env.example .env
php artisan key:generate
php -r "file_exists('database/database.sqlite') || touch('database/database.sqlite');"
php artisan migrate --seed
php artisan serve --host=0.0.0.0 --port=8000
```

Check it at http://localhost:8000/api/employees. You'll see 12 seeded employees, 4 of them with `"is_highlighted": true`.

The seed data is relative to **today**, so the edge cases hold whenever it runs: one employee joined exactly 5 years ago (not highlighted) and one 5 years and 1 day ago (highlighted).

Run the tests:

```bash
php artisan test
```

## 2. Run the app

```bash
cd app
flutter create --org com.example --project-name employee_directory --platforms android,ios .
dart run tool/patch_platforms.dart   # allows http:// to the local backend
flutter pub get
flutter run
```

The app calls `http://10.0.2.2:8000`, which is your computer as seen from the **Android emulator**. On a real phone on the same Wi-Fi, pass your computer's IP address:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000
```

Run the tests:

```bash
flutter test
```

## API

| Method | Path | Returns |
|---|---|---|
| GET | `/api/employees` | Every employee, sorted by name, with `years_of_service` and `is_highlighted`, plus `meta` counts |
| GET | `/api/employees?filter=highlighted` | Also `active`, `inactive` or `all`; anything else returns 422 |
| GET | `/api/health` | `{"status": "ok"}` |

Example and full field list: [SPEC.md, section 4](SPEC.md#4-api).

## Design decisions

- **The server decides who is highlighted.** The rule lives in one place, `Employee::highlightCutoff()`, used by both `isLongServingActive()` (for each employee) and the `longServingActive` query scope (for the `?filter=highlighted` query and the count). The app only displays `is_highlighted`, so every client agrees.
- **"More than 5 years" is strict.** Joining exactly 5 years ago today does not count; 5 years and 1 day does. `subYearsNoOverflow` keeps 29 February joiners from being highlighted a day early.
- **Years of service round down**, so 4.96 years shows as 4.9 and never as a misleading "5.0" on a card that isn't green.
- **Green is not the only signal.** Highlighted cards also carry a "5+ yrs" badge with an icon, plus a screen-reader label.
- **SQLite** needs no database server, so a reviewer can run the project in minutes. Switching to MySQL is a `.env` change.
- **Filtering happens on the device** for an instant response. The same filters exist on the API for clients with larger lists.

## Project structure

```
backend/                       Laravel 12
  app/Models/Employee.php        the rule: highlightCutoff, isLongServingActive, scopes
  app/Http/Controllers/Api/      EmployeeController (list + filter + meta)
  app/Http/Resources/            EmployeeResource (JSON shape)
  database/migrations/           employees table
  database/seeders/              12 employees, dates relative to today
  tests/Unit/                    rule edge cases, leap year, rounding
  tests/Feature/                 API shape, highlight flags, filters, 422, 404
app/                           Flutter
  lib/data/                      Employee model, repository (Dio)
  lib/state/                     EmployeesProvider (loading/error/empty, filters)
  lib/screens/                   Employees screen
  lib/widgets/                   EmployeeCard (highlight + badge)
  test/                          model, provider and widget tests
SPEC.md                        the specification
AI_WORKFLOW.md                 how AI coding agents were used
.github/workflows/ci.yml       runs both test suites on every push
```
