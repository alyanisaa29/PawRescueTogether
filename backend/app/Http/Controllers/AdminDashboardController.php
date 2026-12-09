<?php

namespace App\Http\Controllers;

use App\Models\Report;
use App\Models\Shelter;
use App\Models\User;

class AdminDashboardController extends Controller
{
    public function index()
    {
        $totalUsers = User::where('role', '!=', 'admin')->count();

        $totalReports = Report::count();

        $newReports = Report::where('status', 'New')->count();

        $inProgressReports = Report::where('status', 'Rescue in Progress')->count();

        $rescuedReports = Report::where('status', 'Rescued')->count();

        $totalShelters = Shelter::count();

        $recentReports = Report::with('user')
            ->latest('reported_at')
            ->take(5)
            ->get();

        return view('admin.dashboard', compact(
            'totalUsers',
            'totalReports',
            'newReports',
            'inProgressReports',
            'rescuedReports',
            'totalShelters',
            'recentReports'
        ));
    }
}
