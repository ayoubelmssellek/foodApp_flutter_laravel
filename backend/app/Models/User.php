<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use PHPOpenSourceSaver\JWTAuth\Contracts\JWTSubject;
use App\Models\Role;
use App\Models\Client;
use App\Models\Delivery_Driver;
use App\Models\Business_Owner;
use App\Models\Admin;
use App\Models\PhoneVerification;
use App\Models\Review;


class User extends Authenticatable implements JWTSubject
{
    use HasFactory, Notifiable;

    protected $fillable = [
        'name',
        'number_phone',
        'password',
        'role_id',
    ];

    protected $hidden = [
        'password',
    ];

    protected $casts = [
        'password' => 'hashed',
    ];

    // JWT
    public function getJWTIdentifier() { return $this->getKey(); }
    public function getJWTCustomClaims() { return []; }

    // Relations
    public function role() { return $this->belongsTo(Role::class); }
    public function client() { return $this->hasOne(Client::class); }
    public function deliveryDriver() { return $this->hasOne(Delivery_Driver::class); }
    public function businessOwner() { return $this->hasOne(Business_Owner::class); }
    public function admin() { return $this->hasOne(Admin::class); }
    public function phoneVerifications() { return $this->hasMany(PhoneVerification::class); }
    public function reviews() { return $this->hasMany(Review::class); }
}
