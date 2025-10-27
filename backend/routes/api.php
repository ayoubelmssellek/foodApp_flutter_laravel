<?php
use App\Http\Controllers\VerifyNumberPhoneController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\AdminController;
use App\Http\Controllers\SuperAdminController;
use App\Http\Controllers\OrderController;
use App\Http\Controllers\CategoryController;
use App\Http\Controllers\ProductController;
use App\Http\Controllers\DeliveryDriverController;

use Illuminate\Support\Facades\Route;

// 🔹 Public Routes
Route::post('/client-register', [AuthController::class, 'client_register']);
Route::post('/delivery-driver-register', [AuthController::class, 'delivery_driver_register']);
Route::post('/verify-number', [VerifyNumberPhoneController::class, 'verifyNumberPhone']);
Route::post('/login', [AuthController::class, 'login']);
Route::get('/business-types', [AuthController::class, 'getBusinessTypes']);
Route::get('/business-owners', [AuthController::class, 'getBusinessOwners']);


Route::middleware(['jwt.auth','is_super_admin'])->group(function () {
    Route::get('/super-admin/users', [SuperAdminController::class, 'allUsers']);
    Route::delete('/super-admin/users/{id}', [SuperAdminController::class, 'deleteUser']);
    Route::put('/super-admin/delivery-drivers/{id}/toggle-status', [SuperAdminController::class, 'toggleDeliveryDriverStatus']);
});

Route::middleware(['jwt.auth','is_admin'])->group(function () {
    Route::put('/admin/approve/{id}', [AdminController::class, 'approvePartner']);
});

Route::middleware(['jwt.auth','is_business_owner'])->group(function () {
  // Shop Owner specific routes can be added here
});

Route::middleware(['jwt.auth','is_delivery_driver'])->group(function () {
    Route::get('/delivery-driver/pending-orders', [DeliveryDriverController::class, 'pendingOrders']);
    Route::post('/delivery-driver/accept-order/{orderId}', [DeliveryDriverController::class, 'acceptOrder']);
    Route::post('/delivery-driver/deliver-order/{orderId}', [DeliveryDriverController::class, 'deliverOrder']);
    Route::post('/driver/update-token', [DeliveryDriverController::class, 'updateFcmToken']);
    Route::get('/driver/orders', [DeliveryDriverController::class, 'getDriverOrders']);
});
    Route::get('products', [ProductController::class, 'index']);
    Route::get('/business/{id}/products', [ProductController::class, 'getProductsByBusinessOwner']);

Route::middleware(['jwt.auth', 'is_client'])->group(function () {
    Route::post('/create-order', [OrderController::class, 'createOrder']);
    // Route::get('categories', [CategoryController::class, 'index']);
    Route::get('/categories-with-products', [CategoryController::class, 'getCategoriesWithProducts']);
});

// 🔹 Protected Routes (any authenticated user)
Route::middleware(['jwt.auth'])->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);
});



