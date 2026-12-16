<?php

use App\Http\Controllers\Api\DashboardMonitoringController;
use App\Http\Controllers\Api\OrganicController;
use Illuminate\Support\Facades\Route;

Route::get('/health', function () {
    return response()->json([
        'status' => 'ok',
        'service' => 'kkn-waste-monitoring-backend',
        'timestamp' => now()->toIso8601String(),
    ]);
});

// Rute kontrak SDD 7.2 (ESP32 & Feature Tests)
Route::post('/iot/organic', [OrganicController::class, 'storeFromIot'])
    ->middleware('iot.api_key');
Route::get('/organic/latest', [OrganicController::class, 'latest']);

// Rute v1 monitoring (Dashboard summary & history)
Route::prefix('v1/monitoring')->group(function () {
    Route::post('/organic', [OrganicController::class, 'storeFromIot'])
        ->middleware('iot.api_key');

    Route::get('/summary', [DashboardMonitoringController::class, 'summary']);
    Route::get('/organic/latest', [DashboardMonitoringController::class, 'organicLatest']);
    Route::get('/organic/history', [DashboardMonitoringController::class, 'organicHistory']);
    Route::get('/anorganic/latest', [DashboardMonitoringController::class, 'anorganicLatest']);
    Route::get('/anorganic/history', [DashboardMonitoringController::class, 'anorganicHistory']);
});

Route::prefix('v1/monitoring')->group(function () {
    Route::get('/summary', [\App\Http\Controllers\Api\DashboardMonitoringController::class, 'summary']);
    Route::get('/organic/latest', [\App\Http\Controllers\Api\DashboardMonitoringController::class, 'organicLatest']);
    Route::get('/organic/history', [\App\Http\Controllers\Api\DashboardMonitoringController::class, 'organicHistory']);
    Route::get('/anorganic/latest', [\App\Http\Controllers\Api\DashboardMonitoringController::class, 'anorganicLatest']);
    Route::get('/anorganic/history', [\App\Http\Controllers\Api\DashboardMonitoringController::class, 'anorganicHistory']);
});
