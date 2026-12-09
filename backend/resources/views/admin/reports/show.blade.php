<!DOCTYPE html>
<html lang="en">
<head>
    @include('admin.partials.head')
    <title>Report Details | Paw Rescue</title>

    <style>
        .detail {
            padding: 13px 0;
            border-bottom: 1px solid var(--paw-line);
            display: flex;
            gap: 10px;
        }

        .detail strong {
            flex: 0 0 160px;
        }

        .report-photo {
            max-width: 100%;
            max-height: 350px;
            border-radius: var(--paw-card-radius);
            margin-top: 10px;
            border: 3px solid var(--paw-cream);
        }

        .status-form {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            align-items: center;
        }

        .status-form select {
            width: auto;
            min-width: 220px;
        }

        .actions {
            margin-top: 20px;
        }

        @media (max-width: 600px) {
            .detail {
                flex-direction: column;
                gap: 4px;
            }

            .detail strong {
                flex: none;
            }
        }
    </style>
</head>

<body>

    @include('admin.partials.navbar')

    <div class="container-narrow">

        <a class="back-link" href="{{ route('admin.reports.index') }}">
            ← Back to Reports
        </a>

        @if (session('success'))
            <div class="message">{{ session('success') }}</div>
        @endif

        <div class="card">

            <h1>
                Report Details #{{ $report->id }}
                <span class="status {{ $report->status_class }}">{{ $report->status }}</span>
            </h1>

            <div class="detail">
                <strong>Reported By:</strong>
                <span>
                    @if ($report->user)
                        {{ $report->user->name }} ({{ $report->user->username ?? 'no username' }})
                    @else
                        Unknown user
                    @endif
                </span>
            </div>

            <div class="detail">
                <strong>Animal Type:</strong>
                <span>{{ $report->animal_type }}</span>
            </div>

            <div class="detail">
                <strong>Category:</strong>
                <span>{{ $report->category }}</span>
            </div>

            <div class="detail">
                <strong>Description:</strong>
                <span>{{ $report->description }}</span>
            </div>

            <div class="detail">
                <strong>Date &amp; Time:</strong>
                <span>{{ $report->reported_at?->format('d/m/Y h:i A') }}</span>
            </div>

            <div class="detail">
                <strong>Current Status:</strong>
                <span>{{ $report->status }}</span>
            </div>

            <div class="detail">
                <strong>GPS Coordinates:</strong>
                <span>
                    @if ($report->latitude !== null && $report->longitude !== null)
                        {{ $report->latitude }}, {{ $report->longitude }}
                        (<a href="https://www.google.com/maps?q={{ $report->latitude }},{{ $report->longitude }}"
                            target="_blank">View on Google Maps</a>)
                    @else
                        Not provided
                    @endif
                </span>
            </div>

            <div class="detail">
                <strong>User Agent:</strong>
                <span>{{ $report->user_agent ?? 'Not recorded' }}</span>
            </div>

            <div class="detail">
                <strong>Report Photo:</strong>
                <span>
                    @if ($report->photo_path)
                        <img class="report-photo"
                             src="{{ asset('storage/' . $report->photo_path) }}"
                             alt="Animal report photo">
                    @else
                        No photo uploaded for this report.
                    @endif
                </span>
            </div>

        </div>

        <div class="card">

            <h3>Update Report Status</h3>

            <form method="POST"
                  action="{{ route('admin.reports.updateStatus', $report->id) }}"
                  class="status-form">

                @csrf
                @method('PUT')

                <select name="status" required>
                    @foreach ($statuses as $status)
                        <option value="{{ $status }}" {{ $report->status == $status ? 'selected' : '' }}>
                            {{ $status }}
                        </option>
                    @endforeach
                </select>

                <button type="submit">Update Status</button>
            </form>

            @if ($errors->any())
                <p class="field-error">{{ $errors->first() }}</p>
            @endif

            <div class="actions">
                <form method="POST"
                      action="{{ route('admin.reports.destroy', $report->id) }}"
                      onsubmit="return confirm('Are you sure you want to delete this report?')">

                    @csrf
                    @method('DELETE')

                    <button type="submit" class="btn-danger">
                        Delete Report
                    </button>
                </form>
            </div>

        </div>

    </div>

</body>
</html>
