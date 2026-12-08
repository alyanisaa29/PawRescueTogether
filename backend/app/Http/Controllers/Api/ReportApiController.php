<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Report;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class ReportApiController extends Controller
{
    // Submit a new animal report
    public function store(Request $request)
    {
        $validated = $request->validate([
            'animal_type' => 'required|string|max:100',
            'category' => 'required|string|max:100',
            'description' => 'required|string',
            'photo' => 'nullable|image|mimes:jpg,jpeg,png,webp|max:5120',
            'latitude' => 'nullable|numeric|between:-90,90',
            'longitude' => 'nullable|numeric|between:-180,180',
        ]);

        $photoPath = null;

        // Save uploaded photo
        if ($request->hasFile('photo')) {
            $photoPath = $request->file('photo')
                ->store('reports', 'public');
        }

        $report = Report::create([
            'user_id' => $request->user()?->id,
            'animal_type' => $validated['animal_type'],
            'category' => $validated['category'],
            'description' => $validated['description'],
            'photo_path' => $photoPath,
            'latitude' => $validated['latitude'] ?? null,
            'longitude' => $validated['longitude'] ?? null,
            'user_agent' => $request->userAgent(),
            'reported_at' => now(),
            'status' => 'New',
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Animal report submitted successfully.',
            'data' => array_merge($report->toArray(), [
                'photo_url' => $report->photo_path
                    ? asset('storage/' . $report->photo_path)
                    : null,
        ]),
        ], 201);
    }

    // Retrieve all animal reports
    public function index()
    {
        $reports = Report::latest()
            ->paginate(10);

        return response()->json([
            'success' => true,
            'data' => $reports,
        ]);
    }

    // Retrieve one animal report
    public function show($id)
    {
        $report = Report::find($id);

        if (!$report) {
            return response()->json([
                'success' => false,
                'message' => 'Report not found.',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => array_merge($report->toArray(), [
                'photo_url' => $report->photo_path
                    ? asset('storage/' . $report->photo_path)
                    : null,
            ]),
        ]);
    }
}
