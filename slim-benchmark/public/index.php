<?php

require __DIR__ . '/../vendor/autoload.php';
require __DIR__ . '/../src/database.php';
require __DIR__ . '/../src/Models.php';

use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;
use Slim\Factory\AppFactory;
use App\Models\User;
use App\Models\Category;
use App\Models\Product;
use App\Models\Order;
use App\Models\OrderItem;
use Illuminate\Database\Capsule\Manager as DB;

$app = AppFactory::create();
$app->addErrorMiddleware(false, false, false);

// Health check
$app->get('/api/health', function (Request $request, Response $response) {
    $data = [
        'status' => 'ok',
        'timestamp' => date('c'),
        'server' => 'PHP/Slim 4',
    ];
    $response->getBody()->write(json_encode($data));
    return $response->withHeader('Content-Type', 'application/json');
});

// Users paginated
$app->get('/api/users', function (Request $request, Response $response) {
    $params = $request->getQueryParams();
    $perPage = $params['per_page'] ?? 50;
    
    $users = User::select('id', 'name', 'email', 'created_at')
        ->orderBy('id')
        ->paginate($perPage);
    
    $response->getBody()->write(json_encode($users));
    return $response->withHeader('Content-Type', 'application/json');
});

// User detail with orders
$app->get('/api/users/{id}', function (Request $request, Response $response, array $args) {
    $user = User::with([
        'orders' => function ($query) {
            $query->with(['items.product'])
                ->orderBy('created_at', 'desc')
                ->limit(10);
        }
    ])->findOrFail($args['id']);

    $data = [
        'user' => $user,
        'total_orders' => $user->orders()->count(),
        'total_spent' => $user->orders()->sum('total'),
    ];
    
    $response->getBody()->write(json_encode($data));
    return $response->withHeader('Content-Type', 'application/json');
});

// Products paginated
$app->get('/api/products', function (Request $request, Response $response) {
    $params = $request->getQueryParams();
    $perPage = $params['per_page'] ?? 50;
    
    $products = Product::with('category')
        ->orderBy('id')
        ->paginate($perPage);
    
    $response->getBody()->write(json_encode($products));
    return $response->withHeader('Content-Type', 'application/json');
});

// Search products
$app->get('/api/products/search', function (Request $request, Response $response) {
    $params = $request->getQueryParams();
    $query = $params['q'] ?? '';
    $perPage = $params['per_page'] ?? 50;
    
    $products = Product::with('category')
        ->where('name', 'LIKE', "%{$query}%")
        ->orWhere('description', 'LIKE', "%{$query}%")
        ->paginate($perPage);
    
    $response->getBody()->write(json_encode($products));
    return $response->withHeader('Content-Type', 'application/json');
});

// Stats - HEAVY
$app->get('/api/stats', function (Request $request, Response $response) {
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
    
    $response->getBody()->write(json_encode($stats));
    return $response->withHeader('Content-Type', 'application/json');
});

$app->run();
