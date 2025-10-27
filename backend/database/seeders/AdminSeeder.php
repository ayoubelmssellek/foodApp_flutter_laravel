<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use App\Models\User;
use App\Models\Admin;

class AdminSeeder extends Seeder
{
    public function run(): void
    {
        // Super Admin
        User::updateOrCreate(
            ['number_phone' => '0600000000', // رقم الهاتف بدل الإيميل
             'name' => 'Super Admin',
             'password' => Hash::make('super1234'),
             'number_phone_verified_at' => now(),
             'status' => 'approved',
             'role_id' => '5',
            ]
        );
        Admin::updateOrCreate(
            ['user_id' => User::where('number_phone', '0600000000')->first()->id]
        );

        // Admin
        User::updateOrCreate(
            ['number_phone' => '0611111111',
             'name' => 'Admin',
             'password' => Hash::make('admin1234'),
             'number_phone_verified_at' => now(),
             'status' => 'approved',
             'role_id' => '4',
            ]
        );
        Admin::updateOrCreate(
            ['user_id' => User::where('number_phone', '0611111111')->first()->id]
        );
    }
}
