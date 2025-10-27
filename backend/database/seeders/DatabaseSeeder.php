<?php

namespace Database\Seeders;

use App\Models\User;
// use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use Database\Seeders\RoleSeeder;
use Database\Seeders\AdminSeeder;
use Database\Seeders\BusinessTypeSeeder;
use Database\Seeders\ClientsSeeder;
use Database\Seeders\BusinessOwnersSeeder;
use Database\Seeders\CategorySeeder;
use Database\Seeders\ProductsSeeder;
use Database\Seeders\DeliveryDriversSeeder;


class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        $this->call([
            // RoleSeeder::class,
            // AdminSeeder::class,
            // BusinessTypeSeeder::class,
            // ClientsSeeder::class,
            BusinessOwnersSeeder::class,
            // CategorySeeder::class,
            ProductsSeeder::class,
            // DeliveryDriversSeeder::class,

        ]);
    }
}
