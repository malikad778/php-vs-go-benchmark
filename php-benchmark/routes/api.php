<?php

use App\Http\Controllers\Api\BenchmarkController;
use Illuminate\Support\Facades\Route;

// Benchmark API routes - already prefixed with /api by Laravel
Route::get('/health', [BenchmarkController::class, 'health']);
Route::get('/users', [BenchmarkController::class, 'users']);
Route::get('/users/{id}', [BenchmarkController::class, 'userDetail']);
Route::get('/products', [BenchmarkController::class, 'products']);
Route::get('/products/search', [BenchmarkController::class, 'searchProducts']);
Route::get('/stats', [BenchmarkController::class, 'stats']);
Route::post('/orders', [BenchmarkController::class, 'createOrder']);
