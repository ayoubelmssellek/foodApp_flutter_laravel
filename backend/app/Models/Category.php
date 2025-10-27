<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model; 
use Illuminate\Database\Eloquent\Factories\HasFactory;
use App\Models\Business_Owner;
use App\Models\Product;

class Category extends Model
{
  use HasFactory;
    protected $fillable = [
        'name',
        'image',
        'business_owner_id',
    ];
    public function businessOwner() {
        return $this->belongsTo(Business_Owner::class);
    }

    public function products() {
        return $this->hasMany(Product::class);
    }
}

