<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Category;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Product;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class BenchmarkController extends Controller
{
    /**
     * Health check - Light
     */
    public function health(): JsonResponse
    {
        return response()->json([
            'status' => 'ok',
            'timestamp' => now()->toIso8601String(),
            'server' => 'PHP/Laravel Octane',
        ]);
    }

    /**
     * Paginated users list - Medium
     */
    public function users(Request $request): JsonResponse
    {
        $perPage = $request->input('per_page', 50);
        
        $users = User::query()
            ->select('id', 'name', 'email', 'created_at')
            ->orderBy('id')
            ->paginate($perPage);

        return response()->json($users);
    }

    /**
     * User with orders - Heavy (joins)
     */
    public function userDetail(int $id): JsonResponse
    {
        $user = User::with([
            'orders' => function ($query) {
                $query->with(['items.product'])
                    ->orderBy('created_at', 'desc')
                    ->limit(10);
            }
        ])->findOrFail($id);

        return response()->json([
            'user' => $user,
            'total_orders' => $user->orders()->count(),
            'total_spent' => $user->orders()->sum('total'),
        ]);
    }

    /**
     * Paginated products with category - Medium
     */
    public function products(Request $request): JsonResponse
    {
        $perPage = $request->input('per_page', 50);
        
        $products = Product::with('category')
            ->orderBy('id')
            ->paginate($perPage);

        return response()->json($products);
    }

    /**
     * Full-text search - Heavy
     */
    public function searchProducts(Request $request): JsonResponse
    {
        $query = $request->input('q', '');
        $perPage = $request->input('per_page', 50);

        $products = Product::with('category')
            ->where('name', 'LIKE', "%{$query}%")
            ->orWhere('description', 'LIKE', "%{$query}%")
            ->paginate($perPage);

        return response()->json($products);
    }

    /**
     * Complex aggregations - Very Heavy
     */
    public function stats(): JsonResponse
    {
        $stats = [
            'users' => [
                'total' => User::count(),
                // Use raw SQL like Go version for fair comparison
                'with_orders' => DB::table('users')
                    ->whereIn('id', DB::table('orders')->select('user_id')->distinct())
                    ->count(),
                'without_orders' => User::count() - DB::table('users')
                    ->whereIn('id', DB::table('orders')->select('user_id')->distinct())
                    ->count(),
            ],
            'products' => [
                'total' => Product::count(),
                'avg_price' => round(Product::avg('price'), 2),
                'total_stock' => Product::sum('stock'),
                'by_category' => Category::withCount('products')
                    ->orderBy('products_count', 'desc')
                    ->limit(10)
                    ->get(['id', 'name', 'products_count']),
            ],
            'orders' => [
                'total' => Order::count(),
                'total_revenue' => round(Order::sum('total'), 2),
                'avg_order_value' => round(Order::avg('total'), 2),
                'by_status' => Order::select('status', DB::raw('COUNT(*) as count'), DB::raw('SUM(total) as revenue'))
                    ->groupBy('status')
                    ->get(),
                'monthly_revenue' => Order::select(
                    DB::raw("DATE_FORMAT(created_at, '%Y-%m') as month"),
                    DB::raw('COUNT(*) as orders'),
                    DB::raw('SUM(total) as revenue')
                )
                    ->groupBy('month')
                    ->orderBy('month', 'desc')
                    ->limit(12)
                    ->get(),
            ],
            'top_products' => OrderItem::select('product_id', DB::raw('SUM(quantity) as total_sold'), DB::raw('SUM(price * quantity) as revenue'))
                ->with('product:id,name')
                ->groupBy('product_id')
                ->orderBy('total_sold', 'desc')
                ->limit(10)
                ->get(),
        ];

        return response()->json($stats);
    }

    /**
     * Create order (transaction) - Heavy write
     */
    public function createOrder(Request $request): JsonResponse
    {
        $request->validate([
            'user_id' => 'required|exists:users,id',
            'items' => 'required|array|min:1',
            'items.*.product_id' => 'required|exists:products,id',
            'items.*.quantity' => 'required|integer|min:1',
        ]);

        $order = DB::transaction(function () use ($request) {
            $order = Order::create([
                'user_id' => $request->user_id,
                'total' => 0,
                'status' => 'pending',
            ]);

            $total = 0;

            foreach ($request->items as $item) {
                $product = Product::findOrFail($item['product_id']);
                
                $orderItem = OrderItem::create([
                    'order_id' => $order->id,
                    'product_id' => $product->id,
                    'quantity' => $item['quantity'],
                    'price' => $product->price,
                ]);

                $total += $orderItem->price * $orderItem->quantity;

                // Decrease stock
                $product->decrement('stock', $item['quantity']);
            }

            $order->update(['total' => $total]);

            return $order->load('items.product');
        });

        return response()->json($order, 201);
    }
}
