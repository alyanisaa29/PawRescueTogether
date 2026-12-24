<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\ReportApiController;
use App\Http\Controllers\Api\ShelterApiController;
use App\Http\Controllers\Api\AuthApiController;

// Animal Report API
Route::post('/reports', [ReportApiController::class, 'store'])
    ->middleware('auth:sanctum');

Route::get('/reports', [ReportApiController::class, 'index']);

Route::get('/reports/{id}', [ReportApiController::class, 'show']);

// Shelter / Rescue Centre API
Route::get('/shelters', [ShelterApiController::class, 'index']);

// Authentication API
// Member 2 - Mobile Login API
Route::post('/login', [AuthApiController::class, 'login'])
    ->middleware('throttle:6,1');

// Member 2 - Protected Profile and Logout API
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/profile', [AuthApiController::class, 'profile']);
    Route::post('/logout', [AuthApiController::class, 'logout']);
});