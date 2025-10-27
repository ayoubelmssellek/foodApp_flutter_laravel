<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('reviews', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')
                ->constrained('users')
                ->onDelete('cascade'); // إذا حذف المستخدم نحذف المراجعات الخاصة به

            $table->foreignId('delivery_driver_id')
                ->constrained('delivery_drivers')
                ->onDelete('cascade'); // إذا حذف السائق نحذف المراجعات الخاصة به

            $table->unsignedTinyInteger('rating')->comment('1 to 5');
            $table->text('comment')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('reviews');
    }
};
