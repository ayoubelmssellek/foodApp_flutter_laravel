<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class RoleSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        \App\Models\Role::insert([
            ['role_name' => 'client'],
            ['role_name' => 'business_owner'],
            ['role_name' => 'delivery_driver'],
            ['role_name' => 'admin'],
            ['role_name' => 'super_admin'],
        ]);
    }
}
