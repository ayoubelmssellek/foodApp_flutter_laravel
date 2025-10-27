<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
      Schema::create('orders', function (Blueprint $table) {
          $table->id();
          $table->foreignId('client_id')->constrained('clients')->onDelete('cascade');
          $table->foreignId('delivery_driver_id')->nullable()->constrained('delivery_drivers')->onDelete('set null');
          $table->enum('status', ['pending','accepted','delivered','cancelled'])->default('pending');
          $table->decimal('total_price', 10, 2)->nullable();
          $table->string('address')->nullable();
          $table->timestamps();
      });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('orders');
    }
};
