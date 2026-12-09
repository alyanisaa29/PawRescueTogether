@php
    $isEdit = $shelter->exists;
@endphp

<!DOCTYPE html>
<html lang="en">
<head>
    @include('admin.partials.head')
    <title>{{ $isEdit ? 'Edit Shelter' : 'Add Shelter' }} | Paw Rescue</title>

    <style>
        .field {
            margin-bottom: 18px;
        }

        .row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 15px;
        }

        textarea {
            min-height: 90px;
            resize: vertical;
        }

        .hint {
            font-size: 12px;
            color: var(--paw-ink-soft);
            margin-top: 4px;
        }

        .form-buttons {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        @media (max-width: 500px) {
            .row {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>

<body>

    @include('admin.partials.navbar')

    <div class="container-narrow">

        <a class="back-link" href="{{ route('admin.shelters.index') }}">
            ← Back to Shelters
        </a>

        <div class="card">

            <h1>{{ $isEdit ? 'Edit Shelter #' . $shelter->id : 'Add Shelter / Rescue Centre' }}</h1>

            <form method="POST"
                  action="{{ $isEdit ? route('admin.shelters.update', $shelter->id) : route('admin.shelters.store') }}">

                @csrf
                @if ($isEdit)
                    @method('PUT')
                @endif

                <div class="field">
                    <label for="name">Name</label>
                    <input type="text" id="name" name="name" required
                           value="{{ old('name', $shelter->name) }}">
                    @error('name') <div class="field-error">{{ $message }}</div> @enderror
                </div>

                <div class="field">
                    <label for="address">Address</label>
                    <textarea id="address" name="address" required>{{ old('address', $shelter->address) }}</textarea>
                    @error('address') <div class="field-error">{{ $message }}</div> @enderror
                </div>

                <div class="field">
                    <label for="phone">Phone Number</label>
                    <input type="text" id="phone" name="phone"
                           value="{{ old('phone', $shelter->phone) }}">
                    @error('phone') <div class="field-error">{{ $message }}</div> @enderror
                </div>

                <div class="row">
                    <div class="field">
                        <label for="latitude">Latitude</label>
                        <input type="number" step="any" id="latitude" name="latitude"
                               value="{{ old('latitude', $shelter->latitude) }}">
                        <div class="hint">Example: 2.3115</div>
                        @error('latitude') <div class="field-error">{{ $message }}</div> @enderror
                    </div>

                    <div class="field">
                        <label for="longitude">Longitude</label>
                        <input type="number" step="any" id="longitude" name="longitude"
                               value="{{ old('longitude', $shelter->longitude) }}">
                        <div class="hint">Example: 102.3218</div>
                        @error('longitude') <div class="field-error">{{ $message }}</div> @enderror
                    </div>
                </div>

                <div class="form-buttons">
                    <button type="submit">
                        {{ $isEdit ? 'Save Changes' : 'Add Shelter' }}
                    </button>

                    <a href="{{ route('admin.shelters.index') }}" class="btn btn-soft">Cancel</a>
                </div>
            </form>

        </div>

    </div>

</body>
</html>
