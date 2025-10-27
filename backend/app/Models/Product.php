<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use App\Models\Business_Owner;
use App\Models\Category;
use App\Models\OrderItem;

class Product extends Model
{
  use HasFactory;
    protected $fillable = [
        'name',
        'image',
        'price',
        'category_id',
        'business_owner_id',
    ];

    public function businessOwner() {
        return $this->belongsTo(Business_Owner::class);
    }

    public function category() {
        return $this->belongsTo(Category::class);
    }

    public function orderItems() {
        return $this->hasMany(OrderItem::class);
    }
}

