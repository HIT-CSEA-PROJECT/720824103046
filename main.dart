import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:google_fonts/google_fonts.dart';
import 'database/database_helper.dart';
import 'services/food_processing.dart';
import 'screens/location_screen.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
   if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  await DatabaseHelper.instance.database;
  await DatabaseHelper.instance.insertInitialFoods();

  runApp(const FoodieCartApp());
}

class FoodieCartApp extends StatelessWidget {
  const FoodieCartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Foodie Cart',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.amber,
        ),
        scaffoldBackgroundColor: const Color(0xFFFFFDF5),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 5), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFD54F),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/app_icon.png',
              width: 180,
              height: 180,
            ),
            const SizedBox(height: 20),
            const Text(
              'Foodie Cart',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Delicious food, delivered with love!',
              style: TextStyle(
                fontSize: 15,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 30),
            const CircularProgressIndicator(
              color: Colors.deepOrange,
            ),
          ],
        ),
      ),
    );
  }
}
 // LOGIN PAGE
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const yellow = Color(0xFFFFD923);
  static const dark = Color(0xFF171326);

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  void login() {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and password')),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  Widget foodPhoto(String url, double size) {
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
      ),
      child: Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            const ColoredBox(color: Color(0xFFFFE9A8)),
      ),
    );
  }

  Widget inputField({
    required String hint,
    required TextEditingController controller,
    bool password = false,
  }) {
    return SizedBox(
      height: 48,
      child: TextField(
        controller: controller,
        obscureText: password,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: const Color(0xFFFFFDF5),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: const BorderSide(color: Colors.black),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: const BorderSide(color: Colors.black54),
          ),
        ),
      ),
    );
  }

  Widget socialButton(String text, String symbol, Color color) {
    return SizedBox(
      height: 39,
      child: OutlinedButton(
        onPressed: () {},
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.black,
          side: const BorderSide(color: Colors.black, width: 1.3),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              symbol,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
            const SizedBox(width: 12),
            Text(text, style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: yellow,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          final photoSize = (width * 0.085).clamp(65.0, 105.0);

          return Stack(
            children: [
              const Positioned.fill(
                child: ColoredBox(color: yellow),
              ),

              // White login section
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: height * 0.57,
                child: ClipPath(
                  clipper: LoginWhiteClipper(),
                  child: const ColoredBox(color: Colors.white),
                ),
              ),

              // Food photographs
              Positioned(
                top: height * 0.08,
                right: width * 0.04,
                child: foodPhoto(
                  'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400',
                  photoSize,
                ),
              ),
              Positioned(
                top: height * 0.23,
                right: width * 0.22,
                child: foodPhoto(
                  'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400',
                  photoSize * 0.9,
                ),
              ),
              Positioned(
                top: height * 0.38,
                right: width * 0.04,
                child: foodPhoto(
                  'https://images.unsplash.com/photo-1547592180-85f173990554?w=400',
                  photoSize,
                ),
              ),

              // CENTRED FOODIE CART LOGO
              Positioned(
                top: height * 0.24,
                left: 0,
                right: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Foodie',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.lilitaOne(
                        fontSize: (width * 0.105).clamp(48.0, 100.0),
                        color: dark,
                        height: 1,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Cart',
                          style: GoogleFonts.lilitaOne(
                            fontSize: (width * 0.085).clamp(42.0, 78.0),
                            color: dark,
                            height: 1,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          '🍕',
                          style: TextStyle(fontSize: 48),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // LOGIN FORM
              Positioned(
                left: 0,
                right: 0,
                bottom: 8,
                top: height * 0.49,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 390),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          inputField(
                            hint: 'Enter your Email ID',
                            controller: emailController,
                          ),
                          const SizedBox(height: 12),

                          inputField(
                            hint: 'Enter your Password',
                            controller: passwordController,
                            password: true,
                          ),
                          const SizedBox(height: 14),

                          SizedBox(
                            width: 180,
                            height: 43,
                            child: ElevatedButton(
                              onPressed: login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: yellow,
                                foregroundColor: Colors.black,
                                elevation: 0,
                                shape: const StadiumBorder(),
                              ),
                              child: const Text(
                                'LOGIN',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 5),
                          const Text('or', style: TextStyle(fontSize: 16)),

                          TextButton(
                            onPressed: () {},
                            child: const Text(
                              'Sign up',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          socialButton(
                            'Continue with Google',
                            'G',
                            const Color(0xFF4285F4),
                          ),
                          const SizedBox(height: 8),

                          socialButton(
                            'Continue with Facebook',
                            'f',
                            const Color(0xFF1877F2),
                          ),
                          const SizedBox(height: 8),

                          socialButton(
                            'Continue with Email',
                            '✉',
                            Colors.black,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class LoginWhiteClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, size.height * 0.32)
      ..lineTo(size.width * 0.5, 0)
      ..lineTo(size.width, size.height * 0.32)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}


// HOME PAGE


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper db = DatabaseHelper.instance;

  String selectedCategory = 'All';
  String searchText = '';
  final Map<String, String> foodImages = {
  'Chicken Biryani':
      'https://images.unsplash.com/photo-1589302168068-964664d93dc0?w=600',
  'Masala Dosa':
      'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?w=600',
  'Veg Meals':
      'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=600',
  'Idly':
      'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=600',
  'White Sauce Pasta':
      'https://images.unsplash.com/photo-1645112411341-6c4fd023714a?w=600',
};

  final List<String> categories = [
    'All',
    'Biryani',
    'Dosa',
    'Veg Meals',
    'Pasta',
    'South Indian',
  ];


  final Map<String, String> categoryImages = {
    'All':
        'https://images.unsplash.com/photo-1547592180-85f173990554?w=400',
    'Biryani':
        'https://images.unsplash.com/photo-1589302168068-964664d93dc0?w=600',
    'Dosa':
        'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?w=400',
    'Veg Meals':
        'https://images.unsplash.com/photo-1547592180-85f173990554?w=400',
    'Pasta':
        'https://images.unsplash.com/photo-1473093295043-cdd812d0e601?w=400',
    'South Indian':
        'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=400',
  };

  String getFoodImage(Map<String, dynamic> food) {
    final name = food['name'].toString();
    return foodImages[name] ??
        categoryImages[food['category'].toString()] ??
        categoryImages['All']!;
  }

  Future<void> openFoodList(String category) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FoodListScreen(category: category),
      ),
    );
  }

  Future<void> addFood(int id) async {
    await db.addToCart(id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Food added to cart!'),
      ),
    );
  }

  Widget categoryCard(String category) {
    final selected = selectedCategory == category;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = category;
        });
        openFoodList(category);
      },
      child: Container(
        width: 112,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected ? Colors.orange : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(13),
              ),
              child: Image.network(
                categoryImages[category]!,
                width: 112,
                height: 82,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Container(
                      height: 82,
                      color: const Color(0xFFFFE9A8),
                    ),
              ),
            ),
            const SizedBox(height: 7),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Text(
                category,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 7),
          ],
        ),
      ),
    );
  }

  Widget foodCard(Map<String, dynamic> food) {
    return Card(
      color: Colors.white,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openFoodList(food['category'].toString()),
        child: Row(
          children: [
           Image.network(
  foodImages[food['name']] ??
      'https://images.unsplash.com/photo-1563379091339-03246963d96c?w=600',
  width: 120,
  height: 110,
  fit: BoxFit.cover,
  errorBuilder: (context, error, stackTrace) {
    return const SizedBox(
      width: 120,
      height: 110,
      child: Center(
        child: Text('Image unavailable'),
      ),
    );
  },
),

          Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food['name'].toString(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      food['restaurant'].toString(),
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '₹${food['price']}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: IconButton(
                onPressed: () => addFood(food['id'] as int),
                icon: const Icon(
                  Icons.add_circle,
                  color: Colors.orange,
                  size: 32,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
Future<List<Map<String, dynamic>>> loadAndProcessFoods() async {
  final originalFoods = await db.getFoods();

  final foods = await processFoodMenu(originalFoods);

  return foods;
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF5),

      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: const Text(
          'Foodie Cart',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
  ),
actions: [
  // Location Icon
  IconButton(
    icon: const Icon(
      Icons.my_location,
      color: Colors.black,
    ),
    tooltip: 'My Location',
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const LocationScreen(),
        ),
      );
    },
  ),

  // Notification Bell
  IconButton(
    icon: const Icon(
      Icons.notifications,
      color: Colors.black,
    ),
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const NotificationScreen(),
        ),
      );
    },
  ),

  // Cart Icon
  IconButton(
    icon: const Icon(
      Icons.shopping_cart,
      color: Colors.black,
    ),
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CartScreen(),
        ),
      );
    },
  ),
],
      ),

     body: FutureBuilder<List<Map<String, dynamic>>>(
  future: loadAndProcessFoods(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

         final foods = snapshot.data ?? [];

          final filteredFoods = foods.where((food) {
            final matchesCategory =
                selectedCategory == 'All' ||
                food['category'] == selectedCategory;

            final matchesSearch = food['name']
                .toString()
                .toLowerCase()
                .contains(searchText.toLowerCase());

            return matchesCategory && matchesSearch;
          }).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Delicious food awaits!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Discover delicious meals near you',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 18),

              TextField(
                decoration: InputDecoration(
                  hintText: 'Search your favourite food...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.all(14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    searchText = value;
                  });
                },
              ),

              const SizedBox(height: 24),

              const Text(
                'Explore Categories',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 13),

              SizedBox(
                height: 125,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: categories
                      .map((category) => categoryCard(category))
                      .toList(),
                ),
              ),

              const SizedBox(height: 23),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recommended for You',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () => openFoodList('All'),
                    child: const Text('See All'),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              ...filteredFoods.take(3).map(
                (food) => foodCard(food),
              ),

              const SizedBox(height: 15),

              const Text(
                'Popular Foods',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              ...filteredFoods.skip(3).map(
                (food) => foodCard(food),
              ),

              if (filteredFoods.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(25),
                  child: Center(
                    child: Text('No food items found'),
                  ),
                ),
            ],
          );
        },
      ),

      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.grey,
        currentIndex: 0,
        onTap: (index) {
          if (index == 0) return;

          if (index == 1) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Favorites will be added next'),
              ),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CartScreen(),
              ),
            );
         } else if (index == 3) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const MyOrdersScreen(),
    ),
  );
} else if (index == 4) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Profile will be added next'),
    ),
  );
}
},
       items: const [
  BottomNavigationBarItem(
    icon: Icon(Icons.home),
    label: 'Home',
  ),
  BottomNavigationBarItem(
    icon: Icon(Icons.favorite),
    label: 'Favorites',
  ),
  BottomNavigationBarItem(
    icon: Icon(Icons.shopping_cart),
    label: 'Cart',
  ),
  BottomNavigationBarItem(
    icon: Icon(Icons.receipt_long),
    label: 'My Orders',
  ),
  BottomNavigationBarItem(
    icon: Icon(Icons.person),
    label: 'Profile',
  ),
],
      ),
    );
  }
}


// FOOD LIST PAGE

class FoodListScreen extends StatefulWidget {
  final String category;

  const FoodListScreen({
    super.key,
    required this.category,
  });

  @override
  State<FoodListScreen> createState() => _FoodListScreenState();
}

class _FoodListScreenState extends State<FoodListScreen> {
  final DatabaseHelper db = DatabaseHelper.instance;

  String searchText = '';
    final Map<String, String> foodImages = {
    'Chicken Biryani':
        'https://images.unsplash.com/photo-1589302168068-964664d93dc0?w=600',
    'Masala Dosa':
        'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?w=600',
    'Veg Meals':
        'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=600',
    'Idly':
        'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=600',
    'White Sauce Pasta':
        'https://images.unsplash.com/photo-1645112411341-6c4fd023714a?w=600',
  };

  Future<void> addFood(int id) async {
    await db.addToCart(id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Added to Cart Successfully!'),
      ),
    );

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: Text(
          widget.category == 'All'
              ? 'All Food Items'
              : widget.category,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CartScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search food items...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
            ),
          ),

          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: db.getFoods(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final foods = snapshot.data!.where((food) {
                  final categoryMatches =
                      widget.category == 'All' ||
                      food['category'] == widget.category;

                  final searchMatches = food['name']
                      .toString()
                      .toLowerCase()
                      .contains(searchText.toLowerCase());

                  return categoryMatches && searchMatches;
                }).toList();

                if (foods.isEmpty) {
                  return const Center(
                    child: Text('No food items available'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: foods.length,
                  itemBuilder: (context, index) {
                    final food = foods[index];

                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            ClipRRect(
  borderRadius: BorderRadius.circular(12),
  child: Image.network(
    foodImages[food['name'].toString()] ??
        'https://images.unsplash.com/photo-1547592180-85f173990554?w=600',
    width: 85,
    height: 85,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) {
      return Container(
        width: 85,
        height: 85,
        color: const Color(0xFFFFE9A8),
        child: const Center(
          child: Text('No Image'),
        ),
      );
    },
  ),
),

                            const SizedBox(width: 15),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    food['name'].toString(),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    food['restaurant'].toString(),
                                    style: const TextStyle(
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    '₹${food['price']}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.deepOrange,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            ElevatedButton(
                              onPressed: () {
                                addFood(food['id'] as int);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber,
                                foregroundColor: Colors.black,
                              ),
                              child: const Text('ADD'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// CART PAGE

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final DatabaseHelper db = DatabaseHelper.instance;
  final Map<String, String> foodImages = {
  'Chicken Biryani':
      'https://images.unsplash.com/photo-1589302168068-964664d93dc0?w=600',
  'Masala Dosa':
      'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?w=600',
  'Veg Meals':
      'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=600',
  'Idly':
      'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=600',
  'White Sauce Pasta':
      'https://images.unsplash.com/photo-1645112411341-6c4fd023714a?w=600',
};

  Future<void> changeQuantity(int id, int quantity) async {
    await db.updateCartQuantity(id, quantity);
    setState(() {});
  }

  Future<void> removeItem(int id) async {
    await db.removeFromCart(id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        backgroundColor: Colors.amber,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: db.getCartItems(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final items = snapshot.data!;

          double total = 0;

          for (final item in items) {
            total +=
                (item['price'] as num).toDouble() *
                (item['quantity'] as int);
          }

          if (items.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 80,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Your Cart is Empty',
                    style: TextStyle(fontSize: 20),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];

                    final int id = item['cart_id'] as int;
                    final int quantity = item['quantity'] as int;
                    final double price =
                        (item['price'] as num).toDouble();

                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
leading: ClipRRect(
  borderRadius: BorderRadius.circular(10),
  child: Image.network(
    foodImages[item['name'].toString()] ??
        'https://images.unsplash.com/photo-1547592180-85f173990554?w=600',
    width: 65,
    height: 65,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) {
      return Container(
        width: 65,
        height: 65,
        color: const Color(0xFFFFE9A8),
        child: const Icon(Icons.fastfood),
      );
    },
  ),
),
                        title: Text(
                          item['name'].toString(),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          '${item['restaurant']}\n₹${price.toStringAsFixed(2)}',
                        ),
                        isThreeLine: true,
                        trailing: SizedBox(
                          width: 125,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle),
                                onPressed: () {
                                  changeQuantity(id, quantity - 1);
                                },
                              ),
                              Text('$quantity'),
                              IconButton(
                                icon: const Icon(Icons.add_circle),
                                onPressed: () {
                                  changeQuantity(id, quantity + 1);
                                },
                              ),
                            ],
                          ),
                        ),
                        onLongPress: () => removeItem(id),
                      ),
                    );
                  },
                ),
              ),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Amount',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '₹${total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepOrange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.all(15),
                        ),
                        onPressed: () {
                            Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => PaymentScreen(total: total),
                             ),
                          );
                       },
                        child: const Text(
                          'Place Your Order',
                          style: TextStyle(fontSize: 17),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class PaymentScreen extends StatefulWidget {
  final double total;

  const PaymentScreen({super.key, required this.total});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final DatabaseHelper db = DatabaseHelper.instance;

  String selectedPayment = 'Google Pay';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E7),
      appBar: AppBar(
        title: const Text('Payment'),
        backgroundColor: Colors.amber,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Payment Method',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            paymentOption('Google Pay', Icons.payment),
            paymentOption('PhonePe', Icons.phone_android),
            paymentOption('UPI', Icons.account_balance),
            paymentOption('Cash on Delivery', Icons.money),

            const Spacer(),

            Text(
              'Total Amount: ₹${widget.total.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Colors.deepOrange,
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.all(16),
                ),
              onPressed: () async {
  try {
    await db.placeOrder(selectedPayment);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => OrderPlacedScreen(
          paymentMethod: selectedPayment,
        ),
      )
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Order failed: $e')),
    );
  }
},
                child: const Text(
                  'Confirm Payment',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget paymentOption(String name, IconData icon) {
    return Card(
      child: RadioListTile<String>(
        value: name,
        groupValue: selectedPayment,
        title: Text(name),
        secondary: Icon(icon),
        onChanged: (value) {
          setState(() {
            selectedPayment = value!;
          });
        },
      ),
    );
  }
}

class OrderPlacedScreen extends StatelessWidget {
  final String paymentMethod;

  const OrderPlacedScreen({
    super.key,
    required this.paymentMethod,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 120,
              ),
              const SizedBox(height: 25),
              const Text(
                'Yay! Your Order Received',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Thank you for ordering with Foodie Cart!',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              Text('Payment Method: $paymentMethod'),
              const SizedBox(height: 35),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 35,
                    vertical: 15,
                  ),
                ),
                onPressed: () {
                  Navigator.popUntil(
                    context,
                    (route) => route.isFirst,
                  );
                },
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  final DatabaseHelper db = DatabaseHelper.instance;

  late Future<List<Map<String, dynamic>>> orders;

  @override
  void initState() {
    super.initState();
    orders = db.getOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E7),
      appBar: AppBar(
        title: const Text('My Orders'),
        backgroundColor: Colors.amber,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: orders,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final orderList = snapshot.data ?? [];

          if (orderList.isEmpty) {
            return const Center(
              child: Text(
                'No orders yet!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orderList.length,
            itemBuilder: (context, index) {
              final order = orderList[index];

              final date = DateTime.parse(
                order['order_date'].toString(),
              );

              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${order['id']}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Date: ${date.day}/${date.month}/${date.year}',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Total: ₹${(order['total'] as num).toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrange,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Status: ${order['status']}'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() =>
      _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final DatabaseHelper db = DatabaseHelper.instance;

  late Future<List<Map<String, dynamic>>> notifications;

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  void loadNotifications() {
    notifications = db.getNotifications();
  }

  IconData getNotificationIcon(String type) {
    switch (type) {
      case 'order':
        return Icons.restaurant;
      case 'payment':
        return Icons.payment;
      case 'offer':
        return Icons.local_offer;
      default:
        return Icons.notifications;
    }
  }

  Future<void> markAsRead(int id) async {
    await db.markNotificationRead(id);
    setState(() {
      loadNotifications();
    });
  }

  Future<void> clearAll() async {
    await db.clearNotifications();
    setState(() {
      loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E7),
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.amber,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Clear All',
            onPressed: clearAll,
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: notifications,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final notificationList = snapshot.data ?? [];

          if (notificationList.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off_outlined,
                    size: 75,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'No Notifications Yet',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: notificationList.length,
            itemBuilder: (context, index) {
              final item = notificationList[index];
              final isRead = item['is_read'] == 1;

              return Card(
                color: isRead ? Colors.white : const Color(0xFFFFEDB5),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.amber,
                    child: Icon(
                      getNotificationIcon(
                        item['type']?.toString() ?? '',
                      ),
                      color: Colors.black,
                    ),
                  ),
                  title: Text(
                    item['title']?.toString() ?? 'Notification',
                    style: TextStyle(
                      fontWeight:
                          isRead ? FontWeight.normal : FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${item['message']}\n${item['created_at']}',
                  ),
                  isThreeLine: true,
                  trailing: isRead
                      ? const Icon(Icons.check, color: Colors.green)
                      : const Icon(Icons.circle, color: Colors.orange, size: 12),
                  onTap: () => markAsRead(item['id'] as int),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

