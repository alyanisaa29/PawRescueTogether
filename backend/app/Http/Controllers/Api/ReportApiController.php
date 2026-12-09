<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Report;
use Illuminate\Http\Request;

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

        // Find the logged-in user from the app's Bearer token (Sanctum)
        $user = auth('sanctum')->user();

        $report = Report::create([
            'user_id' => $user?->id,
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
            'data' => $this->formatReport($report->load('user')),
        ], 201);
    }

    // Retrieve all animal reports (used by the mobile map)
    public function index()
    {
        $reports = Report::with('user')
            ->latest('reported_at')
            ->get()
            ->map(fn (Report $report) => $this->formatReport($report));

        return response()->json([
            'success' => true,
            'total' => $reports->count(),
            'data' => $reports,
        ]);
    }

    // Retrieve one animal report
    public function show($id)
    {
        $report = Report::with('user')->find($id);

        if (!$report) {
            return response()->json([
                'success' => false,
                'message' => 'Report not found.',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $this->formatReport($report),
        ]);
    }

    // Report fields sent to the mobile app
    private function formatReport(Report $report): array
    {
        return [
            'id' => $report->id,
            'user_id' => $report->user_id,
            'reported_by' => $report->user?->name,
            'username' => $report->user?->username,
            'animal_type' => $report->animal_type,
            'category' => $report->category,
            'description' => $report->description,
            'status' => $report->status,
            'latitude' => $report->latitude !== null ? (float) $report->latitude : null,
            'longitude' => $report->longitude !== null ? (float) $report->longitude : null,
            'user_agent' => $report->user_agent,
            'reported_at' => $report->reported_at?->format('Y-m-d H:i:s'),
            'photo_url' => $report->photo_path
                ? asset('storage/' . $report->photo_path)
                : null,
            'updated_at' => $report->updated_at?->format('Y-m-d H:i:s'),
        ];
    }
}
