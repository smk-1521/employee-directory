<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * The JSON shape of one employee (SPEC.md, section 4).
 *
 * @mixin \App\Models\Employee
 */
class EmployeeResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'employee_code' => $this->employee_code,
            'name' => $this->name,
            'email' => $this->email,
            'designation' => $this->designation,
            'department' => $this->department,
            'date_of_joining' => $this->date_of_joining->toDateString(),
            'is_active' => $this->is_active,
            'years_of_service' => $this->yearsOfService(),
            'is_highlighted' => $this->isLongServingActive(),
        ];
    }
}
