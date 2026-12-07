<?php

namespace Tests\Feature;

use App\Models\Employee;
use Database\Seeders\EmployeeSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class EmployeeApiTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        // Freeze "today" so the dates below mean the same thing on every run.
        $this->travelTo(now()->setDate(2026, 12, 7)->setTime(10, 0));
    }

    private function seedBoundaryCases(): void
    {
        Employee::factory()->create(['name' => 'Exactly Five', 'date_of_joining' => '2021-12-07']);
        Employee::factory()->create(['name' => 'Five Plus One Day', 'date_of_joining' => '2021-12-06']);
        Employee::factory()->inactive()->create(['name' => 'Inactive Veteran', 'date_of_joining' => '2018-12-07']);
        Employee::factory()->create(['name' => 'Two Years', 'date_of_joining' => '2024-12-07']);
        Employee::factory()->create(['name' => 'Future Joiner', 'date_of_joining' => '2027-01-01']);
    }

    public function test_it_lists_every_employee_sorted_by_name_with_the_spec_shape(): void
    {
        $this->seedBoundaryCases();

        $response = $this->getJson('/api/employees');

        $response->assertOk()
            ->assertJsonCount(5, 'data')
            ->assertJsonStructure([
                'data' => [[
                    'id', 'employee_code', 'name', 'email', 'designation', 'department',
                    'date_of_joining', 'is_active', 'years_of_service', 'is_highlighted',
                ]],
                'meta' => ['total', 'active', 'highlighted', 'as_of'],
            ])
            ->assertJsonPath('meta.as_of', '2026-12-07');

        $names = array_column($response->json('data'), 'name');
        $sorted = $names;
        sort($sorted);
        $this->assertSame($sorted, $names);
    }

    public function test_only_active_employees_with_more_than_five_years_are_highlighted(): void
    {
        $this->seedBoundaryCases();

        $flags = collect($this->getJson('/api/employees')->json('data'))
            ->pluck('is_highlighted', 'name')
            ->all();

        $this->assertSame([
            'Exactly Five' => false,
            'Five Plus One Day' => true,
            'Future Joiner' => false,
            'Inactive Veteran' => false,
            'Two Years' => false,
        ], $flags);
    }

    public function test_filters_change_the_list_but_not_the_meta_counts(): void
    {
        $this->seedBoundaryCases();

        $this->getJson('/api/employees?filter=highlighted')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.name', 'Five Plus One Day')
            ->assertJsonPath('meta.total', 5)
            ->assertJsonPath('meta.active', 4)
            ->assertJsonPath('meta.highlighted', 1);

        $this->getJson('/api/employees?filter=inactive')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.name', 'Inactive Veteran');

        $this->getJson('/api/employees?filter=active')->assertOk()->assertJsonCount(4, 'data');
    }

    public function test_an_unknown_filter_is_rejected_with_json(): void
    {
        $this->get('/api/employees?filter=everyone')
            ->assertStatus(422)
            ->assertJsonValidationErrors('filter');
    }

    public function test_the_seeder_highlights_exactly_the_expected_four(): void
    {
        $this->seed(EmployeeSeeder::class);

        $highlighted = collect($this->getJson('/api/employees')->json('data'))
            ->where('is_highlighted', true)
            ->pluck('name')
            ->values()
            ->all();

        $this->assertSame(['Aarav Sharma', 'Arjun Menon', 'Divya Iyer', 'Priya Nair'], $highlighted);
        $this->assertSame(12, Employee::count());
    }

    public function test_health_check(): void
    {
        $this->getJson('/api/health')->assertOk()->assertExactJson(['status' => 'ok']);
    }

    public function test_an_unknown_route_returns_json_404(): void
    {
        $this->get('/api/nope')->assertNotFound()->assertJsonStructure(['message']);
    }
}
