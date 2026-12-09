<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    // Change old status names to the ones used in the project brief
    public function up(): void
    {
        DB::table('reports')->where('status', 'In Progress')->update(['status' => 'Rescue in Progress']);
        DB::table('reports')->where('status', 'Resolved')->update(['status' => 'Rescued']);
    }

    public function down(): void
    {
        DB::table('reports')->where('status', 'Rescue in Progress')->update(['status' => 'In Progress']);
        DB::table('reports')->where('status', 'Rescued')->update(['status' => 'Resolved']);
    }
};
