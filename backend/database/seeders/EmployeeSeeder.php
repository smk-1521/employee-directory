<?php

namespace Database\Seeders;

use App\Models\Employee;
use Illuminate\Database\Seeder;

/**
 * 12 sample employees. Joining dates are relative to the day the seeder
 * runs, so the boundary cases in SPEC.md section 2 hold whenever it runs.
 *
 * Expected highlighted (active AND more than 5 years):
 * Aarav Sharma, Arjun Menon, Divya Iyer, Priya Nair.
 */
class EmployeeSeeder extends Seeder
{
    public function run(): void
    {
        $today = Employee::today();

        $rows = [
            // [name, designation, department, joined, active]
            ['Aarav Sharma', 'Salon Manager', 'Operations', $today->subYears(9)->subMonths(3), true],    // highlighted
            ['Priya Nair', 'Senior Stylist', 'Styling', $today->subYears(7), true],                      // highlighted
            ['Rahul Verma', 'Spa Therapist', 'Wellness', $today->subYears(6)->subMonths(2), false],      // inactive
            ['Divya Iyer', 'Front Desk Lead', 'Front Office', $today->subYearsNoOverflow(5)->subDay(), true], // 5 years + 1 day: highlighted
            ['Karthik Reddy', 'Hair Colourist', 'Styling', $today->subYearsNoOverflow(5), true],         // exactly 5 years: not highlighted
            ['Sneha Patel', 'Nail Technician', 'Beauty', $today->subYears(4)->subMonths(11), true],      // under 5 years
            ['Arjun Menon', 'Accountant', 'Finance', $today->subYears(12), true],                        // highlighted
            ['Meera Krishnan', 'Makeup Artist', 'Beauty', $today->subYears(3), true],
            ['Vikram Singh', 'Barber', 'Grooming', $today->subYears(8), false],                          // inactive
            ['Ananya Das', 'Marketing Executive', 'Marketing', $today->subYears(1)->subMonths(6), true],
            ['Rohan Gupta', 'Junior Stylist', 'Styling', $today->subMonths(2), true],
            ['Lakshmi Rao', 'Trainee Therapist', 'Wellness', $today->addDays(14), true],                 // joins in 2 weeks
        ];

        foreach ($rows as $i => [$name, $designation, $department, $joined, $active]) {
            Employee::updateOrCreate(
                ['employee_code' => sprintf('EMP-%04d', $i + 1)],
                [
                    'name' => $name,
                    'email' => strtolower(str_replace(' ', '.', $name)).'@example.com',
                    'designation' => $designation,
                    'department' => $department,
                    'date_of_joining' => $joined->toDateString(),
                    'is_active' => $active,
                ],
            );
        }
    }
}
