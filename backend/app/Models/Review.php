<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use App\Models\User;
use App\Models\Delivery_Driver;

class Review extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'delivery_driver_id',
        'rating',
        'comment',
    ];

    // العلاقة مع المستخدم
    public function user()
    {
        return $this->belongsTo(User::class);
    }

    // العلاقة مع الشريك
    public function deliveryDriver()
    {
        return $this->belongsTo(Delivery_Driver::class);
    }
}
