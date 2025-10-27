<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;


class BusinessTypeSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        \App\Models\Business_Type::insert([
            ['type_name' => 'Restaurant'],
            ['type_name' => 'Snack'],
            ['type_name' => 'Parapharmacy'],
            ['type_name' => 'Service'],
        ]);
    }
}
