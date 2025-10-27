<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\User;
use App\Models\PhoneVerification;
class VerifyNumberPhoneController extends Controller
{

  public function verifyNumberPhone(Request $request)
  {
      $request->validate([
          'number_phone' => 'required|string',
          'verification_code' => 'required|string',
      ]);
      $request->merge(['number_phone' => '+212' . ltrim($request->number_phone, '0')]);

      // البحث عن كود تحقق صالح
      $verification = PhoneVerification::where('number_phone', $request->number_phone)
          ->where('verification_code', $request->verification_code)
          ->where('expires_at', '>', now())
          ->first();

      if (!$verification) {
          return response()->json([
              'message' => 'الكود غير صالح أو منتهي الصلاحية',
          ], 400);
      }

      // البحث عن المستخدم
      $user = User::find($verification->user_id);

      // تأكيد رقم الهاتف وتحديث الحالة
      if($user->role_id===1 || $user->role_id===4 || $user->role_id===5){
          $user->number_phone_verified_at = now();
          $user->status = 'approved';
          $user->save();

          // حذف سجل التحقق بعد النجاح
          $verification->delete();

          return response()->json([
              'message' => 'تم تأكيد رقم الهاتف وتفعيل الحساب بنجاح',
              'user' => $user
          ]);
      }
      elseif($user->role_id===2 || $user->role_id===3){
          $user->number_phone_verified_at = now();
          $user->status = 'pending'; // وضع الحالة في انتظار الموافقة
          $user->save();

          // حذف سجل التحقق بعد النجاح
          $verification->delete();

          return response()->json([
              'message' => 'تم تأكيد رقم الهاتف. حسابك الآن في انتظار الموافقة من الإدارة.',
              'user' => $user
          ]);
      }
      else{
          return response()->json(['message' => ' المستخدم غير معروف'], 400);
      }
  }




    public function verifyUser(Request $request)
    {
        $request->validate([
            'user_id' => 'required|integer',
            'code' => 'required|string',
        ]);

        $verification = NumberPhoneVerification::where('user_id', $request->user_id)
            ->where('code', $request->code)
            ->where('expires_at', '>', now())
            ->first();

        if (!$verification) {
            return response()->json(['message' => 'Invalid or expired code'], 400);
        }

        $user = User::findOrFail($request->user_id);
        $user->number_phone_verified_at = now();
        $user->save();

        // Delete verification
        $verification->delete();

        return response()->json(['message' => 'Number phone verified successfully', 'user' => $user]);
    }

}
