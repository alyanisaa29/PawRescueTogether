<?php

namespace App\Http\Controllers;

use App\Models\Report;
use Illuminate\Http\Request;

class AdminReportController extends Controller
{
    // Display all animal reports
    public function index(Request $request)
    {
        $query = Report::query();

        // Search by animal type, category or description
        if ($request->filled('search')) {
            $search = $request->search;

            $query->where(function ($q) use ($search) {
                $q->where('animal_type', 'like', "%{$search}%")
                  ->orWhere('category', 'like', "%{$search}%")
                  ->orWhere('description', 'like', "%{$search}%");
            });
        }

        // Filter by animal type
        if ($request->filled('animal_type')) {
            $query->where('animal_type', $request->animal_type);
        }

        // Filter by category
        if ($request->filled('category')) {
            $query->where('category', $request->category);
        }

        // Filter by report status
        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        $reports = $query->latest()->paginate(10)->withQueryString();

        // Get available filter options from the database
        $animalTypes = Report::select('animal_type')
            ->distinct()
            ->whereNotNull('animal_type')
            ->pluck('animal_type');

        $categories = Report::select('category')
            ->distinct()
            ->whereNotNull('category')
            ->pluck('category');

        return view('admin.reports.index', compact(
            'reports',
            'animalTypes',
            'categories'
        ));
    }

    // Display one report
    public function show($id)
    {
        $report = Report::findOrFail($id);

        return view('admin.reports.show', compact('report'));
    }

    // Update report status
    public function updateStatus(Request $request, $id)
    {
        $request->validate([
            'status' => 'required|in:New,In Progress,Resolved',
        ]);

        $report = Report::findOrFail($id);

        $report->status = $request->status;
        $report->save();

        return redirect()
            ->route('admin.reports.show', $report->id)
            ->with('success', 'Report status updated successfully.');
    }

    // Delete report
    public function destroy($id)
    {
        $report = Report::findOrFail($id);

        $report->delete();

        return redirect()
            ->route('admin.reports.index')
            ->with('success', 'Report deleted successfully.');
    }
}
