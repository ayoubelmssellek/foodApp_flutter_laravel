<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Order;
use App\Models\Product;
use App\Models\Order_Items;
use App\Models\Delivery_Driver;
use Illuminate\Support\Facades\DB;
use App\Services\FirebaseService;



class OrderController extends Controller
{
    // إنشاء طلب جديد
public function createOrder(Request $request)
{
    $request->validate([
        'client_id' => 'required|exists:clients,id',
        'delivery_driver_id' => 'nullable|exists:delivery_drivers,id',
        'products' => 'required|array',
        'address' => 'nullable|string',
    ]);

    DB::beginTransaction();

    try {
        $order = Order::create([
            'client_id' => $request->client_id,
            'delivery_driver_id' => $request->delivery_driver_id ?? null,
            'status' => 'pending',
            'address' => $request->address,
            'total_price' => 0,
        ]);

        $total = 0;

        foreach ($request->products as $p) {
            $product = Product::findOrFail($p['product_id']);
            $orderItem = Order_Items::create([
                'order_id' => $order->id,
                'product_id' => $product->id,
                'business_owner_id' => $product->business_owner_id,
                'quantity' => $p['quantity'],
                'price' => $product->price * $p['quantity'],
            ]);
            $total += $orderItem->price;
        }

        $order->update(['total_price' => $total]);
        DB::commit();

        // -------------------------
        // إرسال إشعار FCM إلى السائقين
        $firebase = new \App\Services\FirebaseService();
        $title = "طلب جديد 📦";
        $body = "لديك طلب جديد رقم #{$order->id}";

        $data = [
                'order_id' => (string)$order->id,
                'screen'   => 'checkout' // هذا يخبر التطبيق بالانتقال إلى CheckoutPage
];

        if ($request->delivery_driver_id) {
            // إذا تم تحديد سائق معين
            $driver = \App\Models\Delivery_Driver::find($request->delivery_driver_id);
            if ($driver && $driver->fcm_token) {
                $firebase->sendNotification($driver->fcm_token, $title, $body, [
                    'order_id' => $order->id,
                ]);
            }
        } else {
            // لجميع السائقين النشطين
            $tokens = \App\Models\Delivery_Driver::where('is_active', true)
                ->whereNotNull('fcm_token')
                ->pluck('fcm_token')
                ->toArray();

            if (count($tokens) > 0) {
                $firebase->sendNotificationToMultiple($tokens, $title, $body, [
                    'order_id' => $order->id,
                ]);
            }
        }
        // -------------------------

        return response()->json([
            'message' => 'تم إنشاء الطلب بنجاح ✅',
            'order' => $order
        ], 201);

    } catch (\Exception $e) {
        DB::rollBack();
        return response()->json([
            'message' => 'حدث خطأ ❌',
            'error' => $e->getMessage()
        ], 500);
    }
}

    

    public function showOrder($id)
    {
        $order = Order::with('items.product.category', 'items.product.businessOwner')->findOrFail($id);

        return response()->json($order);
    }

    // عرض جميع الطلبات لعميل معين
    public function clientOrders($clientId)
    {
        $orders = Order::where('client_id', $clientId)
            ->with('items.product.businessOwner', 'items.product.category')
            ->get();

        return response()->json($orders);
    }


}