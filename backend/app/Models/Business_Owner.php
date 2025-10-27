<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use App\Models\User;
use App\Models\Business_Type;
use App\Models\Category;
use App\Models\Product;

class Business_Owner extends Model
{
    use HasFactory;
    protected $table = 'business_owners';

    protected $fillable = [
        'user_id',
        'business_name',
        'description',
        'avatar',
        'cover_image',
        'business_type_id',
        'is_active',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function businessType()
    {
        return $this->belongsTo(Business_Type::class);
    }

    public function categories() {
        return $this->hasMany(Category::class , 'business_owner_id');
    }

    public function products() {
        return $this->hasMany(Product::class);
    }


}
