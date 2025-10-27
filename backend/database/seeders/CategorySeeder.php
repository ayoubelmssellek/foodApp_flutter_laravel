<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Category;
use App\Models\Business_Owner;

class CategorySeeder extends Seeder
{
    public function run(): void
    {
        $store1 = Business_Owner::find(1);
        $store2 = Business_Owner::find(2);

        // نفس الاسم لكل متجر
        Category::create([
            'name' => 'Pizza',
            'image' => 'https://share.google/images/6iBTgfpBTKF0bxWvx5Xw/pizza.jpg',
            'business_owner_id' => $store1->id,
        ]);

        Category::create([
            'name' => 'Pizza',
            'image' => 'pizza.jpg',
            'business_owner_id' => $store1->id,
        ]);

        Category::create([
            'name' => 'Burger',
            'image' => 'burger.jpg',
            'business_owner_id' => $store2->id,
        ]);
    }
}
