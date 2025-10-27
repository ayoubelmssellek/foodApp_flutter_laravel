<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use App\Models\Client;
use App\Models\Delivery_Driver;
use App\Models\Notification;
use App\Models\Order_Items;

class Order extends Model
{
  use HasFactory;
  protected $fillable = [
        'client_id',
        'delivery_driver_id',
        'status',
        'total_price',
        'address',
    ];
    public function client() {
        return $this->belongsTo(Client::class);
    }

    public function deliveryDriver() {
        return $this->belongsTo(Delivery_Driver::class);
    }

    public function notifications() {
        return $this->hasMany(Notification::class);
    }

    public function items() {
        return $this->hasMany(Order_Items::class);
    }
}
