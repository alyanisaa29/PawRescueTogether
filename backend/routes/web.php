<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AdminAuthController;
use App\Http\Controllers\AdminDashboardController;
use App\Http\Controllers\AdminReportController;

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

});
