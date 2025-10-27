<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use App\Models\User;
use App\Models\Delivery_Driver;

class DeliveryDriversSeeder extends Seeder
{
    public function run(): void
    {
        $user = User::create([
            'name' => 'Driver 1',
            'number_phone' => '0699999999',
            'password' => Hash::make('12345678'),
            'role_id' => 3, // delivery driver
            'number_phone_verified_at' => now(),
            'status' => 'approved',
        ]);

        Delivery_Driver::create([
            'user_id' => $user->id,
            'is_active' => true,
        ]);
    }
}
