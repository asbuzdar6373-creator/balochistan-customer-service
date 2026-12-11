
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:url_launcher/url_launcher.dart';

// ============================================================
// APP SETTINGS
// ============================================================

const Color primaryColor = Color(0xFF075E54);
const Color secondaryColor = Color(0xFF128C7E);
const Color backgroundColor = Color(0xFFF5F7F8);

const String shopWhatsApp = '923370335444';

final FirebaseFirestore db = FirebaseFirestore.instance;
final FirebaseAuth auth = FirebaseAuth.instance;

bool isUrdu = false;

String tr(String english, String urdu) {
  return isUrdu ? urdu : english;
}

// ============================================================
// PRODUCT DATA
// Prices are sample prices and can be changed.
// ============================================================

final List<Map<String, dynamic>> productCategories = [
  {
    'name': 'Chargers',
    'urdu': 'چارجرز',
    'products': [
      {
        'id': 101,
        'name': 'Fast Charger',
        'price': 1200,
        'image': '',
        'description': 'Fast charging adapter'
      },
      {
        'id': 102,
        'name': 'Normal Charger',
        'price': 600,
        'image': '',
        'description': 'Standard mobile charger'
      },
      {
        'id': 103,
        'name': 'Type-C Charger',
        'price': 1500,
        'image': '',
        'description': 'Type-C fast charger'
      },
    ],
  },
  {
    'name': 'Handsfree',
    'urdu': 'ہینڈز فری',
    'products': [
      {
        'id': 201,
        'name': 'Wired Handsfree',
        'price': 500,
        'image': '',
        'description': 'Wired handsfree'
      },
      {
        'id': 202,
        'name': 'Bluetooth Earbuds',
        'price': 1800,
        'image': '',
        'description': 'Wireless earbuds'
      },
      {
        'id': 203,
        'name': 'Neckband',
        'price': 2200,
        'image': '',
        'description': 'Bluetooth neckband'
      },
    ],
  },
  {
    'name': 'USB Cables',
    'urdu': 'یو ایس بی کیبلز',
    'products': [
      {
        'id': 301,
        'name': 'Type-C Cable',
        'price': 350,
        'image': '',
        'description': 'Type-C charging cable'
      },
      {
        'id': 302,
        'name': 'Micro USB Cable',
        'price': 300,
        'image': '',
        'description': 'Micro USB cable'
      },
      {
        'id': 303,
        'name': 'iPhone Cable',
        'price': 700,
        'image': '',
        'description': 'iPhone charging cable'
      },
    ],
  },
  {
    'name': 'Mobile Covers',
    'urdu': 'موبائل کور',
    'products': [
      {
        'id': 401,
        'name': 'Silicon Cover',
        'price': 400,
        'image': '',
        'description': 'Soft silicon mobile cover'
      },
      {
        'id': 402,
        'name': 'Hard Cover',
        'price': 500,
        'image': '',
        'description': 'Hard protective cover'
      },
      {
        'id': 403,
        'name': 'Fancy Cover',
        'price': 700,
        'image': '',
        'description': 'Fancy mobile cover'
      },
    ],
  },
  {
    'name': 'Screen Protectors',
    'urdu': 'اسکرین پروٹیکٹر',
    'products': [
      {
        'id': 501,
        'name': 'Tempered Glass',
        'price': 300,
        'image': '',
        'description': 'Screen protection glass'
      },
      {
        'id': 502,
        'name': 'Privacy Glass',
        'price': 600,
        'image': '',
        'description': 'Privacy screen protector'
      },
      {
        'id': 503,
        'name': 'Full Glue Glass',
        'price': 500,
        'image': '',
        'description': 'Full glue tempered glass'
      },
    ],
  },
  {
    'name': 'Power Banks',
    'urdu': 'پاور بینک',
    'products': [
      {
        'id': 601,
        'name': '10000mAh Power Bank',
        'price': 2500,
        'image': '',
        'description': '10000mAh power bank'
      },
      {
        'id': 602,
        'name': '20000mAh Power Bank',
        'price': 4000,
        'image': '',
        'description': '20000mAh power bank'
      },
    ],
  },
  {
    'name': 'Bluetooth Speakers',
    'urdu': 'بلوٹوتھ اسپیکرز',
    'products': [
      {
        'id': 701,
        'name': 'Mini Bluetooth Speaker',
        'price': 1500,
        'image': '',
        'description': 'Mini portable speaker'
      },
      {
        'id': 702,
        'name': 'Portable Speaker',
        'price': 2200,
        'image': '',
        'description': 'Portable Bluetooth speaker'
      },
      {
        'id': 703,
        'name': 'Large Bluetooth Speaker',
        'price': 3500,
        'image': '',
        'description': 'Large Bluetooth speaker'
      },
    ],
  },
  {
    'name': 'Car Chargers',
    'urdu': 'کار چارجرز',
    'products': [
      {
        'id': 801,
        'name': 'Dual USB Car Charger',
        'price': 800,
        'image': '',
        'description': 'Dual USB car charger'
      },
      {
        'id': 802,
        'name': 'Fast Type-C Car Charger',
        'price': 1200,
        'image': '',
        'description': 'Fast Type-C car charger'
      },
    ],
  },
  {
    'name': 'Mobile Stands',
    'urdu': 'موبائل اسٹینڈ',
    'products': [
      {
        'id': 901,
        'name': 'Foldable Mobile Stand',
        'price': 450,
        'image': '',
        'description': 'Foldable phone stand'
      },
      {
        'id': 902,
        'name': 'Adjustable Desk Stand',
        'price': 700,
        'image': '',
        'description': 'Adjustable desk stand'
      },
      {
        'id': 903,
        'name': 'Car Mobile Holder',
        'price': 900,
        'image': '',
        'description': 'Mobile holder for car'
      },
    ],
  },
  {
    'name': 'Memory Cards',
    'urdu': 'میموری کارڈز',
    'products': [
      {
        'id': 1001,
        'name': '32GB Memory Card',
        'price': 900,
        'image': '',
        'description': '32GB memory card'
      },
      {
        'id': 1002,
        'name': '64GB Memory Card',
        'price': 1400,
        'image': '',
        'description': '64GB memory card'
      },
      {
        'id': 1003,
        'name': '128GB Memory Card',
        'price': 2300,
        'image': '',
        'description': '128GB memory card'
      },
    ],
  },
  {
    'name': 'OTG Adapters',
    'urdu': 'او ٹی جی اڈاپٹر',
    'products': [
      {
        'id': 1101,
        'name': 'Type-C OTG',
        'price': 350,
        'image': '',
        'description': 'Type-C OTG adapter'
      },
      {
        'id': 1102,
        'name': 'Micro USB OTG',
        'price': 300,
        'image': '',
        'description': 'Micro USB OTG adapter'
      },
      {
        'id': 1103,
        'name': 'iPhone OTG',
        'price': 700,
        'image': '',
        'description': 'iPhone OTG adapter'
      },
    ],
  },
];

// ============================================================
// PHOTO COMPRESSION
// ============================================================

Future<String?> compressPhoto(File file) async {
  try {
    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);

    if (decoded == null) return null;

    final resized = img.copyResize(
      decoded,
      width: decoded.width > 700 ? 700 : decoded.width,
    );

    final compressed = img.encodeJpg(resized, quality: 55);

    return base64Encode(compressed);
  } catch (e) {
    debugPrint('Photo compression error: $e');
    return null;
  }
}

// ============================================================
// MAIN
// ============================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  runApp(const BalochistanCustomerService());
}

class BalochistanCustomerService extends StatelessWidget {
  const BalochistanCustomerService({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Balochistan Customer Service',
      theme: ThemeData(
        primaryColor: primaryColor,
        scaffoldBackgroundColor: backgroundColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

// ============================================================
// AUTH GATE
// ============================================================

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: auth.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const MainPage();
        }

        return const LoginPage();
      },
    );
  }
}

// ============================================================
// LOGIN PAGE
// ============================================================

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final phoneController = TextEditingController();
  bool loading = false;

  Future<void> login() async {
    if (phoneController.text.trim().isEmpty) {
      showMessage(context, 'Please enter your phone number');
      return;
    }

    setState(() => loading = true);

    try {
      await auth.signInAnonymously();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainPage()),
      );
    } catch (e) {
      showMessage(context, 'Login error: $e');
    }

    if (mounted) setState(() => loading = false);
  }

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(
                  Icons.phone_android,
                  size: 85,
                  color: primaryColor,
                ),
                const SizedBox(height: 15),
                const Text(
                  'Balochistan Customer Service',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text('Mobile Repairing & Accessories'),
                const SizedBox(height: 30),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Mobile Number',
                    prefixIcon: Icon(Icons.phone),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(15),
                    ),
                    onPressed: loading ? null : login,
                    child: loading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : const Text('Continue'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MAIN PAGE / BOTTOM NAVIGATION
// ============================================================

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedIndex = 0;

  final List<Widget> pages = const [
    HomeTab(),
    RepairTab(),
    UcTab(),
    OrdersTab(),
    SupportTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() => selectedIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.build),
            label: 'Repair',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sports_esports),
            label: 'UC',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'My Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.support_agent),
            label: 'Support',
          ),
        ],
      ),
    );
  }
}

// ============================================================
// HOME TAB
// ============================================================

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final Map<int, int> quantities = {};
  final TextEditingController searchController = TextEditingController();

  String searchText = '';

  int get cartCount {
    return quantities.values.fold(0, (sum, value) => sum + value);
  }

  int get cartTotal {
    int total = 0;

    for (final category in productCategories) {
      for (final product in category['products']) {
        final int id = product['id'];
        final int quantity = quantities[id] ?? 0;
        total += (product['price'] as int) * quantity;
      }
    }

    return total;
  }

  void openCategory(Map<String, dynamic> category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductCategoryPage(
          category: category,
          quantities: quantities,
          onQuantityChanged: (id, quantity) {
            setState(() {
              if (quantity <= 0) {
                quantities.remove(id);
              } else {
                quantities[id] = quantity;
              }
            });
          },
        ),
      ),
    ).then((_) => setState(() {}));
  }

  Future<void> checkout() async {
    if (cartCount == 0) {
      showMessage(context, 'Please add products to cart');
      return;
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AccessoryCheckoutDialog(
        quantities: quantities,
        total: cartTotal,
      ),
    );

    if (result == true && mounted) {
      setState(() => quantities.clear());
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredCategories = productCategories.where((category) {
      final name = '${category['name']} ${category['urdu']}';
      return name.toLowerCase().contains(searchText.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Balochistan Customer Service',
          style: TextStyle(fontSize: 17),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() => isUrdu = !isUrdu);
            },
            child: Text(
              isUrdu ? 'English' : 'اردو',
              style: const TextStyle(color: Colors.white),
            ),
          ),
          Stack(
            children: [
              IconButton(
                onPressed: checkout,
                icon: const Icon(Icons.shopping_cart),
              ),
              if (cartCount > 0)
                Positioned(
                  right: 5,
                  top: 5,
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: Colors.red,
                    child: Text(
                      '$cartCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('Welcome!', 'خوش آمدید!'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr(
                      'Mobile Repairing & Accessories',
                      'موبائل ریپئرنگ اور لوازمات',
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Quetta, Balochistan',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // KOCH CATEGORY SECTION
            Text(
              tr('Koch', 'کوچ'),
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              height: 43,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: productCategories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = productCategories[index];

                  final categoryQuantity =
                      (category['products'] as List).fold<int>(
                    0,
                    (sum, product) =>
                        sum + (quantities[product['id']] ?? 0),
                  );

                  return InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => openCategory(category),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: primaryColor),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          Text(
                            isUrdu
                                ? category['urdu']
                                : category['name'],
                            style: const TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (categoryQuantity > 0) ...[
                            const SizedBox(width: 5),
                            CircleAvatar(
                              radius: 9,
                              backgroundColor: primaryColor,
                              child: Text(
                                '$categoryQuantity',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() => searchText = value);
              },
              decoration: InputDecoration(
                hintText: tr(
                  'Search product category...',
                  'پروڈکٹ کیٹیگری تلاش کریں...',
                ),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: () {
                    searchController.clear();
                    setState(() => searchText = '');
                  },
                  icon: const Icon(Icons.clear),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              tr('Available Categories', 'دستیاب کیٹیگریز'),
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            if (filteredCategories.isEmpty)
              const Center(child: Text('No category found')),

            ...filteredCategories.map((category) {
              final products = category['products'] as List;

              final count = products.fold<int>(
                0,
                (sum, product) =>
                    sum + (quantities[product['id']] ?? 0),
              );

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE4F1EE),
                    child: Icon(
                      Icons.phone_android,
                      color: primaryColor,
                    ),
                  ),
                  title: Text(
                    isUrdu ? category['urdu'] : category['name'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text('${products.length} Products'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (count > 0)
                        Text(
                          '$count',
                          style: const TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      const Icon(Icons.arrow_forward_ios, size: 16),
                    ],
                  ),
                  onTap: () => openCategory(category),
                ),
              );
            }),

            const SizedBox(height: 15),

            if (cartCount > 0)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Cart Total',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Rs. $cartTotal',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: checkout,
                          child: const Text('Place Order'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// PRODUCT CATEGORY PAGE
// ============================================================

class ProductCategoryPage extends StatefulWidget {
  final Map<String, dynamic> category;
  final Map<int, int> quantities;
  final Function(int, int) onQuantityChanged;

  const ProductCategoryPage({
    super.key,
    required this.category,
    required this.quantities,
    required this.onQuantityChanged,
  });

  @override
  State<ProductCategoryPage> createState() =>
      _ProductCategoryPageState();
}

class _ProductCategoryPageState extends State<ProductCategoryPage> {
  @override
  Widget build(BuildContext context) {
    final products = widget.category['products'] as List;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isUrdu
              ? widget.category['urdu']
              : widget.category['name'],
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          final int id = product['id'];
          final int quantity = widget.quantities[id] ?? 0;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 85,
                    height: 85,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F0EF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.phone_android,
                      size: 42,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product['name'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          product['description'],
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Rs. ${product['price']}',
                          style: const TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: quantity > 0
                                  ? () {
                                      widget.onQuantityChanged(
                                        id,
                                        quantity - 1,
                                      );
                                      setState(() {});
                                    }
                                  : null,
                              icon: const Icon(
                                Icons.remove_circle,
                                color: primaryColor,
                              ),
                            ),
                            Text(
                              '$quantity',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () {
                                widget.onQuantityChanged(
                                  id,
                                  quantity + 1,
                                );
                                setState(() {});
                              },
                              icon: const Icon(
                                Icons.add_circle,
                                color: primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (quantity == 0)
                    ElevatedButton(
                      onPressed: () {
                        widget.onQuantityChanged(id, 1);
                        setState(() {});
                      },
                      child: const Text('ADD'),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ============================================================
// ACCESSORY CHECKOUT DIALOG
// ============================================================

class AccessoryCheckoutDialog extends StatefulWidget {
  final Map<int, int> quantities;
  final int total;

  const AccessoryCheckoutDialog({
    super.key,
    required this.quantities,
    required this.total,
  });

  @override
  State<AccessoryCheckoutDialog> createState() =>
      _AccessoryCheckoutDialogState();
}

class _AccessoryCheckoutDialogState
    extends State<AccessoryCheckoutDialog> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  bool loading = false;

  List<Map<String, dynamic>> get selectedProducts {
    final List<Map<String, dynamic>> result = [];

    for (final category in productCategories) {
      for (final product in category['products']) {
        final int quantity =
            widget.quantities[product['id']] ?? 0;

        if (quantity > 0) {
          result.add({
            'id': product['id'],
            'name': product['name'],
            'price': product['price'],
            'quantity': quantity,
            'subtotal': product['price'] * quantity,
          });
        }
      }
    }

    return result;
  }

  Future<void> placeOrder() async {
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty) {
      showMessage(context, 'Please fill all fields');
      return;
    }

    setState(() => loading = true);

    try {
      final user = auth.currentUser;

      if (user == null) {
        throw Exception('User not logged in');
      }

      await db.collection('bookings').add({
        'uid': user.uid,
        'type': 'accessory',
        'customerName': nameController.text.trim(),
        'phone': phoneController.text.trim(),
        'address': addressController.text.trim(),
        'products': selectedProducts,
        'total': widget.total,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      Navigator.pop(context, true);
      showMessage(context, 'Your order has been submitted');
    } catch (e) {
      showMessage(context, 'Order error: $e');
    }

    if (mounted) setState(() => loading = false);
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Complete Your Order'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Total: Rs. ${widget.total}'),
            const SizedBox(height: 15),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Customer Name',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: addressController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Delivery Address',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: loading ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: loading ? null : placeOrder,
          child: loading
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Submit Order'),
        ),
      ],
    );
  }
}

// ============================================================
// REPAIR TAB
// ============================================================

class RepairTab extends StatefulWidget {
  const RepairTab({super.key});

  @override
  State<RepairTab> createState() => _RepairTabState();
}

class _RepairTabState extends State<RepairTab> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final modelController = TextEditingController();
  final issueController = TextEditingController();
  final addressController = TextEditingController();

  final ImagePicker picker = ImagePicker();

  File? selectedPhoto;
  bool delivery = false;
  bool loading = false;

  Future<void> pickPhoto() async {
    final photo = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (photo != null) {
      setState(() => selectedPhoto = File(photo.path));
    }
  }

  Future<void> submitBooking() async {
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        modelController.text.trim().isEmpty ||
        issueController.text.trim().isEmpty) {
      showMessage(context, 'Please fill all required fields');
      return;
    }

    if (delivery && addressController.text.trim().isEmpty) {
      showMessage(context, 'Please enter your address');
      return;
    }

    setState(() => loading = true);

    try {
      final user = auth.currentUser;

      if (user == null) {
        throw Exception('User not logged in');
      }

      String? photoBase64;

      if (selectedPhoto != null) {
        photoBase64 = await compressPhoto(selectedPhoto!);
      }

      await db.collection('bookings').add({
        'uid': user.uid,
        'type': 'repair',
        'customerName': nameController.text.trim(),
        'phone': phoneController.text.trim(),
        'mobileModel': modelController.text.trim(),
        'issue': issueController.text.trim(),
        'delivery': delivery,
        'address': addressController.text.trim(),
        'photo': photoBase64,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      nameController.clear();
      phoneController.clear();
      modelController.clear();
      issueController.clear();
      addressController.clear();

      setState(() {
        selectedPhoto = null;
        delivery = false;
      });

      showMessage(context, 'Repair booking submitted successfully');
    } catch (e) {
      showMessage(context, 'Booking error: $e');
    }

    if (mounted) setState(() => loading = false);
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    modelController.dispose();
    issueController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mobile Repair Booking')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Book Your Mobile Repair',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            _field(nameController, 'Customer Name', Icons.person),
            const SizedBox(height: 12),
            _field(
              phoneController,
              'Phone Number',
              Icons.phone,
              type: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            _field(modelController, 'Mobile Model', Icons.phone_android),
            const SizedBox(height: 12),
            _field(
              issueController,
              'Describe Mobile Problem',
              Icons.report_problem,
              lines: 4,
            ),
            const SizedBox(height: 15),
            OutlinedButton.icon(
              onPressed: pickPhoto,
              icon: const Icon(Icons.image),
              label: const Text('Upload Problem Photo'),
            ),
            if (selectedPhoto != null) ...[
              const SizedBox(height: 10),
              _SelectedPhoto(
                file: selectedPhoto!,
                onRemove: () {
                  setState(() => selectedPhoto = null);
                },
              ),
            ],
            const SizedBox(height: 15),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Home Pickup / Delivery'),
              subtitle: const Text('Request service at your address'),
              value: delivery,
              onChanged: (value) {
                setState(() => delivery = value);
              },
            ),
            if (delivery) ...[
              const SizedBox(height: 10),
              _field(
                addressController,
                'Your Complete Address',
                Icons.location_on,
                lines: 2,
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(15),
                ),
                onPressed: loading ? null : submitBooking,
                child: loading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text('Submit Repair Booking'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// UC TAB
// ============================================================

class UcTab extends StatefulWidget {
  const UcTab({super.key});

  @override
  State<UcTab> createState() => _UcTabState();
}

class _UcTabState extends State<UcTab> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final playerController = TextEditingController();
  final amountController = TextEditingController();

  final ImagePicker picker = ImagePicker();

  File? receiptPhoto;
  bool loading = false;

  Future<void> pickReceipt() async {
    final photo = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (photo != null) {
      setState(() => receiptPhoto = File(photo.path));
    }
  }

  Future<void> submitUcOrder() async {
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        playerController.text.trim().isEmpty ||
        amountController.text.trim().isEmpty) {
      showMessage(context, 'Please fill all fields');
      return;
    }

    setState(() => loading = true);

    try {
      final user = auth.currentUser;

      if (user == null) {
        throw Exception('User not logged in');
      }

      String? receipt;

      if (receiptPhoto != null) {
        receipt = await compressPhoto(receiptPhoto!);
      }

      await db.collection('bookings').add({
        'uid': user.uid,
        'type': 'uc',
        'customerName': nameController.text.trim(),
        'phone': phoneController.text.trim(),
        'playerId': playerController.text.trim(),
        'amount': amountController.text.trim(),
        'receipt': receipt,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      nameController.clear();
      phoneController.clear();
      playerController.clear();
      amountController.clear();

      setState(() => receiptPhoto = null);

      showMessage(context, 'UC order submitted successfully');
    } catch (e) {
      showMessage(context, 'UC order error: $e');
    }

    if (mounted) setState(() => loading = false);
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    playerController.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('UC Order')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(
              Icons.sports_esports,
              size: 70,
              color: primaryColor,
            ),
            const Text(
              'UC Purchase Order',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            _field(nameController, 'Customer Name', Icons.person),
            const SizedBox(height: 12),
            _field(
              phoneController,
              'Phone Number',
              Icons.phone,
              type: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            _field(playerController, 'Player ID', Icons.gamepad),
            const SizedBox(height: 12),
            _field(
              amountController,
              'UC Amount',
              Icons.monetization_on,
              type: TextInputType.number,
            ),
            const SizedBox(height: 15),
            OutlinedButton.icon(
              onPressed: pickReceipt,
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload Payment Receipt'),
            ),
            if (receiptPhoto != null) ...[
              const SizedBox(height: 10),
              _SelectedPhoto(
                file: receiptPhoto!,
                onRemove: () {
                  setState(() => receiptPhoto = null);
                },
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : submitUcOrder,
                child: loading
                    ? const CircularProgressIndicator()
                    : const Text('Submit UC Order'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// MY ORDERS TAB
// ============================================================

class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please login first')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: StreamBuilder<QuerySnapshot>(
        stream: db
            .collection('bookings')
            .where('uid', isEqualTo: user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final documents = snapshot.data?.docs ?? [];

          if (documents.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long,
                    size: 65,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 10),
                  Text('No orders found'),
                ],
              ),
            );
          }

          final sortedDocuments = [...documents];

          sortedDocuments.sort((a, b) {
            final aData = a.data() as Map<String, dynamic>;
            final bData = b.data() as Map<String, dynamic>;

            final aTime = aData['createdAt'] as Timestamp?;
            final bTime = bData['createdAt'] as Timestamp?;

            return (bTime?.millisecondsSinceEpoch ?? 0)
                .compareTo(aTime?.millisecondsSinceEpoch ?? 0);
          });

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: sortedDocuments.length,
            itemBuilder: (context, index) {
              final doc = sortedDocuments[index];
              final data = doc.data() as Map<String, dynamic>;

              final type = data['type'] ?? 'booking';
              final status = data['status'] ?? 'Pending';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            type.toString().toUpperCase(),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: status.toString().toLowerCase() ==
                                      'completed'
                                  ? Colors.green.shade100
                                  : Colors.orange.shade100,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              status,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                      Text(
                        'Name: ${data['customerName'] ?? ''}',
                      ),
                      Text(
                        'Phone: ${data['phone'] ?? ''}',
                      ),
                      if (type == 'repair') ...[
                        Text(
                          'Mobile: ${data['mobileModel'] ?? ''}',
                        ),
                        Text(
                          'Problem: ${data['issue'] ?? ''}',
                        ),
                        Text(
                          'Home Delivery: ${data['delivery'] == true ? 'Yes' : 'No'}',
                        ),
                      ],
                      if (type == 'uc') ...[
                        Text(
                          'Player ID: ${data['playerId'] ?? ''}',
                        ),
                        Text(
                          'UC Amount: ${data['amount'] ?? ''}',
                        ),
                      ],
                      if (type == 'accessory') ...[
                        Text(
                          'Total: Rs. ${data['total'] ?? 0}',
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Products:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        ...(data['products'] as List? ?? [])
                            .map((product) {
                          return Text(
                            '${product['name']} x ${product['quantity']}',
                          );
                        }),
                      ],
                      if (data['address'] != null &&
                          data['address'].toString().isNotEmpty)
                        Text('Address: ${data['address']}'),
                      if (data['photo'] != null)
                        _Base64Image(
                          encoded: data['photo'],
                          title: 'Repair Photo',
                        ),
                      if (data['receipt'] != null)
                        _Base64Image(
                          encoded: data['receipt'],
                          title: 'Payment Receipt',
                        ),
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

// ============================================================
// CUSTOMER SUPPORT TAB
// ============================================================

class SupportTab extends StatelessWidget {
  const SupportTab({super.key});

  Future<void> openWhatsApp() async {
    final uri = Uri.parse(
      'https://wa.me/$shopWhatsApp?text=${Uri.encodeComponent('Assalam o Alaikum, I need help.') }',
    );

    await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Customer Support')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.support_agent,
              size: 90,
              color: primaryColor,
            ),
            const SizedBox(height: 15),
            const Text(
              'How can we help you?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Contact our support team for mobile repair, '
              'accessories and order-related questions.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(15),
                ),
                onPressed: openWhatsApp,
                icon: const Icon(Icons.chat),
                label: const Text('Chat on WhatsApp'),
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'WhatsApp: 03370335444',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text('Location: Quetta, Balochistan'),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// REUSABLE TEXT FIELD
// ============================================================

Widget _field(
  TextEditingController controller,
  String label,
  IconData icon, {
  int lines = 1,
  TextInputType type = TextInputType.text,
}) {
  return TextField(
    controller: controller,
    maxLines: lines,
    keyboardType: type,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      alignLabelWithHint: lines > 1,
    ),
  );
}

// ============================================================
// SELECTED PHOTO PREVIEW
// ============================================================

class _SelectedPhoto extends StatelessWidget {
  final File file;
  final VoidCallback onRemove;

  const _SelectedPhoto({
    required this.file,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            file,
            width: 150,
            height: 120,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          right: 4,
          top: 4,
          child: IconButton(
            onPressed: onRemove,
            icon: const Icon(
              Icons.cancel,
              color: Colors.red,
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// FIRESTORE BASE64 IMAGE PREVIEW
// ============================================================

class _Base64Image extends StatelessWidget {
  final String encoded;
  final String title;

  const _Base64Image({
    required this.encoded,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    try {
      final bytes = base64Decode(encoded);

      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Image.memory(
              bytes,
              height: 140,
              width: 140,
              fit: BoxFit.cover,
            ),
          ],
        ),
      );
    } catch (_) {
      return const SizedBox.shrink();
    }
  }
}

// ============================================================
// MESSAGE HELPER
// ============================================================

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}
