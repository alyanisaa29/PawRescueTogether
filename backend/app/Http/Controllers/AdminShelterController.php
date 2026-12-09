<?php

namespace App\Http\Controllers;

use App\Models\Shelter;
use Illuminate\Http\Request;

class AdminShelterController extends Controller
{
    // Display all shelters and rescue centres
    public function index(Request $request)
    {
        $query = Shelter::query();

        // Search by name, address or phone
        if ($request->filled('search')) {
            $search = $request->search;

            $query->where(function ($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                  ->orWhere('address', 'like', "%{$search}%")
                  ->orWhere('phone', 'like', "%{$search}%");
            });
        }

        $shelters = $query->orderBy('name')->paginate(10)->withQueryString();

        return view('admin.shelters.index', compact('shelters'));
    }

    // Display the add shelter form
    public function create()
    {
        $shelter = new Shelter();

        return view('admin.shelters.form', compact('shelter'));
    }

    // Save a new shelter
    public function store(Request $request)
    {
        Shelter::create($this->validateShelter($request));

        return redirect()
            ->route('admin.shelters.index')
            ->with('success', 'Shelter added successfully.');
    }

    // Display the edit shelter form
    public function edit($id)
    {
        $shelter = Shelter::findOrFail($id);

        return view('admin.shelters.form', compact('shelter'));
    }

    // Save shelter changes
    public function update(Request $request, $id)
    {
        $shelter = Shelter::findOrFail($id);

        $shelter->update($this->validateShelter($request));

        return redirect()
            ->route('admin.shelters.index')
            ->with('success', 'Shelter updated successfully.');
    }

    // Delete shelter
    public function destroy($id)
    {
        $shelter = Shelter::findOrFail($id);

        $shelter->delete();

        return redirect()
            ->route('admin.shelters.index')
            ->with('success', 'Shelter deleted successfully.');
    }

    // Validation rules shared by add and edit
    private function validateShelter(Request $request): array
    {
        return $request->validate([
            'name' => 'required|string|max:255',
            'address' => 'required|string',
            'phone' => 'nullable|string|max:30',
            'latitude' => 'nullable|numeric|between:-90,90',
            'longitude' => 'nullable|numeric|between:-180,180',
        ]);
    }
}
