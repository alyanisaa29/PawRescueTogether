<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Shelter;

class ShelterApiController extends Controller
{
    // Retrieve all shelters and rescue centres
    public function index()
    {
        $shelters = Shelter::orderBy('name')
            ->get()
            ->map(fn (Shelter $shelter) => [
                'id' => $shelter->id,
                'name' => $shelter->name,
                'address' => $shelter->address,
                'phone' => $shelter->phone,
                'latitude' => $shelter->latitude !== null ? (float) $shelter->latitude : null,
                'longitude' => $shelter->longitude !== null ? (float) $shelter->longitude : null,
            ]);

        return response()->json([
            'success' => true,
            'total' => $shelters->count(),
            'data' => $shelters,
        ]);
    }
}
