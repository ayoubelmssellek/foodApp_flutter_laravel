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
      Schema::create('phone_verifications', function (Blueprint $table) {
          $table->id();
          $table->unsignedBigInteger('user_id'); // FK → users.id
          $table->enum('purpose', ['registration', 'password_reset','forgot_password']); // الغرض من التحقق
          $table->string('number_phone');
          $table->string('verification_code');
          $table->timestamp('expires_at');
          $table->foreign('user_id')->references('id')->on('users')->onDelete('cascade');
          $table->timestamps();
      });

    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('phone_verifications');
    }
};
