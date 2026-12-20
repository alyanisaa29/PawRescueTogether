<?php

namespace App\Http\Controllers\Api;


use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class AuthApiController extends Controller
{
    public function login(Request $request)
    {
        // Validate login inputs
        $validated = $request->validate([
            'username' => 'required|string|max:255',
            'password' => 'required|string|max:255',
        ]);

        // Find the mobile user
        $user = User::where('username', $validated['username'])
            ->where('role', 'user')
            ->first();

        // Check username and password
        if (!$user || !Hash::check($validated['password'], $user->password)) {
            return response()->json([
                'success' => false,
                'message' => 'Invalid username or password.',
            ], 401);
        }

        // Generate authentication token
        $token = $user->createToken('paw-rescue-mobile')->plainTextToken;

        // Return login information
        return response()->json([
            'success' => true,
            'message' => 'Login successful.',
            'token' => $token,
            'data' => [
                'id' => $user->id,
                'name' => $user->name,
                'username' => $user->username,
            ],
        ], 200);
    }

    // Get information of the logged-in user
public function profile(Request $request)
{
    $user = $request->user();

    return response()->json([
        'success' => true,
        'data' => [
            'id' => $user->id,
            'name' => $user->name,
            'username' => $user->username,
            'total_reports' => $user->reports()->count(),
            'animals_rescued' => $user->reports()
                ->where('status', 'Rescued')
                ->count(),
        ],
    ]);
}

// Log out from the mobile application
public function logout(Request $request)
{
    $request->user()->currentAccessToken()->delete();

    return response()->json([
        'success' => true,
        'message' => 'Logout successful.',
    ]);
}
}
