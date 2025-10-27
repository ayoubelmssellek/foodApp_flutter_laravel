<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use App\Models\Business_Owner;

class Business_Type extends Model 
{
    use HasFactory;
    
    protected $table = 'business_types';


    protected $fillable = [
        'type_name',
    ];

    public function businessOwners()
    {
        return $this->hasMany(Business_Owner::class, 'business_type_id');
    }
}
