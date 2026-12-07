# How AI was used

I built this with **Claude** as an AI coding agent, following a specification-driven workflow: the spec came first, the code was generated against it, and I reviewed and tested every part before committing.

## The workflow

1. **Spec first.** Before any code, I wrote [SPEC.md](SPEC.md) with the agent. It pins down the one rule that matters ("active and more than 5 years") precisely enough to test: what "today" means, whether exactly 5 years counts, and what happens to future joiners and leap-day joiners.
2. **Review the spec.** I read it and agreed the decisions before any code was written: the server decides the highlight, the seed data is relative to today, and green is paired with a badge.
3. **Generate against the spec.** The agent wrote the backend first (model, rule, migration, seeder, API), then the Flutter app, each file tied to a section of the spec.
4. **Tests from the spec's tables.** The edge-case table in SPEC.md section 2 became the unit tests one-to-one, so the tests check the spec rather than the code's own idea of itself.
5. **Run and verify.** I ran the backend and app locally, checked the 4 expected employees were green, and CI runs both test suites on every push.

## Example prompts

> Write a spec for an employee directory: Laravel API + Flutter app. Employees who are active and have completed more than 5 years must be highlighted green. Define the rule precisely, including edge cases, before any code.

> Implement the Employee model from SPEC.md section 2. Keep the rule in one place so the per-employee check and the database query can't disagree.

> Turn the edge-case table in SPEC.md section 2 into PHPUnit tests on a fixed date.

## What I checked and changed

The agent's output was a starting point, not the answer. Things I questioned or changed:

- **Laravel version.** The latest Laravel needs PHP 8.3, but XAMPP commonly ships 8.2. We moved to Laravel 12 (PHP 8.2+) so reviewers can run it.
- **Rounding.** Rounding years of service to the nearest 0.1 would show "5.0 yrs" on someone 4.96 years in, on a card that isn't green, which looks like a bug. It now rounds down.
- **Leap years.** A plain "minus 5 years" from 29 February can roll into March and highlight someone a day early. The code uses `subYearsNoOverflow`, with a test.
- **One rule, two uses.** The per-employee check and the database filter could easily drift apart if written separately. Both use `highlightCutoff()`, and the feature tests check the API flags and the `?filter=highlighted` result against the same cases.
- **Seed data that ages.** Fixed dates would make the boundary cases wrong next year. The seeder now builds dates relative to today.

## Understanding the code

I can explain every file. The parts most worth walking through:

| Question | Where |
|---|---|
| Where is the highlight rule? | `backend/app/Models/Employee.php`: `highlightCutoff()`, `isLongServingActive()`, `scopeLongServingActive()` |
| Why is exactly 5 years not green? | The task says "more than 5 years", so the comparison is strictly less than (`lt`) |
| How does the app know who is green? | It reads `is_highlighted` from the API; `EmployeeCard` styles it |
| How are the edge cases proven? | `backend/tests/Unit/EmployeeHighlightRuleTest.php` |
