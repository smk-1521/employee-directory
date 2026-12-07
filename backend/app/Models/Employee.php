<?php

namespace App\Models;

use Carbon\CarbonImmutable;
use Carbon\CarbonInterface;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

/**
 * An employee of the organisation.
 *
 * The highlight rule (SPEC.md, section 2) lives here and nowhere else:
 * an employee is highlighted when they are active AND joined strictly
 * before "today minus 5 years". The instance method and the query scope
 * both use highlightCutoff(), so they can never disagree.
 *
 * @property string $employee_code
 * @property string $name
 * @property string $email
 * @property string $designation
 * @property string $department
 * @property \Illuminate\Support\Carbon $date_of_joining
 * @property bool $is_active
 */
class Employee extends Model
{
    /** @use HasFactory<\Database\Factories\EmployeeFactory> */
    use HasFactory;

    /** "More than 5 years" with the organisation. */
    public const HIGHLIGHT_MIN_YEARS = 5;

    protected $fillable = [
        'employee_code',
        'name',
        'email',
        'designation',
        'department',
        'date_of_joining',
        'is_active',
    ];

    protected function casts(): array
    {
        return [
            'date_of_joining' => 'date',
            'is_active' => 'boolean',
        ];
    }

    /**
     * Today's date (midnight, app timezone), or the given day for tests.
     */
    public static function today(?CarbonInterface $today = null): CarbonImmutable
    {
        return CarbonImmutable::instance($today ?? now())->startOfDay();
    }

    /**
     * Employees who joined strictly before this date have completed more
     * than 5 years. "NoOverflow" keeps 29 February from rolling into March.
     */
    public static function highlightCutoff(?CarbonInterface $today = null): CarbonImmutable
    {
        return self::today($today)->subYearsNoOverflow(self::HIGHLIGHT_MIN_YEARS);
    }

    /**
     * Active AND more than 5 years with the organisation.
     */
    public function isLongServingActive(?CarbonInterface $today = null): bool
    {
        return $this->is_active
            && $this->date_of_joining->lt(self::highlightCutoff($today));
    }

    /**
     * Completed years of service, rounded DOWN to one decimal place, so
     * 4.96 years shows as 4.9 and never as a misleading "5.0".
     * A future joining date counts as 0.
     */
    public function yearsOfService(?CarbonInterface $today = null): float
    {
        $today = self::today($today);
        $joined = CarbonImmutable::instance($this->date_of_joining)->startOfDay();

        if ($joined->gte($today)) {
            return 0.0;
        }

        $days = ($today->getTimestamp() - $joined->getTimestamp()) / 86400;

        return floor($days / 365.2425 * 10) / 10;
    }

    /** Same rule as isLongServingActive(), run by the database. */
    public function scopeLongServingActive(Builder $query, ?CarbonInterface $today = null): void
    {
        $query->where('is_active', true)
            ->whereDate('date_of_joining', '<', self::highlightCutoff($today)->toDateString());
    }

    public function scopeActive(Builder $query): void
    {
        $query->where('is_active', true);
    }

    public function scopeInactive(Builder $query): void
    {
        $query->where('is_active', false);
    }
}
