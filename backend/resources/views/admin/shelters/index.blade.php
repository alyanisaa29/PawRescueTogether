<!DOCTYPE html>
<html lang="en">
<head>
    @include('admin.partials.head')
    <title>Shelters | Paw Rescue</title>

    <style>
        .search-form {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        .search-form input {
            flex: 1;
            min-width: 220px;
            width: auto;
        }

        .shelters-table {
            min-width: 850px;
        }

        .actions {
            display: flex;
            gap: 10px;
            align-items: center;
        }

        .actions form {
            margin: 0;
        }
    </style>
</head>

<body>

    @include('admin.partials.navbar')

    <div class="container">

        <div class="page-header">
            <div>
                <h1>Shelters &amp; Rescue Centres</h1>
                <p>Manage shelter and rescue team information.</p>
            </div>

            <a class="btn" href="{{ route('admin.shelters.create') }}">
                + Add Shelter
            </a>
        </div>

        @if (session('success'))
            <div class="message">{{ session('success') }}</div>
        @endif

        <div class="card">
            <form method="GET" action="{{ route('admin.shelters.index') }}" class="search-form">
                <input
                    type="text"
                    name="search"
                    placeholder="Search name, address or phone..."
                    value="{{ request('search') }}"
                >

                <button type="submit">Search</button>

                <a href="{{ route('admin.shelters.index') }}" class="btn btn-soft">Reset</a>
            </form>
        </div>

        <div class="card">
            <h3>All Shelters ({{ $shelters->total() }})</h3>

            <div class="table-wrap">
                <table class="shelters-table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Name</th>
                            <th>Address</th>
                            <th>Phone</th>
                            <th>GPS Coordinates</th>
                            <th>Action</th>
                        </tr>
                    </thead>

                    <tbody>
                        @forelse ($shelters as $shelter)
                            <tr>
                                <td>#{{ $shelter->id }}</td>
                                <td><strong>{{ $shelter->name }}</strong></td>
                                <td>{{ $shelter->address }}</td>
                                <td>{{ $shelter->phone ?? '-' }}</td>
                                <td>
                                    @if ($shelter->latitude !== null && $shelter->longitude !== null)
                                        {{ $shelter->latitude }}, {{ $shelter->longitude }}
                                        <br>
                                        <a class="small"
                                           href="https://www.google.com/maps?q={{ $shelter->latitude }},{{ $shelter->longitude }}"
                                           target="_blank">View on map</a>
                                    @else
                                        <span class="small">Not provided</span>
                                    @endif
                                </td>
                                <td>
                                    <div class="actions">
                                        <a class="link"
                                           href="{{ route('admin.shelters.edit', $shelter->id) }}">
                                            Edit
                                        </a>

                                        <form method="POST"
                                              action="{{ route('admin.shelters.destroy', $shelter->id) }}"
                                              onsubmit="return confirm('Are you sure you want to delete this shelter?')">
                                            @csrf
                                            @method('DELETE')

                                            <button type="submit" class="btn-danger btn-small">Delete</button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="6" class="empty">
                                    No shelters found.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>

            <div class="pagination-wrap">
                {{ $shelters->links('pagination::default') }}
            </div>
        </div>

    </div>

</body>
</html>
