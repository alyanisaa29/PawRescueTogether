<!DOCTYPE html>
<html lang="en">
<head>
    @include('admin.partials.head')
    <title>Admin Dashboard | Paw Rescue</title>
</head>

<body>

    @include('admin.partials.navbar')

    <div class="container">

        <div class="page-header">
            <div>
                <h1>Admin Dashboard</h1>
                <p>Welcome back, {{ Auth::user()->name }}!</p>
            </div>

            <a class="btn" href="{{ route('admin.reports.index') }}">Manage Reports</a>
        </div>

        <!-- Dashboard Statistics -->
        <div class="stats">

            <div class="stat-card">
                <h3>Total Users</h3>
                <p>{{ $totalUsers }}</p>
            </div>

            <div class="stat-card">
                <h3>Total Reports</h3>
                <p>{{ $totalReports }}</p>
            </div>

            <div class="stat-card pink">
                <h3>New Cases</h3>
                <p>{{ $newReports }}</p>
            </div>

            <div class="stat-card yellow">
                <h3>Rescue in Progress</h3>
                <p>{{ $inProgressReports }}</p>
            </div>

            <div class="stat-card mint">
                <h3>Animals Rescued</h3>
                <p>{{ $rescuedReports }}</p>
            </div>

            <div class="stat-card">
                <h3>Shelters / Rescue Centres</h3>
                <p>{{ $totalShelters }}</p>
            </div>

        </div>

        <!-- Recent Reports -->
        <div class="card">

            <h2>Recent Animal Reports</h2>

            <div class="table-wrap">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>User</th>
                            <th>Animal Type</th>
                            <th>Category</th>
                            <th>Reported Date</th>
                            <th>Status</th>
                            <th>Action</th>
                        </tr>
                    </thead>

                    <tbody>
                        @forelse ($recentReports as $report)
                            <tr>
                                <td>#{{ $report->id }}</td>
                                <td>{{ $report->user?->username ?? 'Unknown' }}</td>
                                <td>{{ $report->animal_type }}</td>
                                <td>{{ $report->category }}</td>
                                <td>{{ $report->reported_at?->format('d/m/Y h:i A') }}</td>
                                <td>
                                    <span class="status {{ $report->status_class }}">
                                        {{ $report->status }}
                                    </span>
                                </td>
                                <td>
                                    <a class="link" href="{{ route('admin.reports.show', $report->id) }}">View</a>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="7" class="empty">
                                    No animal reports available yet.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>

        </div>

    </div>

</body>
</html>
