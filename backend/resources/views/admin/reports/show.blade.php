<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Report Details | Paw Rescue Together</title>

    <style>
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
        }

        .container {
            max-width: 850px;
            margin: 30px auto;
            padding: 25px;
            background: white;
            border-radius: 10px;
        }

        .back {
            color: #276749;
            text-decoration: none;
            font-weight: bold;
        }

        .detail {
            padding: 13px 0;
            border-bottom: 1px solid #e5eae6;
        }

        .detail strong {
            display: inline-block;
            width: 160px;
        }

        img {
            max-width: 100%;
            max-height: 350px;
            border-radius: 8px;
            margin-top: 10px;
        }

        select {
            padding: 10px;
            border: 1px solid #ccc;
            border-radius: 6px;
        }

        button {
            padding: 10px 16px;
            border: none;
            border-radius: 6px;
            background: #276749;
            color: white;
            cursor: pointer;
        }

        .delete-button {
            background: #c0392b;
        }

        .message {
            padding: 12px;
            background: #e5f3e9;
            color: #276749;
            border-radius: 6px;
        }

        .actions {
            display: flex;
            flex-wrap: wrap;
            gap: 12px;
            margin-top: 20px;
        }
    </style>
</head>

<body>

    <div class="navbar">
        <h2>🐾 Paw Rescue Together - Admin</h2>
    </div>

    <div class="container">

        <a class="back" href="{{ route('admin.reports.index') }}">
            ← Back to Reports
        </a>

        <h1>Report Details #{{ $report->id }}</h1>

        @if (session('success'))
            <p class="message">{{ session('success') }}</p>
        @endif

        <div class="detail">
            <strong>Animal Type:</strong>
            {{ $report->animal_type }}
        </div>

        <div class="detail">
            <strong>Category:</strong>
            {{ $report->category }}
        </div>

        <div class="detail">
            <strong>Description:</strong>
            {{ $report->description }}
        </div>

        <div class="detail">
            <strong>Reported Date:</strong>
            {{ $report->reported_at }}
        </div>

        <div class="detail">
            <strong>Current Status:</strong>
            {{ $report->status }}
        </div>

        <div class="detail">
            <strong>Location:</strong>
            {{ $report->latitude ?? 'Not provided' }},
            {{ $report->longitude ?? 'Not provided' }}
        </div>

        <div class="detail">
            <strong>Report Photo:</strong>

            @if ($report->photo_path)
                <br>
                <img src="{{ asset('storage/' . $report->photo_path) }}"
                     alt="Animal report photo">
            @else
                <p>No photo uploaded for this report.</p>
            @endif
        </div>

        <h3>Update Report Status</h3>

        <form method="POST"
              action="{{ route('admin.reports.updateStatus', $report->id) }}">

            @csrf
            @method('PUT')

            <select name="status" required>
                <option value="New" {{ $report->status == 'New' ? 'selected' : '' }}>
                    New
                </option>

                <option value="In Progress" {{ $report->status == 'In Progress' ? 'selected' : '' }}>
                    In Progress
                </option>

                <option value="Resolved" {{ $report->status == 'Resolved' ? 'selected' : '' }}>
                    Resolved
                </option>
            </select>

            <button type="submit">Update Status</button>
        </form>

        @if ($errors->any())
            <p style="color: red;">{{ $errors->first() }}</p>
        @endif

        <div class="actions">
            <form method="POST"
                  action="{{ route('admin.reports.destroy', $report->id) }}"
                  onsubmit="return confirm('Are you sure you want to delete this report?')">

                @csrf
                @method('DELETE')

                <button type="submit" class="delete-button">
                    Delete Report
                </button>
            </form>
        </div>

    </div>

</body>
</html>
