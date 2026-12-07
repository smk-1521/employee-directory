<?php

use App\Http\Controllers\Api\EmployeeController;
use Illuminate\Support\Facades\Route;

// Laravel adds the /api prefix to every route in this file.

Route::get('/health', fn () => ['status' => 'ok']);

Route::get('/employees', [EmployeeController::class, 'index']);
