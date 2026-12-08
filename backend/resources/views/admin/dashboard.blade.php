<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard | Paw Rescue Together</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, sans-serif;
            background: #f4f7f5;
            color: #26352d;
        }

        .navbar {
            background: #276749;
            color: white;
            padding: 18px 35px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .navbar h2 {
            margin: 0;
        }

        .logout-button {
            background: white;
            color: #276749;
            border: none;
            padding: 10px 18px;
            border-radius: 6px;
            cursor: pointer;
            font-weight: bold;
        }

        .container {
            padding: 30px 35px;
        }

        .welcome {
            margin-bottom: 25px;
        }

        .welcome h1 {
            margin-bottom: 8px;
        }

        .stats {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 20px;
            margin-bottom: 35px;
        }

        .stat-card {
            background: white;
            padding: 25px;
            border-radius: 10px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.06);
        }

        .stat-card h3 {
            font-size: 15px;
            color: #68756d;
            margin-top: 0;
        }

        .stat-card p {
            font-size: 32px;
            font-weight: bold;
            margin-bottom: 0;
            color: #276749;
        }

        .section {
            background: white;
            padding: 25px;
            border-radius: 10px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.06);
        }

        .section h2 {
            margin-top: 0;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        th, td {
            padding: 13px;
            text-align: left;
            border-bottom: 1px solid #e5eae6;
        }

        th {
            background: #f0f5f1;
        }

        .status {
            background: #e5f3e9;
            color: #276749;
            padding: 5px 10px;
            border-radius: 15px;
            font-size: 12px;
        }

        .empty {
            text-align: center;
            color: #777;
            padding: 25px;
        }

        @media (max-width: 850px) {
            .stats {
                grid-template-columns: repeat(2, 1fr);
            }

            .container {
                padding: 20px;
            }
        }

        @media (max-width: 500px) {
            .stats {
                grid-template-columns: 1fr;
            }

            .navbar {
                padding: 15px;
            }

            .section {
                overflow-x: auto;
            }
        }
    </style>
</head>

<body>

    <div class="navbar">
        <h2>🐾 Paw Rescue Together</h2>

        <a href="{{ route('admin.reports.index') }}"
            style="color: white; margin-right: 20px; text-decoration: none;">
            Manage Reports
        </a>

        <form method="POST" action="{{ route('admin.logout') }}">
            @csrf
            <button type="submit" class="logout-button">Logout</button>
        </form>
    </div>

    <div class="container">

        <div class="welcome">
            <h1>Admin Dashboard</h1>
            <p>Welcome back, {{ Auth::user()->name }}!</p>
        </div>

        <!-- Dashboard Statistics -->
        <div class="stats">

            <div class="stat-card">
                <h3>Total Reports</h3>
                <p>{{ $totalReports }}</p>
            </div>

            <div class="stat-card">
                <h3>New Reports</h3>
                <p>{{ $newReports }}</p>
            </div>

            <div class="stat-card">
                <h3>In Progress</h3>
                <p>{{ $inProgressReports }}</p>
            </div>

            <div class="stat-card">
                <h3>Resolved Reports</h3>
                <p>{{ $resolvedReports }}</p>
            </div>

        </div>

        <!-- Recent Reports -->
        <div class="section">

            <h2>Recent Animal Reports</h2>

            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Animal Type</th>
                        <th>Category</th>
                        <th>Reported Date</th>
                        <th>Status</th>
                    </tr>
                </thead>

                <tbody>
                    @forelse ($recentReports as $report)
                        <tr>
                            <td>{{ $report->id }}</td>
                            <td>{{ $report->animal_type }}</td>
                            <td>{{ $report->category }}</td>
                            <td>{{ $report->reported_at }}</td>
                            <td>
                                <span class="status">
                                    {{ $report->status }}
                                </span>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="5" class="empty">
                                No animal reports available yet.
                            </td>
                        </tr>
                    @endforelse
                </tbody>
            </table>

        </div>

    </div>

</body>
</html>
