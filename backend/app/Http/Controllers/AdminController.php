<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\User;

class AdminController extends Controller
{
    public function approvePartner($id)
    {
    $user = User::with('deliveryDriver')->findOrFail($id); // يحمل العلاقة

      if ($user->role_id != 3) {
          return response()->json(['message' => 'هذا المستخدم ليس شريك'], 400);
      }


    if ($user->deliveryDriver) {       // تحقق أنها موجودة
        $user->deliveryDriver->is_active = true;
        $user->deliveryDriver->save(); // احفظ التغييرات
    }

    $user->status = 'approved';
    $user->save();

      return response()->json(['message' => 'تم قبول الشريك بنجاح']);
    }
}
