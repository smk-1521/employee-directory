<?php

namespace Tests\Unit;

use App\Models\Employee;
use Carbon\CarbonImmutable;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/**
 * The boundary cases from SPEC.md section 2, checked on a fixed "today".
 */
class EmployeeHighlightRuleTest extends TestCase
{
    private const TODAY = '2026-12-07';

    private function employee(string $joined, bool $active = true): Employee
    {
        return new Employee(['date_of_joining' => $joined, 'is_active' => $active]);
    }

    public static function boundaryCases(): array
    {
        return [
            'exactly 5 years ago today' => ['2021-12-07', true, false],
            '5 years and 1 day ago' => ['2021-12-06', true, true],
            '8 years ago but inactive' => ['2018-12-07', false, false],
            '2 years ago' => ['2024-12-07', true, false],
            'joins in the future' => ['2027-01-01', true, false],
        ];
    }

    #[DataProvider('boundaryCases')]
    public function test_highlight_rule(string $joined, bool $active, bool $expected): void
    {
        $today = CarbonImmutable::parse(self::TODAY);

        $this->assertSame($expected, $this->employee($joined, $active)->isLongServingActive($today));
    }

    public function test_leap_day_joiner_is_not_highlighted_before_completing_five_years(): void
    {
        // Joined 29 Feb 2020; on 28 Feb 2025 the cutoff is 28 Feb 2020, so not yet.
        $employee = $this->employee('2020-02-29');

        $this->assertFalse($employee->isLongServingActive(CarbonImmutable::parse('2025-02-28')));
        $this->assertTrue($employee->isLongServingActive(CarbonImmutable::parse('2025-03-01')));
    }

    public function test_years_of_service_rounds_down_and_never_goes_negative(): void
    {
        $today = CarbonImmutable::parse(self::TODAY);

        $this->assertSame(0.0, $this->employee('2027-01-01')->yearsOfService($today));
        $this->assertSame(0.0, $this->employee(self::TODAY)->yearsOfService($today));
        // One day short of 5 years must not round up to 5.0.
        $this->assertSame(4.9, $this->employee('2021-12-08')->yearsOfService($today));
        $this->assertSame(8.0, $this->employee('2018-12-07')->yearsOfService($today));
    }
}
