<?php

namespace App\Http\Controllers;

use App\Models\Report;

class AdminDashboardController extends Controller
{
    public function index()
    {
        $totalReports = Report::count();

        $newReports = Report::where('status', 'New')->count();

        $inProgressReports = Report::where('status', 'In Progress')->count();

        $resolvedReports = Report::where('status', 'Resolved')->count();

        $recentReports = Report::latest()
            ->take(5)
            ->get();

        return view('admin.dashboard', compact(
            'totalReports',
            'newReports',
            'inProgressReports',
            'resolvedReports',
            'recentReports'
        ));
    }
}
