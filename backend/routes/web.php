<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AdminAuthController;
use App\Http\Controllers\AdminDashboardController;
use App\Http\Controllers\AdminReportController;
use App\Http\Controllers\AdminShelterController;

Route::get('/', function () {
    return redirect()->route('admin.login');
});

Route::get('/admin/login', [AdminAuthController::class, 'showLogin'])
    ->name('admin.login');

Route::post('/admin/login', [AdminAuthController::class, 'login'])
    ->name('admin.login.submit');

Route::middleware(['auth', 'admin'])->prefix('admin')->group(function () {

    Route::get('/dashboard', [AdminDashboardController::class, 'index'])
        ->name('admin.dashboard');

    Route::post('/logout', [AdminAuthController::class, 'logout'])
        ->name('admin.logout');

    Route::get('/reports', [AdminReportController::class, 'index'])
        ->name('admin.reports.index');

    Route::get('/reports/{id}', [AdminReportController::class, 'show'])
        ->name('admin.reports.show');

    Route::put('/reports/{id}/status', [AdminReportController::class, 'updateStatus'])
        ->name('admin.reports.updateStatus');

    Route::delete('/reports/{id}', [AdminReportController::class, 'destroy'])
        ->name('admin.reports.destroy');

    // Shelter / Rescue Centre information
    Route::get('/shelters', [AdminShelterController::class, 'index'])
        ->name('admin.shelters.index');

    Route::get('/shelters/create', [AdminShelterController::class, 'create'])
        ->name('admin.shelters.create');

    Route::post('/shelters', [AdminShelterController::class, 'store'])
        ->name('admin.shelters.store');

    Route::get('/shelters/{id}/edit', [AdminShelterController::class, 'edit'])
        ->name('admin.shelters.edit');

    Route::put('/shelters/{id}', [AdminShelterController::class, 'update'])
        ->name('admin.shelters.update');

    Route::delete('/shelters/{id}', [AdminShelterController::class, 'destroy'])
        ->name('admin.shelters.destroy');

});
