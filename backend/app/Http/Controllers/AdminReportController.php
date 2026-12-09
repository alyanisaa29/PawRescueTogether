<?php

namespace App\Http\Controllers;

use App\Models\Report;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class AdminReportController extends Controller
{
    // Display all animal reports
    public function index(Request $request)
    {
        $query = Report::with('user');

        // Search by username, name, animal type, category or description
        if ($request->filled('search')) {
            $search = $request->search;

            $query->where(function ($q) use ($search) {
                $q->where('animal_type', 'like', "%{$search}%")
                  ->orWhere('category', 'like', "%{$search}%")
                  ->orWhere('description', 'like', "%{$search}%")
                  ->orWhereHas('user', function ($userQuery) use ($search) {
                      $userQuery->where('username', 'like', "%{$search}%")
                                ->orWhere('name', 'like', "%{$search}%");
                  });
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

        // Filter by report date
        if ($request->filled('date')) {
            $query->whereDate('reported_at', $request->date);
        }

        // Filter by report status
        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        $reports = $query->latest('reported_at')->paginate(10)->withQueryString();

        // Filter options: the mobile form options plus any other values saved in the database
        $animalTypes = collect(Report::ANIMAL_TYPES)
            ->merge(Report::whereNotNull('animal_type')->distinct()->pluck('animal_type'))
            ->unique()
            ->values();

        $categories = collect(Report::CATEGORIES)
            ->merge(Report::whereNotNull('category')->distinct()->pluck('category'))
            ->unique()
            ->values();

        $statuses = Report::STATUSES;

        return view('admin.reports.index', compact(
            'reports',
            'animalTypes',
            'categories',
            'statuses'
        ));
    }

    // Display one report
    public function show($id)
    {
        $report = Report::with('user')->findOrFail($id);

        $statuses = Report::STATUSES;

        return view('admin.reports.show', compact('report', 'statuses'));
    }

    // Update report status
    public function updateStatus(Request $request, $id)
    {
        $request->validate([
            'status' => ['required', Rule::in(Report::STATUSES)],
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
