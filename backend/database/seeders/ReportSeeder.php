<?php

namespace Database\Seeders;

use App\Models\Report;
use App\Models\User;
use Illuminate\Database\Seeder;

class ReportSeeder extends Seeder
{
    // Sample animal reports from Member 1 and Member 2
    public function run(): void
    {
        $member1 = User::where('username', 'member1')->first();
        $member2 = User::where('username', 'member2')->first();

        $reports = [
            [
                'user' => $member1,
                'animal_type' => 'Dog',
                'category' => 'Injured',
                'description' => 'Stray dog with an injured back leg near the market entrance.',
                'latitude' => 2.3115000,
                'longitude' => 102.3218000,
                'user_agent' => 'PawRescue/1.0 (Android 15; Samsung SM-A556E)',
                'reported_at' => now()->subDays(6)->setTime(9, 15),
                'status' => 'Rescued',
            ],
            [
                'user' => $member1,
                'animal_type' => 'Cat',
                'category' => 'Trapped',
                'description' => 'Kitten stuck inside a drain beside the bus stop. Crying loudly.',
                'latitude' => 2.3058000,
                'longitude' => 102.4296000,
                'user_agent' => 'PawRescue/1.0 (Android 15; Samsung SM-A556E)',
                'reported_at' => now()->subDays(4)->setTime(14, 30),
                'status' => 'Rescue in Progress',
            ],
            [
                'user' => $member2,
                'animal_type' => 'Cat',
                'category' => 'Abandoned',
                'description' => 'Three kittens left in a box in front of the surau.',
                'latitude' => 2.2214000,
                'longitude' => 102.4528000,
                'user_agent' => 'PawRescue/1.0 (Android 14; Xiaomi Redmi Note 13)',
                'reported_at' => now()->subDays(3)->setTime(18, 5),
                'status' => 'New',
            ],
            [
                'user' => $member2,
                'animal_type' => 'Bird',
                'category' => 'Injured',
                'description' => 'Pigeon with a broken wing at the college car park.',
                'latitude' => 2.2240000,
                'longitude' => 102.4561000,
                'user_agent' => 'PawRescue/1.0 (Android 14; Xiaomi Redmi Note 13)',
                'reported_at' => now()->subDays(2)->setTime(8, 40),
                'status' => 'Rescue in Progress',
            ],
            [
                'user' => $member1,
                'animal_type' => 'Wildlife',
                'category' => 'Trapped',
                'description' => 'Monitor lizard caught in a fishing net near the river.',
                'latitude' => 2.2685000,
                'longitude' => 102.3004000,
                'user_agent' => 'PawRescue/1.0 (Android 15; Samsung SM-A556E)',
                'reported_at' => now()->subDay()->setTime(16, 20),
                'status' => 'New',
            ],
            [
                'user' => $member2,
                'animal_type' => 'Dog',
                'category' => 'Lost Pet',
                'description' => 'Brown puppy with a red collar walking alone near the school.',
                'latitude' => 2.1502000,
                'longitude' => 102.4310000,
                'user_agent' => 'PawRescue/1.0 (Android 14; Xiaomi Redmi Note 13)',
                'reported_at' => now()->setTime(7, 50),
                'status' => 'New',
            ],
            [
                'user' => $member1,
                'animal_type' => 'Dog',
                'category' => 'Suspected Cruelty',
                'description' => 'Dog tied up under the sun without water for the whole day.',
                'latitude' => 2.3141000,
                'longitude' => 102.3189000,
                'user_agent' => 'PawRescue/1.0 (Android 15; Samsung SM-A556E)',
                'reported_at' => now()->subDays(5)->setTime(12, 10),
                'status' => 'Rescued',
            ],
        ];

        foreach ($reports as $data) {
            $user = $data['user'];
            unset($data['user']);

            // Same description = same sample report, so running the seeder again won't duplicate it
            Report::updateOrCreate(
                ['description' => $data['description']],
                array_merge($data, ['user_id' => $user?->id])
            );
        }
    }
}
