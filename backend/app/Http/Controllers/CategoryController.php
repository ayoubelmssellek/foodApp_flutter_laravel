<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Category;

class CategoryController extends Controller
{
    // public function index()
    // {
    //     $categories = Category::with('businessOwner')->get()->map(function($category) {
    //         return [
    //             'id' => $category->id,
    //             'name' => $category->name,
    //             'image' => $category->image,
    //             'business_owner_id' => $category->business_owner_id,

    //             // بيانات المتجر المبسطة
    //             'business_name' => $category->businessOwner->business_name ?? null,
    //         ];
    //     });

    //     return response()->json($categories);
    // }
    //get all categories with unique names
    public function getCategoriesWithProducts()
    {
        $categories = Category::select('id', 'name','image')
            ->get()
            ->unique('name')
            ->values(); // لإعادة الفهرسة بعد حذف التكرارات

        return response()->json($categories);
    }


}
