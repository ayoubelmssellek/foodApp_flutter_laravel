<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use App\Models\Business_Owner;
use App\Models\User;

class BusinessOwnersSeeder extends Seeder
{
    public function run(): void
    {
        for ($i = 1; $i <= 10; $i++) {
            $user = User::create([
                'name' => "Food Store $i",
                'number_phone' => '060000000' . $i,
                'password' => Hash::make('12345678'),
                'role_id' => 2, // صاحب مشروع
                'number_phone_verified_at' => now(),
                'status' => 'approved',
            ]);

            Business_Owner::create([
                'user_id' => $user->id,
                'business_name' => "Food Store $i",
                'description' => "مطعم رقم $i يقدم أكلات مميزة.",
                'avatar' => 'storage/images/business_owners/placeholder_avatar.png',
                'cover_image' => 'storage/images/business_owners/placeholder_cover.png',
                'location' => 'المغرب',
                'opening_time' => '08:00',
                'closing_time' => '23:00',
                'rating' => '4.' . rand(0, 9),
                'is_active' => true,
                'business_type_id' => 1,
            ]);
        }
    }
}
