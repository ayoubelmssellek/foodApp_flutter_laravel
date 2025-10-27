<?php

namespace App\Http\Controllers;

use App\Models\User;
use App\Models\Client;
use App\Models\Delivery_Driver;
use App\Models\Business_Owner;
use App\Models\PhoneVerification;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;
use PHPOpenSourceSaver\JWTAuth\Facades\JWTAuth;
use Twilio\Rest\Client as TwilioClient;
use App\Services\TwilioService;
use App\Models\Business_Type;


class AuthController extends Controller
{

  public function client_register(Request $request, TwilioService $twilio){
    $request->validate([
        'name' => 'required|string',
        'number_phone' => 'required|string|unique:users,number_phone',
        'password' => 'required|string|min:8|confirmed',
    ]);
    // set +212 if not present
    if (substr($request->number_phone, 0, 1) !== '+') {
        $request->merge(['number_phone' => '+212' . ltrim($request->number_phone, '0')]);
    }

    $user = User::create([
        'name' => $request->name,
        'number_phone' => $request->number_phone,
        'password' => Hash::make($request->password),
        'role_id' => 1,
        'status' => 'unverified',
    ]);
    Client::create([
        'user_id' => $user->id,
    ]);

    $code = rand(1000, 9999);
    


    try {
        $twilio->sendWhatsApp($request->number_phone, "رمز التحقق الخاص بك هو: $code");
        PhoneVerification::create([
            'user_id' => $user->id,
            'number_phone' => $request->number_phone,
            'verification_code' => $code,
            'purpose' => 'registration',
            'expires_at' => now()->addMinutes(15),
        ]);
    } catch (\Exception $e) {
        return response()->json([
            'message' => 'حدث خطأ أثناء إرسال رسالة التفعيل',
            'error' => $e->getMessage(),
        ], 500);
    }

    return response()->json([
        'message' => 'تم إرسال كود التحقق إلى رقم هاتفك عبر WhatsApp',
        'user' => $user,
    ]);
  }

  // تسجيل شريك (صاحب مطعم أو موصل)
  public function delivery_driver_register(Request $request)
  {
      $validated = $request->validate([
          'name' => 'required|string|max:255',
          'number_phone' => 'required|string|unique:users,number_phone',
          'password' => 'required|min:8|confirmed',
          'avatar' => 'nullable|image|max:2048',
          'is_active' => 'nullable|boolean',
          'role_id' => 'required|exists:roles,id',
      ]);

      $tempPath = null;
      if ($request->hasFile('avatar')) {
          $tempPath = $request->file('avatar')->store('avatars', 'public');
      }

      $user = User::create([
          'name' => $validated['name'],
          'number_phone' => $validated['number_phone'],
          'password' => Hash::make($validated['password']),
          'role_id' => $validated['role_id'],
          'status' => 'unverified',
      ]);

      if ($validated['role_id'] == 3) {
          Delivery_Driver::create([
              'user_id' => $user->id,
              'avatar' => $tempPath,
              'is_active' => false,
          ]);
      }

      $code = rand(100000, 999999);

      PhoneVerification::create([
          'user_id' => $user->id,
          'number_phone' => $validated['number_phone'],
          'verification_code' => $code,
          'purpose' => 'registration',
          'expires_at' => now()->addMinutes(15),
      ]);

      return response()->json([
          'message' => 'تم إرسال كود التفعيل إلى رقم هاتفك',
          'user' => $user,
      ], 201);
  }



  //  public function approveDelivery($id)
  //  {
  //     $user = User::findOrFail($id);

  //     if ($user->role_id != 2) {
  //         return response()->json(['message' => 'هذا المستخدم ليس موصل'], 400);
  //     }

  //     $user->status = 'approved';
  //     $user->save();

  //     return response()->json(['message' => 'تم قبول الموصل بنجاح']);
  //   }


 

    // تسجيل الدخول
    public function login(Request $request)
    {
        $user = $request->validate([
            'number_phone' => 'required|exists:users,number_phone',
            'password' => 'required',
        ]);

        if (!$token = auth()->attempt($user)) {
            return response()->json(['message' => 'بيانات الدخول غير صحيحة'], 401);
        }

         // تحقق من حالة المستخدم
        if (auth()->user()->status !== 'approved' && auth()->user()->role_id !== 1 || auth()->user()->number_phone_verified_at === null) {
            return response()->json(['message' => 'الحساب غير مفعل أو في انتظار الموافقة'], 403);
        }
        
        return response()->json([
            'message' => 'Login successful',
            'user' => auth()->user(),
            'token' => $token,
        ]);
    }



public function me(Request $request)
{
    $user = auth()->user();

    if (!$user) {
        return response()->json(['message' => 'غير مسجل الدخول'], 401);
    }

    // نجلب دور المستخدم والعلاقة الخاصة به فقط
    switch ($user->role_id) {
        case 1: // client
            $user->load('role', 'client');
            break;
        case 2: // business owner
            $user->load('role', 'businessOwner');
            break;
        case 3: // delivery driver
            $user->load('role', 'deliveryDriver');
            break;
        case 4: // admin
        case 5: // super_admin
            $user->load('role', 'admin');
            break;
        default:
            $user->load('role');
    }

    $result = $user->toArray();
    $result['role_name'] = $user->role->role_name;
    unset($result['role']);

    // أضف فقط الـ relation المناسب كـ id
    if ($user->role_id == 1 && $user->client) {
        $result['client_id'] = $user->client->id;
    } elseif ($user->role_id == 2 && $user->businessOwner) {
        $result['business_owner_id'] = $user->businessOwner->id;
    } elseif ($user->role_id == 3 && $user->deliveryDriver) {
        $result['delivery_driver_id'] = $user->deliveryDriver->id;
    } elseif (($user->role_id == 4 || $user->role_id == 5) && $user->admin) {
        $result['admin_id'] = $user->admin->id;
    }

    // إزالة العلاقات الغير لازمة
    unset($result['client'], $result['businessOwner'], $result['deliveryDriver'], $result['admin']);

    return $result;
}


    // ✅ Logout
    public function logout(Request $request)
    {
    try {
        JWTAuth::invalidate(JWTAuth::getToken());
        return response()->json(['message' => 'تم تسجيل الخروج بنجاح']);
      } catch (\Exception $e) {
          return response()->json(['message' => 'حدث خطأ أثناء تسجيل الخروج'], 500);
      }
    }

    // ✅ Forgot Password
    // public function forgotPassword(Request $request)
    // {
    //     $request->validate(['email' => 'required|email']);

    //     $user = User::where('email', $request->email)->first();
    //     if (!$user) {
    //         return response()->json(['message' => 'Email not found'], 404);
    //     }

    //     $code = rand(100000, 999999);

    //     NumberPhoneVerification::create([
    //         'user_id'    => $user->id,
    //         'purpose'    => 'forgot_password',
    //         'code'       => $code,
    //         'expires_at' => now()->addMinutes(15),
    //     ]);

    //     Mail::raw("هاد هو الكود ديالك للتفعيل: $code", function ($message) use ($request) {
    //     $message->to($request->email)
    //             ->subject('Verification Code');
    //     });

    //     // Return something your frontend can store (e.g., user_id)
    //     return response()->json([
    //         'message' => 'forgot password code sent to email',
    //         'user_id' => $user->id, // store in state/localStorage (not typed by user)
    //     ]);
    // }


    // // ✅ Reset Password
    // public function resetPassword(Request $request)
    // {
    //     $request->validate([
    //         'old_password' => 'required|string',
    //         'new_password' => 'required|string|min:8|confirmed',
    //     ]);

    //     $user = auth()->user(); // المستخدم الحالي بعد تسجيل الدخول

    //     // تحقق من الباسورد القديم
    //     if (!Hash::check($request->old_password, $user->password)) {
    //         return response()->json(['message' => 'الباسورد القديم غير صحيح'], 400);
    //     }

    //     // تحديث الباسورد
    //     $user->password = Hash::make($request->new_password);
    //     $user->save();

    //     return response()->json(['message' => 'تم تحديث الباسورد بنجاح']);
    // }

    // ✅ Get Business Types
    public function getBusinessTypes(Request $request)
    {
        $businessTypes = Business_Type::all();
        return response()->json($businessTypes);
    }
    // ✅ Get Business Owners
   public function getBusinessOwners(Request $request)
{
    $businessOwners = Business_Owner::with([
        'user',
        'businessType',
        'categories'
    ])->get();

    return response()->json($businessOwners);
}


}
