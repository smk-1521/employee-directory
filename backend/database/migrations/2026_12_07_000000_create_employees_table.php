<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('employees', function (Blueprint $table) {
            $table->id();
            $table->string('employee_code')->unique();
            $table->string('name');
            $table->string('email')->unique();
            $table->string('designation');
            $table->string('department');
            $table->date('date_of_joining');
            $table->boolean('is_active')->default(true);
            $table->timestamps();

            // The highlight query filters on both columns.
            $table->index(['is_active', 'date_of_joining']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('employees');
    }
};
