<?php

namespace Database\Seeders;

use App\Models\Shelter;
use Illuminate\Database\Seeder;

class ShelterSeeder extends Seeder
{
    // Sample shelter / rescue centre information
    public function run(): void
    {
        $shelters = [
            [
                'name' => 'Jasin Animal Shelter (Sample)',
                'address' => 'Jalan Kemuning, 77000 Jasin, Melaka',
                'phone' => '06-529 0001',
                'latitude' => 2.3090000,
                'longitude' => 102.4310000,
            ],
            [
                'name' => 'Merlimau Stray Rescue Centre (Sample)',
                'address' => 'Jalan Merlimau Utama, 77300 Merlimau, Melaka',
                'phone' => '06-263 0002',
                'latitude' => 2.1480000,
                'longitude' => 102.4280000,
            ],
            [
                'name' => 'Ayer Keroh Wildlife Rescue Team (Sample)',
                'address' => 'Jalan Ayer Keroh Lama, 75450 Ayer Keroh, Melaka',
                'phone' => '06-232 0003',
                'latitude' => 2.2730000,
                'longitude' => 102.2950000,
            ],
        ];

        foreach ($shelters as $shelter) {
            Shelter::updateOrCreate(['name' => $shelter['name']], $shelter);
        }
    }
}
