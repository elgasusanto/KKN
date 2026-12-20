<?php

use App\Http\Controllers\Api\AnorganicController;
use App\Http\Controllers\Api\AuthController;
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

// Autentikasi Admin & Petugas (Laravel Sanctum)
Route::post('/login', [AuthController::class, 'login'])
    ->middleware('throttle:login');
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);
});

// Rute kontrak SDD 7.2 (ESP32 & Feature Tests)
Route::post('/iot/organic', [OrganicController::class, 'storeFromIot'])
    ->middleware('iot.api_key');
Route::get('/organic/latest', [OrganicController::class, 'latest']);

// Rute bank sampah anorganik manual (CONTRACT_API.md)
Route::get('/inorganic', [AnorganicController::class, 'index']);
Route::post('/inorganic', [AnorganicController::class, 'store'])
    ->middleware(['auth:sanctum', 'role:admin,petugas']);

// Rute v1 monitoring (Dashboard summary & history)
Route::prefix('v1/monitoring')->group(function () {
    Route::get('/summary', [DashboardMonitoringController::class, 'summary']);
    Route::get('/organic/latest', [DashboardMonitoringController::class, 'organicLatest']);
    Route::get('/organic/history', [DashboardMonitoringController::class, 'organicHistory']);
    Route::get('/anorganic/latest', [DashboardMonitoringController::class, 'anorganicLatest']);
    Route::get('/anorganic/history', [DashboardMonitoringController::class, 'anorganicHistory']);
});
