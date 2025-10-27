<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Product;
use App\Models\Category;
use App\Models\Business_Owner;

class ProductsSeeder extends Seeder
{
    public function run(): void
    {
        $stores = Business_Owner::all();

        foreach ($stores as $store) {
            // 🧀 إنشاء بعض التصنيفات المبدئية
            $categories = [
                'Pizza',
                'Burger',
                'Pasta',
                'Drinks',
                'Desserts',
            ];

            foreach ($categories as $catName) {
                $category = Category::firstOrCreate(
                    [
                        'business_owner_id' => $store->id,
                        'name' => $catName,
                    ],
                    [
                        'image' => 'storage/images/business_owners/placeholder_cover.png',
                    ]
                );

                // 🍕 لكل تصنيف نولد بعض المنتجات
                for ($i = 1; $i <= 4; $i++) {
                    Product::create([
                        'name' => "$catName Item $i (Store {$store->id})",
                        'price' => rand(10, 80),
                        'image' => 'storage/images/business_owners/placeholder_cover.png',
                        'category_id' => $category->id,
                        'business_owner_id' => $store->id,
                    ]);
                }
            }
        }
    }
}
