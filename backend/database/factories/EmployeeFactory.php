<?php

namespace Database\Factories;

use App\Models\Employee;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Employee>
 */
class EmployeeFactory extends Factory
{
    protected $model = Employee::class;

    public function definition(): array
    {
        return [
            'employee_code' => 'EMP-'.$this->faker->unique()->numerify('####'),
            'name' => $this->faker->name(),
            'email' => $this->faker->unique()->safeEmail(),
            'designation' => $this->faker->randomElement(['Stylist', 'Therapist', 'Manager', 'Receptionist']),
            'department' => $this->faker->randomElement(['Styling', 'Wellness', 'Operations', 'Front Office']),
            'date_of_joining' => $this->faker->dateTimeBetween('-12 years', '-1 month')->format('Y-m-d'),
            'is_active' => true,
        ];
    }

    public function inactive(): static
    {
        return $this->state(fn () => ['is_active' => false]);
    }

    /** Joined on an exact date (Y-m-d). */
    public function joinedOn(string $date): static
    {
        return $this->state(fn () => ['date_of_joining' => $date]);
    }
}
