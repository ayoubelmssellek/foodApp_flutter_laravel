<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Order;
use App\Models\Delivery_Driver;

class DeliveryDriverController extends Controller
{
    // عرض جميع الطلبات المعلقة
    public function pendingOrders()
    {
        $orders = Order::where('status', 'pending')
            ->with('items.product.businessOwner','deliveryDriver')
            ->get()
            ->map(function ($order) {
                return [
                    'order_id' => $order->id,
                    'delivery_driver_id' => $order->delivery_driver_id,
                    'client_id' => $order->client_id,
                    'status' => $order->status,
                    'total_price' => $order->total_price,
                    'address' => $order->address,
                    'items' => $order->items->map(function ($item) {
                        return [
                            'product_name' => $item->product->name,
                            'product_image' => $item->product->image,
                            'business_name' => $item->product->businessOwner->business_name,
                            'quantity' => $item->quantity,
                            'price' => $item->price,
                        ];
                    }),
                ];
            });

        return response()->json($orders);
    }


    // قبول الطلب
    public function acceptOrder(Request $request, $orderId)
    {
        $driver = auth()->user()->deliveryDriver; // نفترض أن المستخدم مسجل كسائق توصيل

        $order = Order::findOrFail($orderId);

        if ($order->delivery_driver_id) {
            return response()->json(['message' => 'الطلب تم قبوله مسبقاً'], 400);
        }

        $order->delivery_driver_id = $driver->id;
        $order->status = 'accepted';
        $order->save();

        return response()->json(['message' => 'تم قبول الطلب', 'order' => $order]);
    }

    // تسليم الطلب
    public function deliverOrder($orderId)
    {
        $order = Order::findOrFail($orderId);

        if ($order->status != 'accepted') {
            return response()->json(['message' => 'لا يمكن تسليم الطلب قبل قبوله'], 400);
        }

        $order->status = 'delivered';
        $order->save();

        return response()->json(['message' => 'تم تسليم الطلب', 'order' => $order]);
    }
    public function updateFcmToken(Request $request)
    {
        $request->validate([
            'fcm_token' => 'required|string',
        ]);

        $user = auth()->user();

        // تحقق أن المستخدم فعلاً سائق
        if ($user->role_id != 3 || !$user->deliveryDriver) {
            return response()->json(['message' => 'Not a delivery driver'], 403);
        }

        $driver = $user->deliveryDriver;
        $driver->fcm_token = $request->fcm_token;
        $driver->save();

        return response()->json(['message' => 'FCM token updated successfully']);
    }

    public function getDriverOrders()
    {
        $user = auth()->user();

        // تحقق أن المستخدم فعلاً سائق
        if ($user->role_id != 3 || !$user->deliveryDriver) {
            return response()->json(['message' => 'Not a delivery driver'], 403);
        }

        $driver = $user->deliveryDriver;

       $orders = Order::where('delivery_driver_id', $driver->id)
    ->with('items.product.businessOwner')
    ->orderBy('created_at', 'desc') // ✅ هنا الترتيب من الجديد للقديم
    ->get()
    ->map(function ($order) {
        return [
            'order_id' => $order->id,
            'client_id' => $order->client_id,
            'status' => $order->status,
            'total_price' => $order->total_price,
            'address' => $order->address,
            'items' => $order->items->map(function ($item) {
                return [
                    'product_name' => $item->product->name,
                    'product_image' => $item->product->image,
                    'business_name' => $item->product->businessOwner->business_name,
                    'quantity' => $item->quantity,
                    'price' => $item->price,
                ];
            }),
        ];
    });


        return response()->json($orders);
    }
}

