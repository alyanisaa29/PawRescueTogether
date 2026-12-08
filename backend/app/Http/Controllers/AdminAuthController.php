<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class AdminAuthController extends Controller
{
    // Display admin login page
    public function showLogin()
    {
        return view('admin.login');
    }

    // Process admin login
    public function login(Request $request)
    {
        // Validate login information
        $credentials = $request->validate([
            'email' => 'required|email',
            'password' => 'required',
        ]);

        // Check email and password
        if (Auth::attempt($credentials)) {

            // Check whether the user is an admin
            if (Auth::user()->role !== 'admin') {

                Auth::logout();

                return back()->withErrors([
                    'email' => 'You are not authorised to access the admin website.',
                ]);
            }

            // Regenerate session after successful login
            $request->session()->regenerate();

            // Redirect to admin dashboard
            return redirect()->route('admin.dashboard');
        }

        // Display error if login information is incorrect
        return back()->withErrors([
            'email' => 'Invalid email or password.',
        ])->onlyInput('email');
    }

    // Admin logout
    public function logout(Request $request)
    {
        Auth::logout();

        // Clear current session
        $request->session()->invalidate();

        $request->session()->regenerateToken();

        // Return to login page
        return redirect()->route('admin.login');
    }
}
