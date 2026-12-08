<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Reports | Paw Rescue Together</title>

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
            padding: 18px 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .navbar h2 {
            margin: 0;
        }

        .navbar a {
            color: white;
            text-decoration: none;
            margin-left: 20px;
        }

        .container {
            padding: 30px;
        }

        .top-section {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
        }

        .back-link {
            color: #276749;
            text-decoration: none;
            font-weight: bold;
        }

        .filter-box, .table-box {
            background: white;
            padding: 22px;
            border-radius: 10px;
            margin-top: 22px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.05);
        }

        .filters {
            display: grid;
            grid-template-columns: 2fr 1fr 1fr 1fr auto auto;
            gap: 10px;
        }

        input, select {
            width: 100%;
            padding: 11px;
            border: 1px solid #d5ded8;
            border-radius: 6px;
        }

        button, .reset-button {
            padding: 11px 16px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            text-decoration: none;
            text-align: center;
            font-weight: bold;
        }

        .search-button {
            background: #276749;
            color: white;
        }

        .reset-button {
            background: #e5eae6;
            color: #26352d;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            min-width: 750px;
        }

        th, td {
            padding: 14px;
            text-align: left;
            border-bottom: 1px solid #e5eae6;
        }

        th {
            background: #f0f5f1;
        }

        .status {
            display: inline-block;
            padding: 6px 10px;
            border-radius: 15px;
            background: #e5f3e9;
            color: #276749;
            font-size: 12px;
        }

        .view-button {
            color: #276749;
            font-weight: bold;
            text-decoration: none;
        }

        .message {
            padding: 12px;
            background: #e5f3e9;
            color: #276749;
            border-radius: 6px;
            margin-top: 15px;
        }

        .empty {
            text-align: center;
            padding: 25px;
            color: #777;
        }

        .pagination {
            margin-top: 20px;
        }

        @media (max-width: 900px) {
            .filters {
                grid-template-columns: 1fr 1fr;
            }

            .container {
                padding: 18px;
            }
        }

        @media (max-width: 500px) {
            .filters {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>

<body>

    <div class="navbar">
        <h2>🐾 Paw Rescue Together</h2>
        <div>
            <a href="{{ route('admin.dashboard') }}">Dashboard</a>
            <a href="{{ route('admin.reports.index') }}">Reports</a>
        </div>
    </div>

    <div class="container">

        <div class="top-section">
            <div>
                <h1>Manage Animal Reports</h1>
                <p>View and manage reports submitted by users.</p>
            </div>

            <a class="back-link" href="{{ route('admin.dashboard') }}">
                ← Back to Dashboard
            </a>
        </div>

        @if (session('success'))
            <div class="message">{{ session('success') }}</div>
        @endif

        <div class="filter-box">
            <h3>Search and Filter Reports</h3>

            <form method="GET" action="{{ route('admin.reports.index') }}">
                <div class="filters">

                    <input
                        type="text"
                        name="search"
                        placeholder="Search animal, category or description..."
                        value="{{ request('search') }}"
                    >

                    <select name="animal_type">
                        <option value="">All Animal Types</option>
                        @foreach ($animalTypes as $type)
                            <option value="{{ $type }}"
                                {{ request('animal_type') == $type ? 'selected' : '' }}>
                                {{ $type }}
                            </option>
                        @endforeach
                    </select>

                    <select name="category">
                        <option value="">All Categories</option>
                        @foreach ($categories as $category)
                            <option value="{{ $category }}"
                                {{ request('category') == $category ? 'selected' : '' }}>
                                {{ $category }}
                            </option>
                        @endforeach
                    </select>

                    <select name="status">
                        <option value="">All Statuses</option>
                        <option value="New" {{ request('status') == 'New' ? 'selected' : '' }}>New</option>
                        <option value="In Progress" {{ request('status') == 'In Progress' ? 'selected' : '' }}>In Progress</option>
                        <option value="Resolved" {{ request('status') == 'Resolved' ? 'selected' : '' }}>Resolved</option>
                    </select>

                    <button type="submit" class="search-button">Apply</button>

                    <a href="{{ route('admin.reports.index') }}" class="reset-button">
                        Reset
                    </a>

                </div>
            </form>
        </div>

        <div class="table-box">
            <h3>All Reports ({{ $reports->total() }})</h3>

            <div style="overflow-x: auto;">
                <table>
                    <thead>
                        <tr>
                            <th>Report ID</th>
                            <th>Animal Type</th>
                            <th>Category</th>
                            <th>Reported Date</th>
                            <th>Status</th>
                            <th>Action</th>
                        </tr>
                    </thead>

                    <tbody>
                        @forelse ($reports as $report)
                            <tr>
                                <td>#{{ $report->id }}</td>
                                <td>{{ $report->animal_type }}</td>
                                <td>{{ $report->category }}</td>
                                <td>{{ $report->reported_at }}</td>
                                <td>
                                    <span class="status">{{ $report->status }}</span>
                                </td>
                                <td>
                                    <a class="view-button"
                                       href="{{ route('admin.reports.show', $report->id) }}">
                                        View Details
                                    </a>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="6" class="empty">
                                    No animal reports found.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>

            <div class="pagination">
                {{ $reports->links() }}
            </div>
        </div>

    </div>

</body>
</html>
