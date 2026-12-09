<!DOCTYPE html>
<html lang="en">
<head>
    @include('admin.partials.head')
    <title>Manage Reports | Paw Rescue</title>

    <style>
        .filters {
            display: grid;
            grid-template-columns: 2fr 1fr 1fr 1fr 1fr auto auto;
            gap: 10px;
            align-items: end;
        }

        .filters label {
            font-size: 12px;
            color: var(--paw-ink-soft);
            margin-bottom: 4px;
        }

        .reports-table {
            min-width: 1150px;
            font-size: 13px;
        }

        .reports-table th,
        .reports-table td {
            padding: 10px 8px;
        }

        .user-agent {
            max-width: 160px;
            font-size: 12px;
            color: var(--paw-ink-soft);
            word-break: break-word;
        }

        .description {
            max-width: 200px;
        }

        .photo {
            width: 70px;
            height: 70px;
            object-fit: cover;
            border-radius: 12px;
            border: 2px solid var(--paw-cream);
        }

        .gps a {
            font-size: 12px;
        }

        @media (max-width: 1100px) {
            .filters {
                grid-template-columns: 1fr 1fr 1fr;
            }
        }

        @media (max-width: 600px) {
            .filters {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>

<body>

    @include('admin.partials.navbar')

    <div class="container">

        <div class="page-header">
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

        <div class="card">
            <h3>Search and Filter Reports</h3>

            <form method="GET" action="{{ route('admin.reports.index') }}">
                <div class="filters">

                    <div>
                        <label for="search">Search</label>
                        <input
                            type="text"
                            id="search"
                            name="search"
                            placeholder="Username, animal, category or description..."
                            value="{{ request('search') }}"
                        >
                    </div>

                    <div>
                        <label for="animal_type">Animal Type</label>
                        <select id="animal_type" name="animal_type">
                            <option value="">All Animal Types</option>
                            @foreach ($animalTypes as $type)
                                <option value="{{ $type }}"
                                    {{ request('animal_type') == $type ? 'selected' : '' }}>
                                    {{ $type }}
                                </option>
                            @endforeach
                        </select>
                    </div>

                    <div>
                        <label for="category">Category</label>
                        <select id="category" name="category">
                            <option value="">All Categories</option>
                            @foreach ($categories as $category)
                                <option value="{{ $category }}"
                                    {{ request('category') == $category ? 'selected' : '' }}>
                                    {{ $category }}
                                </option>
                            @endforeach
                        </select>
                    </div>

                    <div>
                        <label for="date">Date</label>
                        <input
                            type="date"
                            id="date"
                            name="date"
                            value="{{ request('date') }}"
                        >
                    </div>

                    <div>
                        <label for="status">Status</label>
                        <select id="status" name="status">
                            <option value="">All Statuses</option>
                            @foreach ($statuses as $status)
                                <option value="{{ $status }}"
                                    {{ request('status') == $status ? 'selected' : '' }}>
                                    {{ $status }}
                                </option>
                            @endforeach
                        </select>
                    </div>

                    <div>
                        <button type="submit">Apply</button>
                    </div>

                    <div>
                        <a href="{{ route('admin.reports.index') }}" class="btn btn-soft">Reset</a>
                    </div>

                </div>
            </form>
        </div>

        <div class="card">
            <h3>All Reports ({{ $reports->total() }})</h3>

            <div class="table-wrap">
                <table class="reports-table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Username</th>
                            <th>Date &amp; Time</th>
                            <th>User Agent</th>
                            <th>Animal Type</th>
                            <th>Category</th>
                            <th>Description</th>
                            <th>Photo</th>
                            <th>GPS Coordinates</th>
                            <th>Status</th>
                            <th>Action</th>
                        </tr>
                    </thead>

                    <tbody>
                        @forelse ($reports as $report)
                            <tr>
                                <td>#{{ $report->id }}</td>

                                <td>
                                    @if ($report->user)
                                        {{ $report->user->username ?? '-' }}
                                        <div class="small">{{ $report->user->name }}</div>
                                    @else
                                        <span class="small">Unknown user</span>
                                    @endif
                                </td>

                                <td>
                                    {{ $report->reported_at?->format('d/m/Y') }}
                                    <div class="small">{{ $report->reported_at?->format('h:i A') }}</div>
                                </td>

                                <td class="user-agent">{{ $report->user_agent ?? '-' }}</td>

                                <td>{{ $report->animal_type }}</td>

                                <td>{{ $report->category }}</td>

                                <td class="description">
                                    {{ \Illuminate\Support\Str::limit($report->description, 80) }}
                                </td>

                                <td>
                                    @if ($report->photo_path)
                                        <a href="{{ asset('storage/' . $report->photo_path) }}" target="_blank">
                                            <img class="photo"
                                                 src="{{ asset('storage/' . $report->photo_path) }}"
                                                 alt="Report photo">
                                        </a>
                                    @else
                                        <span class="small">No photo</span>
                                    @endif
                                </td>

                                <td class="gps">
                                    @if ($report->latitude !== null && $report->longitude !== null)
                                        {{ $report->latitude }},<br>{{ $report->longitude }}
                                        <br>
                                        <a href="https://www.google.com/maps?q={{ $report->latitude }},{{ $report->longitude }}"
                                           target="_blank">View on map</a>
                                    @else
                                        <span class="small">Not provided</span>
                                    @endif
                                </td>

                                <td>
                                    <span class="status {{ $report->status_class }}">{{ $report->status }}</span>
                                </td>

                                <td>
                                    <a class="link" href="{{ route('admin.reports.show', $report->id) }}">
                                        View
                                    </a>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="11" class="empty">
                                    No animal reports found.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>

            <div class="pagination-wrap">
                {{ $reports->links('pagination::default') }}
            </div>
        </div>

    </div>

</body>
</html>
