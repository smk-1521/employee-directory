<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\EmployeeResource;
use App\Models\Employee;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class EmployeeController extends Controller
{
    public const FILTERS = ['all', 'highlighted', 'active', 'inactive'];

    /**
     * GET /api/employees?filter=all|highlighted|active|inactive
     *
     * Every employee, sorted by name, each with `is_highlighted` decided
     * by the server. `meta` counts the whole table whatever the filter.
     */
    public function index(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'filter' => ['sometimes', 'string', Rule::in(self::FILTERS)],
        ]);
        $filter = $validated['filter'] ?? 'all';

        $employees = Employee::query()
            ->when($filter === 'highlighted', fn ($q) => $q->longServingActive())
            ->when($filter === 'active', fn ($q) => $q->active())
            ->when($filter === 'inactive', fn ($q) => $q->inactive())
            ->orderBy('name')
            ->get();

        return EmployeeResource::collection($employees)
            ->additional([
                'meta' => [
                    'total' => Employee::count(),
                    'active' => Employee::active()->count(),
                    'highlighted' => Employee::longServingActive()->count(),
                    'as_of' => Employee::today()->toDateString(),
                ],
            ])
            ->response();
    }
}
