<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\ReportApiController;
use App\Http\Controllers\Api\ShelterApiController;

// Animal Report API
Route::post('/reports', [ReportApiController::class, 'store']);

Route::get('/reports', [ReportApiController::class, 'index']);

Route::get('/reports/{id}', [ReportApiController::class, 'show']);

// Shelter / Rescue Centre API
Route::get('/shelters', [ShelterApiController::class, 'index']);
