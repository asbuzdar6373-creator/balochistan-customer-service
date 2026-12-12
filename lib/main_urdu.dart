
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const BalochistanApp());
}


// LANGUAGE SUPPORT (English / Urdu)
final ValueNotifier<bool> appUrdu = ValueNotifier<bool>(false);

String tr(String english) {
  if (!appUrdu.value) return english;
  const translations = <String, String>{
    'Home': 'ہوم', 'Cart': 'کارٹ', 'Orders': 'آرڈرز',
    'Repair': 'موبائل مرمت', 'PUBG UC': 'پب جی یو سی',
    'Support': 'مدد', 'Welcome!': 'خوش آمدید!',
    'Mobile Repairing & Accessories': 'موبائل مرمت اور لوازمات',
    'Quality Service at Your Doorstep': 'آپ کی دہلیز پر معیاری سروس',
    'Categories': 'کیٹیگریز', 'Featured Accessories': 'منتخب لوازمات',
    'Quetta': 'کوئٹہ', 'Logout': 'لاگ آؤٹ',
    'My Cart': 'میرا کارٹ', 'Your cart is empty': 'آپ کا کارٹ خالی ہے',
    'Total Amount': 'کل رقم', 'Proceed to Checkout': 'چیک آؤٹ جاری رکھیں',
    'Checkout': 'چیک آؤٹ', 'Customer Information': 'کسٹمر کی معلومات',
    'Full Name': 'پورا نام', 'Phone Number': 'فون نمبر',
    'Delivery Address': 'ڈیلیوری کا پتہ', 'Place Order': 'آرڈر جمع کریں',
    'Mobile Repair Booking': 'موبائل مرمت کی بکنگ',
    'Customer Name': 'کسٹمر کا نام', 'Mobile Model': 'موبائل ماڈل',
    'Describe Mobile Problem': 'موبائل کا مسئلہ بیان کریں',
    'Service Type': 'سروس کی قسم', 'At Shop': 'دکان پر',
    'Home Delivery': 'گھر پر ڈیلیوری',
    'Submit Repair Booking': 'مرمت کی بکنگ جمع کریں',
    'PUBG UC Order': 'پب جی یو سی آرڈر', 'PUBG UC Top Up': 'پب جی یو سی ٹاپ اپ',
    'PUBG Player ID': 'پب جی پلیئر آئی ڈی', 'Player Name': 'پلیئر کا نام',
    'Mobile Number': 'موبائل نمبر', 'Select UC Package': 'یو سی پیکج منتخب کریں',
    'Attach Payment / Order Picture': 'ادائیگی / آرڈر کی تصویر لگائیں',
    'Choose Camera or Gallery': 'کیمرہ یا گیلری منتخب کریں',
    'Submit UC Order': 'یو سی آرڈر جمع کریں', 'My Orders': 'میرے آرڈرز',
    'No orders found': 'کوئی آرڈر نہیں ملا',
    'Customer Support': 'کسٹمر سپورٹ', 'How can we help you?': 'ہم آپ کی کیا مدد کر سکتے ہیں؟',
    'Contact our support team for assistance.': 'مدد کے لیے ہماری سپورٹ ٹیم سے رابطہ کریں۔',
    'Chat on WhatsApp': 'واٹس ایپ پر رابطہ کریں',
    'No products available': 'کوئی پروڈکٹ دستیاب نہیں',
    'English': 'انگریزی', 'اردو': 'اردو',
  };
  return translations[english] ?? english;
}

const Color bgColor = Color(0xFF0B1120);
const Color cardColor = Color(0xFF172337);
const Color primaryColor = Color(0xFF16C7A0);
const Color mutedColor = Color(0xFF9BAAC0);

class Product {
  final String name;
  final String category;
  final double price;
  final String imageUrl;

  const Product(this.name, this.category, this.price, this.imageUrl);
}

final List<String> categories = [
  'Chargers',
  'Handsfree',
  'USB Cables',
  'Mobile Covers',
  'Screen Protectors',
  'Power Banks',
  'Bluetooth Speakers',
  'Other Accessories',
  'Computer Accessories',
  'Electronic',
  'MP3',
  'Modem / Router',
];

const String chargerPhoto =
    'https://images.unsplash.com/photo-1583863788434-e58a36330cf0?w=500';
const String headphonePhoto =
    'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500';
const String cablePhoto =
    'https://images.unsplash.com/photo-1615526675159-e248c3021d3f?w=500';
const String coverPhoto =
    'https://images.unsplash.com/photo-1601593346740-925612772716?w=500';
const String powerBankPhoto =
    'https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5?w=500';
const String speakerPhoto =
    'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?w=500';
const String computerPhoto =
    'https://images.unsplash.com/photo-1527814050087-3793815479db?w=500';
const String routerPhoto =
    'https://images.unsplash.com/photo-1606904825846-647eb07f5be2?w=500';
const String electricPhoto =
    'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=500';

final List<Product> products = [
  Product('Fast Charger', 'Chargers', 1200, chargerPhoto),
  Product('Original Charger', 'Chargers', 1800, chargerPhoto),
  Product('Type-C Charger', 'Chargers', 1500, chargerPhoto),
  Product('Wired Handsfree', 'Handsfree', 500, headphonePhoto),
  Product('Bluetooth Handsfree', 'Handsfree', 2500, headphonePhoto),
  Product('Gaming Handsfree', 'Handsfree', 1800, headphonePhoto),
  Product('Type-C Cable', 'USB Cables', 350, cablePhoto),
  Product('iPhone Cable', 'USB Cables', 700, cablePhoto),
  Product('Fast Charging Cable', 'USB Cables', 600, cablePhoto),
  Product('Silicone Cover', 'Mobile Covers', 400, coverPhoto),
  Product('Premium Cover', 'Mobile Covers', 800, coverPhoto),
  Product('Tempered Glass', 'Screen Protectors', 300, coverPhoto),
  Product('Privacy Glass', 'Screen Protectors', 600, coverPhoto),
  Product('Power Bank 10000mAh', 'Power Banks', 3500, powerBankPhoto),
  Product('Power Bank 20000mAh', 'Power Banks', 5500, powerBankPhoto),
  Product('Bluetooth Speaker', 'Bluetooth Speakers', 2200, speakerPhoto),
  Product('Computer Mouse', 'Computer Accessories', 900, computerPhoto),
  Product('Computer Keyboard', 'Computer Accessories', 1800, computerPhoto),
  Product('USB Flash Drive', 'Computer Accessories', 1200, computerPhoto),
  Product('LED Bulb', 'Electric', 350, electricPhoto),
  Product('Extension Board', 'Electric', 1000, electricPhoto),
  Product('Electric Adapter', 'Electric', 500, chargerPhoto),
  Product('MP3 Player', 'MP3', 1800, speakerPhoto),
  Product('MP3 Memory Card', 'MP3', 700, computerPhoto),
  Product('MP3 Cable', 'MP3', 300, cablePhoto),
  Product('WiFi Modem', 'Modem / Router', 3500, routerPhoto),
  Product('WiFi Router', 'Modem / Router', 4500, routerPhoto),
  Product('Router Adapter', 'Modem / Router', 800, chargerPhoto),
  Product('Other Accessory', 'Other Accessories', 500, coverPhoto),
];

class BalochistanApp extends StatelessWidget {
  const BalochistanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Balochistan Customer Service',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bgColor,
        primaryColor: primaryColor,
        colorScheme: const ColorScheme.dark(
          primary: primaryColor,
          surface: cardColor,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: bgColor,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardColor: cardColor,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: cardColor,
          hintStyle: const TextStyle(color: mutedColor),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        useMaterial3: true,
      ),
      home: ValueListenableBuilder<bool>(
        valueListenable: appUrdu,
        builder: (context, isUrdu, child) => Directionality(
          textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
          child: AuthGate(),
        ),
      ),
    );
  }
}

// AUTHENTICATION

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const MainScreen();
        }

        return const LoginPage();
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();

  bool loading = false;
  bool obscure = true;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  Future<void> login() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      message('Please enter email and password');
      return;
    }

    setState(() => loading = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text,
      );
    } on FirebaseAuthException catch (e) {
      message(e.message ?? 'Login failed');
    } catch (e) {
      message('Error: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> signup() async {
    if (email.text.trim().isEmpty || password.text.length < 6) {
      message('Enter email and a password of at least 6 characters');
      return;
    }

    setState(() => loading = true);

    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text,
      );
      message('Account created successfully');
    } on FirebaseAuthException catch (e) {
      message(e.message ?? 'Account creation failed');
    } catch (e) {
      message('Error: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> forgotPassword() async {
    if (email.text.trim().isEmpty) {
      message('Please enter your email first');
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email.text.trim(),
      );
      message('Password reset email has been sent');
    } on FirebaseAuthException catch (e) {
      message(e.message ?? 'Unable to send reset email');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              const Icon(
                Icons.phone_android,
                color: primaryColor,
                size: 75,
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
              const SizedBox(height: 35),
              const Text(
                'Customer Login',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: password,
                obscureText: obscure,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() => obscure = !obscure);
                    },
                    icon: Icon(
                      obscure ? Icons.visibility : Icons.visibility_off,
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: loading ? null : forgotPassword,
                  child: const Text('Forgot Password?'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : login,
                  child: Padding(
                    padding: const EdgeInsets.all(13),
                    child: loading
                        ? const CircularProgressIndicator()
                        : const Text('LOGIN'),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: loading ? null : signup,
                  child: const Text('CREATE NEW ACCOUNT'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// MAIN SCREEN

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedTab = 0;
  final Map<Product, int> cart = {};

  int get cartCount =>
      cart.values.fold(0, (sum, quantity) => sum + quantity);

  double get cartTotal {
    double total = 0;
    cart.forEach((product, quantity) {
      total += product.price * quantity;
    });
    return total;
  }

  void addProduct(Product product) {
    setState(() {
      cart[product] = (cart[product] ?? 0) + 1;
    });
  }

  void decreaseProduct(Product product) {
    setState(() {
      if (cart.containsKey(product)) {
        if (cart[product]! > 1) {
          cart[product] = cart[product]! - 1;
        } else {
          cart.remove(product);
        }
      }
    });
  }

  Future<void> placeOrder(
    String name,
    String phone,
    String address,
  ) async {
    if (cart.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;

    final orderItems = cart.entries.map((entry) {
      return {
        'product': entry.key.name,
        'category': entry.key.category,
        'price': entry.key.price,
        'quantity': entry.value,
      };
    }).toList();

    final total = cartTotal;

    try {
      await FirebaseFirestore.instance.collection('orders').add({
        'customerName': name,
        'phone': phone,
        'address': address,
        'email': user?.email ?? '',
        'userId': user?.uid ?? '',
        'items': orderItems,
        'total': total,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() {
        cart.clear();
        selectedTab = 0;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order submitted successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order failed: $e')),
      );
    }
  }

  void openCategory(String category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryPage(
          category: category,
          cart: cart,
          onAdd: addProduct,
          onDecrease: decreaseProduct,
        ),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        cart: cart,
        onAdd: addProduct,
        onDecrease: decreaseProduct,
        onCategoryTap: openCategory,
      ),
      CartPage(
        cart: cart,
        total: cartTotal,
        onAdd: addProduct,
        onDecrease: decreaseProduct,
        onCheckout: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CheckoutPage(onSubmit: placeOrder),
            ),
          );
        },
      ),
      const OrdersPage(),
      const RepairPage(),
      const UCPage(),
      const SupportPage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: selectedTab,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: cardColor,
        indicatorColor: primaryColor.withOpacity(0.2),
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          setState(() => selectedTab = index);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: primaryColor),
            label: tr('Home'),
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            label: tr('Cart'),
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: tr('Orders'),
          ),
          const NavigationDestination(
            icon: Icon(Icons.build_circle_outlined),
            label: tr('Repair'),
          ),
          const NavigationDestination(
            icon: Icon(Icons.sports_esports_outlined),
            label: tr('PUBG UC'),
          ),
          const NavigationDestination(
            icon: Icon(Icons.support_agent),
            label: tr('Support'),
          ),
        ],
      ),
    );
  }
}

// HOME SCREEN

class HomePage extends StatelessWidget {
  final Map<Product, int> cart;
  final Function(Product) onAdd;
  final Function(Product) onDecrease;
  final Function(String) onCategoryTap;

  const HomePage({
    super.key,
    required this.cart,
    required this.onAdd,
    required this.onDecrease,
    required this.onCategoryTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.phone_android,
                        color: primaryColor,
                        size: 34,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Balochistan',
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Customer Service',
                              style: TextStyle(color: mutedColor),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.location_on,
                        color: primaryColor,
                      ),
                      Text(tr('Quetta')),
                      TextButton(
                        onPressed: () => appUrdu.value = !appUrdu.value,
                        child: Text(appUrdu.value ? 'English' : 'اردو'),
                      ),
                      IconButton(
                        tooltip: 'Logout',
                        onPressed: () async {
                          await FirebaseAuth.instance.signOut();
                        },
                        icon: const Icon(
                          Icons.logout,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF087F70),
                          Color(0xFF172337),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Welcome!'),
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(tr('Mobile Repairing & Accessories')),
                        SizedBox(height: 8),
                        Text(
                          tr('Quality Service at Your Doorstep'),
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    tr('Categories'),
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 45,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: 20),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        return GestureDetector(
                          onTap: () => onCategoryTap(category),
                          child: Center(
                            child: Text(
                              category,
                              style: const TextStyle(
                                color: primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    tr('Featured Accessories'),
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final product = products[index];
                  final quantity = cart[product] ?? 0;

                  return Container(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => onCategoryTap(product.category),
                            child: SizedBox(
                              width: double.infinity,
                              child: Image.network(
                                product.imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Center(
                                  child: Icon(
                                    Icons.image_not_supported,
                                    size: 40,
                                    color: mutedColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(9, 7, 9, 2),
                          child: Text(
                            product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 9),
                          child: Text(
                            'Rs. ${product.price.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 4,
                            right: 4,
                            bottom: 4,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () => onDecrease(product),
                                icon: const Icon(
                                  Icons.remove_circle_outline,
                                  size: 21,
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
                                onPressed: () => onAdd(product),
                                icon: const Icon(
                                  Icons.add_circle,
                                  color: primaryColor,
                                  size: 21,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
                childCount: products.length,
              ),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.68,
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: 25),
          ),
        ],
      ),
    );
  }
}

// CATEGORY PRODUCTS

class CategoryPage extends StatelessWidget {
  final String category;
  final Map<Product, int> cart;
  final Function(Product) onAdd;
  final Function(Product) onDecrease;

  const CategoryPage({
    super.key,
    required this.category,
    required this.cart,
    required this.onAdd,
    required this.onDecrease,
  });

  @override
  Widget build(BuildContext context) {
    final items = products.where((p) => p.category == category).toList();

    return Scaffold(
      appBar: AppBar(title: Text(category)),
      body: items.isEmpty
          ? Center(child: Text(tr('No products available')))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final product = items[index];
                return ProductCard(
                  product: product,
                  quantity: cart[product] ?? 0,
                  onAdd: () => onAdd(product),
                  onDecrease: () => onDecrease(product),
                );
              },
            ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onDecrease;

  const ProductCard({
    super.key,
    required this.product,
    required this.quantity,
    required this.onAdd,
    required this.onDecrease,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              product.imageUrl,
              height: 65,
              width: 65,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 65,
                width: 65,
                color: bgColor,
                child: const Icon(
                  Icons.image_not_supported,
                  color: mutedColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Text(
                  'Rs. ${product.price.toStringAsFixed(0)}',
                  style: const TextStyle(color: primaryColor),
                ),
                if (quantity > 0)
                  Text(
                    'Selected: $quantity',
                    style: const TextStyle(color: mutedColor),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDecrease,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text('$quantity'),
          IconButton(
            onPressed: onAdd,
            icon: const Icon(
              Icons.add_circle,
              color: primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

// CART

class CartPage extends StatelessWidget {
  final Map<Product, int> cart;
  final double total;
  final Function(Product) onAdd;
  final Function(Product) onDecrease;
  final VoidCallback onCheckout;

  const CartPage({
    super.key,
    required this.cart,
    required this.total,
    required this.onAdd,
    required this.onDecrease,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('My Cart'))),
      body: cart.isEmpty
          ? Center(child: Text(tr('Your cart is empty')))
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: cart.entries.map((entry) {
                      return ProductCard(
                        product: entry.key,
                        quantity: entry.value,
                        onAdd: () => onAdd(entry.key),
                        onDecrease: () => onDecrease(entry.key),
                      );
                    }).toList(),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  color: cardColor,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(tr('Total Amount')),
                          Text(
                            'Rs. ${total.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: primaryColor,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: onCheckout,
                          child: Text(tr('Proceed to Checkout')),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

// CHECKOUT

class CheckoutPage extends StatefulWidget {
  final Future<void> Function(String, String, String) onSubmit;

  const CheckoutPage({super.key, required this.onSubmit});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  bool submitting = false;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    super.dispose();
  }

  Future<void> submitOrder() async {
    if (name.text.trim().isEmpty ||
        phone.text.trim().isEmpty ||
        address.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all fields')),
      );
      return;
    }

    setState(() => submitting = true);

    await widget.onSubmit(
      name.text.trim(),
      phone.text.trim(),
      address.text.trim(),
    );

    if (mounted) setState(() => submitting = false);

    if (mounted && Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Checkout'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            tr('Customer Information'),
            style: TextStyle(fontSize: 20),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: name,
            decoration: InputDecoration(labelText: tr('Full Name')),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: tr('Phone Number')),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: address,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: tr('Delivery Address'),
            ),
          ),
          const SizedBox(height: 25),
          ElevatedButton(
            onPressed: submitting ? null : submitOrder,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: submitting
                  ? const CircularProgressIndicator()
                  : const Text('Place Order'),
            ),
          ),
        ],
      ),
    );
  }
}

// REPAIR BOOKING

class RepairPage extends StatefulWidget {
  const RepairPage({super.key});

  @override
  State<RepairPage> createState() => _RepairPageState();
}

class _RepairPageState extends State<RepairPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final model = TextEditingController();
  final issue = TextEditingController();

  String serviceType = 'At Shop';
  bool submitting = false;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    model.dispose();
    issue.dispose();
    super.dispose();
  }

  Future<void> submitRepair() async {
    if (name.text.trim().isEmpty ||
        phone.text.trim().isEmpty ||
        model.text.trim().isEmpty ||
        issue.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() => submitting = true);

    try {
      await FirebaseFirestore.instance.collection('repair_bookings').add({
        'name': name.text.trim(),
        'phone': phone.text.trim(),
        'mobileModel': model.text.trim(),
        'issue': issue.text.trim(),
        'serviceType': serviceType,
        'userId': FirebaseAuth.instance.currentUser?.uid ?? '',
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      name.clear();
      phone.clear();
      model.clear();
      issue.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Repair booking submitted!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booking failed: $e')),
      );
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Mobile Repair Booking'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: name,
            decoration: InputDecoration(labelText: tr('Customer Name')),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: tr('Phone Number')),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: model,
            decoration: InputDecoration(labelText: tr('Mobile Model')),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: issue,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: tr('Describe Mobile Problem'),
            ),
          ),
          const SizedBox(height: 15),
          Text(tr('Service Type')),
          DropdownButton<String>(
            value: serviceType,
            isExpanded: true,
            items: const [
              DropdownMenuItem(
                value: 'At Shop',
                child: Text('At Shop'),
              ),
              DropdownMenuItem(
                value: 'Home Delivery',
                child: Text('Home Delivery'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => serviceType = value);
              }
            },
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: submitting ? null : submitRepair,
            child: submitting
                ? const CircularProgressIndicator()
                : const Text('Submit Repair Booking'),
          ),
        ],
      ),
    );
  }
}

// PUBG UC SERVICE

class UCPage extends StatefulWidget {
  const UCPage({super.key});

  @override
  State<UCPage> createState() => _UCPageState();
}

class _UCPageState extends State<UCPage> {
  final playerId = TextEditingController();
  final playerName = TextEditingController();
  final phone = TextEditingController();

  final ImagePicker picker = ImagePicker();

  String selectedPackage = '60 UC';
  File? selectedImage;
  bool submitting = false;

  final List<String> packages = [
    '60 UC',
    '325 UC',
    '660 UC',
    '1800 UC',
    '3850 UC',
    '8100 UC',
  ];

  @override
  void dispose() {
    playerId.dispose();
    playerName.dispose();
    phone.dispose();
    super.dispose();
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 75,
      );

      if (image != null && mounted) {
        setState(() => selectedImage = File(image.path));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Image selection failed: $e')),
      );
    }
  }

  void showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.camera_alt,
                  color: primaryColor,
                ),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library,
                  color: primaryColor,
                ),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> submitUCOrder() async {
    if (playerId.text.trim().isEmpty ||
        playerName.text.trim().isEmpty ||
        phone.text.trim().isEmpty ||
        selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all fields and attach a picture'),
        ),
      );
      return;
    }

    setState(() => submitting = true);

    try {
      final orderRef = FirebaseDatabase.instance
          .ref()
          .child('pubg_uc_orders')
          .push();

      final imageRef = FirebaseStorage.instance
          .ref()
          .child('pubg_uc_images')
          .child('${orderRef.key}.jpg');

      await imageRef.putFile(selectedImage!);
      final imageUrl = await imageRef.getDownloadURL();

      await orderRef.set({
        'playerId': playerId.text.trim(),
        'playerName': playerName.text.trim(),
        'phone': phone.text.trim(),
        'package': selectedPackage,
        'imageUrl': imageUrl,
        'userId': FirebaseAuth.instance.currentUser?.uid ?? '',
        'status': 'Pending',
        'createdAt': ServerValue.timestamp,
      });

      if (!mounted) return;

      playerId.clear();
      playerName.clear();
      phone.clear();

      setState(() {
        selectedImage = null;
        selectedPackage = '60 UC';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PUBG UC order submitted successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('UC order failed: $e')),
      );
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('PUBG UC Order'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(
            Icons.sports_esports,
            color: primaryColor,
            size: 65,
          ),
          const SizedBox(height: 15),
          Text(
            tr('PUBG UC Top Up'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: playerId,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'PUBG Player ID',
              prefixIcon: Icon(Icons.numbers),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: playerName,
            decoration: const InputDecoration(
              labelText: 'Player Name',
              prefixIcon: Icon(Icons.person),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Mobile Number',
              prefixIcon: Icon(Icons.phone),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Select UC Package',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: selectedPackage,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.shopping_bag),
            ),
            items: packages.map((item) {
              return DropdownMenuItem(
                value: item,
                child: Text(item),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => selectedPackage = value);
              }
            },
          ),
          const SizedBox(height: 20),
          const Text(
            'Attach Payment / Order Picture',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: showImageOptions,
            child: Container(
              height: 160,
              width: double.infinity,
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: primaryColor),
              ),
              child: selectedImage == null
                  ? const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_a_photo,
                          color: primaryColor,
                          size: 40,
                        ),
                        SizedBox(height: 8),
                        Text(tr('Choose Camera or Gallery')),
                      ],
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.file(
                        selectedImage!,
                        fit: BoxFit.contain,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 25),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: submitting ? null : submitUCOrder,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: submitting
                    ? const CircularProgressIndicator()
                    : Text(tr('Submit UC Order')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ORDERS

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: Text(tr('My Orders'))),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: userId)
            .orderBy('createdAt', descending: true)
            .limit(50)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load orders'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text(tr('No orders found')));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                color: cardColor,
                child: ListTile(
                  leading: const Icon(
                    Icons.shopping_bag,
                    color: primaryColor,
                  ),
                  title: Text(data['customerName'] ?? 'Customer'),
                  subtitle: Text(
                    'Phone: ${data['phone'] ?? ''}\n'
                    'Status: ${data['status'] ?? 'Pending'}',
                  ),
                  trailing: Text(
                    'Rs. ${data['total'] ?? 0}',
                    style: const TextStyle(color: primaryColor),
                  ),
                  isThreeLine: true,
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

// CUSTOMER SUPPORT

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  Future<void> openWhatsApp() async {
    final uri = Uri.parse('https://wa.me/923370335444');

    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Customer Support'))),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.support_agent,
                size: 85,
                color: primaryColor,
              ),
              const SizedBox(height: 20),
              Text(
                tr('How can we help you?'),
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                tr('Contact our support team for assistance.'),
                textAlign: TextAlign.center,
                style: TextStyle(color: mutedColor),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: openWhatsApp,
                  icon: const Icon(Icons.chat),
                  label: Text(tr('Chat on WhatsApp')),
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'WhatsApp: 03370335444',
                style: TextStyle(color: primaryColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
