<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\User;
use App\Models\Delivery_Driver;

class SuperAdminController extends Controller
{
    /**
     * 👥 عرض جميع المستخدمين
     */
    public function allUsers()
    {
        $users = User::where('role_id', '!=', 5)->get();
        return response()->json($users);
    }

    /**
     * 🗑️ حذف مستخدم
     */
    public function deleteUser($id)
    {
        $user = User::find($id);

        if (!$user) {
            return response()->json(['message' => 'المستخدم غير موجود'], 404);
        }

        $user->delete();

        return response()->json(['message' => 'تم حذف المستخدم بنجاح']);
    }

    /**
     * ⚙️ تغيير حالة التفعيل لشريك (is_active)
     */
    public function toggleDeliveryDriverStatus($id)
    {
        $deliveryDriver = Delivery_Driver::find($id);

        if (!$deliveryDriver) {
            return response()->json(['message' => 'السائق غير موجود'], 404);
        }

        // عكس الحالة الحالية
        $deliveryDriver->is_active = !$deliveryDriver->is_active;
        $deliveryDriver->save();

        return response()->json([
            'message' => $deliveryDriver->is_active
                ? 'تم تفعيل السائق بنجاح'
                : 'تم تعطيل السائق بنجاح',
            'deliveryDriver' => $deliveryDriver
        ]);
    }
}
