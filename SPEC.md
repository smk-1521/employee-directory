# Employee Directory: specification

Version 1.0 · Written before any code, and kept up to date with it.

## 1. Goal

A small app that lists every employee of an organisation and makes long-serving, active employees easy to spot.

- **Backend:** PHP 8.2+ / Laravel, REST API, SQLite database.
- **Frontend:** Flutter (Android first), Provider for state.

## 2. The rule

> An employee is **highlighted** when they are **active** AND have completed **more than 5 years** with the organisation.

Precise definition, so the server, the app and the tests agree:

| Term | Definition |
|---|---|
| Active | `is_active = true` |
| Completed more than 5 years | `date_of_joining` is **strictly earlier** than `today − 5 years` |
| Today | The server's current date in the app timezone (`Asia/Kolkata`) |

Boundary cases:

| Joined | Active | Highlighted | Why |
|---|---|---|---|
| exactly 5 years ago today | yes | **no** | exactly 5 years is not *more than* 5 |
| 5 years and 1 day ago | yes | **yes** | more than 5 years |
| 8 years ago | no | **no** | not active |
| 2 years ago | yes | **no** | under 5 years |
| in the future | yes | **no** | not joined yet |

**The server decides; the app only displays.** The API returns `is_highlighted` for each employee, so the rule lives in one place (`Employee::isLongServingActive()`), and every client gets the same answer.

## 3. Data model

Table `employees`:

| Column | Type | Notes |
|---|---|---|
| id | bigint, primary key | |
| employee_code | string, unique | e.g. `EMP-0001` |
| name | string | |
| email | string, unique | |
| designation | string | e.g. "Senior Stylist" |
| department | string | e.g. "Operations" |
| date_of_joining | date | |
| is_active | boolean | default `true` |
| created_at, updated_at | timestamps | |

**Seed data:** 12 employees whose joining dates are **relative to the day the seeder runs**, so the boundary cases above stay true whenever a reviewer runs it.

## 4. API

Base path `/api`. Responses are JSON.

### `GET /api/employees`

Returns every employee, sorted by name.

Optional query parameter `filter`: `all` (default), `highlighted`, `active`, `inactive`. Any other value → `422`.

```json
{
  "data": [
    {
      "id": 1,
      "employee_code": "EMP-0001",
      "name": "Aarav Sharma",
      "email": "aarav.sharma@example.com",
      "designation": "Salon Manager",
      "department": "Operations",
      "date_of_joining": "2017-03-14",
      "is_active": true,
      "years_of_service": 9.7,
      "is_highlighted": true
    }
  ],
  "meta": {
    "total": 12,
    "active": 10,
    "highlighted": 4,
    "as_of": "2026-12-07"
  }
}
```

- `years_of_service`: completed years, 1 decimal place, `0` for a future joining date.
- `meta` counts are for the whole table, whatever `filter` is, so the app's summary stays stable while filtering.

### `GET /api/health`

`{"status": "ok"}`.

### Errors

Always `{"message": "..."}` with a matching status code (Laravel's default JSON error format).

## 5. Flutter app

One screen, **Employees**:

- **Summary row:** Total · Active · 5+ years (highlighted).
- **Filter chips:** All · Highlighted · Active · Inactive. Filtering happens on the device, so it's instant (the list is small).
- **Employee card:** name, designation · department, joining date, years of service, Active/Inactive status.
- **Highlight:** green background and green border, plus a "5+ yrs" badge with an icon, so the meaning doesn't depend on colour alone.
- **A legend** explaining the green highlight.
- **States:** loading spinner; error with a Retry button; empty message; pull to refresh.
- **Server address:** `--dart-define=API_BASE_URL=...`, default `http://10.0.2.2:8000` (Android emulator → laptop).

## 6. Out of scope

Login, creating/editing/deleting employees, pagination. The data is seeded.

## 7. Acceptance criteria

1. `GET /api/employees` returns all seeded employees with `is_highlighted` computed by the rule in section 2.
2. All five boundary cases in section 2 hold, covered by automated tests.
3. The app lists every employee, and exactly the highlighted ones are green with a "5+ yrs" badge.
4. The app shows loading, error (with Retry) and empty states.
5. A reviewer can run backend and app by following the README.
6. Backend and app tests pass in CI.

## 8. How AI is used

See `AI_WORKFLOW.md`: the spec is written and reviewed first; code is generated against it; every generated file is reviewed and tested before it's committed.
