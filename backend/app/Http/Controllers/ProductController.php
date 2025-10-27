<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Product;

class ProductController extends Controller
{
public function index()
{
    $products = Product::with(['category', 'businessOwner'])->get()->map(function($product) {
        return [
            'id' => $product->id,
            'product_name' => $product->name,
            'product_image' => $product->image,
            'price' => $product->price,
            // 'category_id' => $product->category_id,
            // 'business_owner_id' => $product->business_owner_id,

            // بيانات الفئة مباشرة
            // 'category_name' => $product->category->name ?? null,
            // 'category_image' => $product->category->image ?? null,

            // بيانات المتجر مباشرة
            // 'business_id' => $product->business_owner->id ?? null,
            // 'user_id' => $product->business_owner->user_id ?? null,
            // 'business_name' => $product->business_owner->business_name ?? null,
            // 'description' => $product->business_owner->description ?? null,
            // 'avatar' => $product->business_owner->avatar ?? null,
            // 'cover_image' => $product->business_owner->cover_image ?? null,
            // 'is_active' => $product->business_owner->is_active ?? null,
        ];
    });

    return response()->json($products);
}
public function getProductsByBusinessOwner($id)
{
    $products = Product::where('business_owner_id', $id)
        ->with('category')
        ->get()
        ->map(function ($product) {
            return [
                'id' => $product->id,
                'product_name' => $product->name,
                'product_image' => $product->image,
                'price' => $product->price,
                'category_name' => $product->category->name
            ];
        });

    return response()->json($products);

}



}
