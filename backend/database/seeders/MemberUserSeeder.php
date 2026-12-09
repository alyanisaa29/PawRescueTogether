<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;

class MemberUserSeeder extends Seeder
{
    // Normal user accounts for logging in on the mobile app
    public function run(): void
    {
        User::updateOrCreate(
            ['email' => 'member1@pawrescue.com'],
            [
                'name' => 'Member 1',
                'username' => 'member1',
                'password' => 'Member123!',
                'role' => 'user',
                'email_verified_at' => now(),
            ]
        );

        User::updateOrCreate(
            ['email' => 'member2@pawrescue.com'],
            [
                'name' => 'Member 2',
                'username' => 'member2',
                'password' => 'Member123!',
                'role' => 'user',
                'email_verified_at' => now(),
            ]
        );
    }
}
