
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }
Future<Database> _initDatabase() async {
  final databasePath = await getDatabasesPath();
  final path = join(databasePath, 'foodiecart.db');

  return await openDatabase(
    path,
    version: 3,
    onCreate: _createDatabase,
  onUpgrade: (db, oldVersion, newVersion) async {
  if (oldVersion < 2) {
    await db.execute(
      'ALTER TABLE notifications ADD COLUMN title TEXT',
    );
    await db.execute(
      'ALTER TABLE notifications ADD COLUMN type TEXT',
    );
    await db.execute(
      'ALTER TABLE notifications ADD COLUMN is_read INTEGER DEFAULT 0',
    );
  }

  if (oldVersion < 3) {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER,
        amount REAL,
        payment_method TEXT,
        payment_status TEXT
      )
    ''');
  }
},
  );
}
  
Future<void> _createDatabase(Database db, int version) async {
  await db.execute('''
    CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT,
      email TEXT,
      password TEXT
    )
  ''');

  await db.execute('''
    CREATE TABLE foods (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      restaurant TEXT,
      price REAL NOT NULL,
      category TEXT,
      image TEXT
    )
  ''');

  await db.execute('''
    CREATE TABLE cart (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      food_id INTEGER NOT NULL,
      quantity INTEGER NOT NULL,
      FOREIGN KEY (food_id) REFERENCES foods(id)
    )
  ''');

  await db.execute('''
    CREATE TABLE orders (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      total REAL,
      order_date TEXT,
      status TEXT
    )
  ''');

  await db.execute('''
    CREATE TABLE order_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      order_id INTEGER,
      food_id INTEGER,
      quantity INTEGER,
      price REAL
    )
  ''');

  await db.execute('''
    CREATE TABLE payments (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      order_id INTEGER,
      amount REAL,
      payment_method TEXT,
      payment_status TEXT
    )
  ''');

  await db.execute('''
    CREATE TABLE IF NOT EXISTS notifications (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT,
      message TEXT,
      type TEXT,
      created_at TEXT,
      is_read INTEGER DEFAULT 0
    )
  ''');
}
Future<void> insertInitialFoods() async {
  final db = await database;

  final foods = [
    {
      'name': 'Chicken Biryani',
      'restaurant': 'Foodie Restaurant',
      'price': 180.0,
      'category': 'Biryani',
    },
    {
      'name': 'Masala Dosa',
      'restaurant': 'South Indian Kitchen',
      'price': 80.0,
      'category': 'Dosa',
    },
    {
      'name': 'Veg Meals',
      'restaurant': 'Annapoorna',
      'price': 120.0,
      'category': 'Veg Meals',
    },
    {
      'name': 'Idly',
      'restaurant': 'Sri Krishna Hotel',
      'price': 40.0,
      'category': 'South Indian',
    },
    {
      'name': 'White Sauce Pasta',
      'restaurant': 'Italian Cafe',
      'price': 150.0,
      'category': 'Pasta',
    },
  ];

  for (final food in foods) {
    final existing = await db.query(
      'foods',
      where: 'name = ?',
      whereArgs: [food['name']],
    );

    if (existing.isEmpty) {
      await db.insert('foods', food);
    }
  }
}

Future<List<Map<String, dynamic>>> getFoods() async {
  final db = await database;
  return await db.query('foods', orderBy: 'id ASC');
}

Future<void> addToCart(int foodId) async {
  final db = await database;

  final existing = await db.query(
    'cart',
    where: 'food_id = ?',
    whereArgs: [foodId],
  );

  if (existing.isNotEmpty) {
    await db.update(
      'cart',
      {'quantity': (existing.first['quantity'] as int) + 1},
      where: 'food_id = ?',
      whereArgs: [foodId],
    );
  } else {
    await db.insert('cart', {
      'food_id': foodId,
      'quantity': 1,
    });
  }
}

Future<List<Map<String, dynamic>>> getCartItems() async {
  final db = await database;

  return await db.rawQuery('''
  SELECT cart.id AS cart_id,
       cart.food_id,
       cart.quantity,
       foods.name,
       foods.restaurant,
       foods.price
    FROM cart
    INNER JOIN foods ON cart.food_id = foods.id
  ''');
}

Future<void> updateCartQuantity(int id, int quantity) async {
  final db = await database;

  if (quantity <= 0) {
    await db.delete('cart', where: 'id = ?', whereArgs: [id]);
  } else {
    await db.update(
      'cart',
      {'quantity': quantity},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

Future<void> removeFromCart(int id) async {
  final db = await database;
  await db.delete('cart', where: 'id = ?', whereArgs: [id]);
}

Future<void> clearCart() async {
  final db = await database;
  await db.delete('cart');
}

Future<int> getCartCount() async {
  final db = await database;
  final result = await db.rawQuery(
    'SELECT SUM(quantity) AS total FROM cart',
  );

  return (result.first['total'] as int?) ?? 0;
}
Future<int> placeOrder(String paymentMethod) async {
  final db = await database;

  return await db.transaction((txn) async {
    final cartItems = await txn.rawQuery('''
      SELECT cart.food_id, cart.quantity,
             foods.price, foods.name
      FROM cart
      INNER JOIN foods ON cart.food_id = foods.id
    ''');

    if (cartItems.isEmpty) {
      throw Exception('Your cart is empty');
    }

    double total = 0;

    for (final item in cartItems) {
      total += (item['price'] as num).toDouble() *
          (item['quantity'] as int);
    }

    final orderId = await txn.insert('orders', {
      'total': total,
      'order_date': DateTime.now().toIso8601String(),
      'status': 'Confirmed',
    });

    for (final item in cartItems) {
      await txn.insert('order_items', {
        'order_id': orderId,
        'food_id': item['food_id'],
        'quantity': item['quantity'],
        'price': item['price'],
      });
    }

    await txn.insert('payments', {
      'order_id': orderId,
      'amount': total,
      'payment_method': paymentMethod,
      'payment_status':
          paymentMethod == 'Cash on Delivery'
              ? 'Pending'
              : 'Simulated',
    });

    await txn.insert('notifications', {
      'title': 'Order Confirmed',
      'message': 'Your order #$orderId has been confirmed.',
      'type': 'order',
      'created_at': DateTime.now().toIso8601String(),
      'is_read': 0,
    });

    await txn.delete('cart');

    return orderId;
  });
}

Future<List<Map<String, dynamic>>> getOrders() async {
  final db = await database;

  return await db.query(
    'orders',
    orderBy: 'id DESC',
  );
}

Future<void> addNotification(
  String title,
  String message,
  String type,
) async {
  final db = await database;

  await db.insert('notifications', {
    'title': title,
    'message': message,
    'type': type,
    'created_at': DateTime.now().toIso8601String(),
    'is_read': 0,
  });
}

Future<List<Map<String, dynamic>>> getNotifications() async {
  final db = await database;

  return await db.query(
    'notifications',
    orderBy: 'id DESC',
  );
}

Future<void> markNotificationRead(int id) async {
  final db = await database;

  await db.update(
    'notifications',
    {'is_read': 1},
    where: 'id = ?',
    whereArgs: [id],
  );
}

Future<void> clearNotifications() async {
  final db = await database;

  await db.delete('notifications');
}
}