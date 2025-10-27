<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use App\Models\Client;
use App\Models\User;

class ClientsSeeder extends Seeder
{
    public function run(): void
    {
        // ننشئ مستخدم للعميل
      $user = User::create(
          [
            'name' => 'Client 1',
            'number_phone' => '0612345678',
            'password' => Hash::make('12345678'),
            'role_id' => 1, // client
            'number_phone_verified_at' => now(),
            'status' => 'approved',
          ]
      );

      Client::create([
            'user_id' => $user->id,
            'address' => '123 Main St, Cityville',
      ]);

      $user = User::create(
          [
            'name' => 'Client 2',
            'number_phone' => '0612345679',
            'password' => Hash::make('12345678'),
            'role_id' => 1, // client
            'number_phone_verified_at' => now(),
            'status' => 'approved',
          ]
      );

      Client::create([
            'user_id' => $user->id,
            'address' => '123 Main St, Cityville 2',
      ]);
    }
}
