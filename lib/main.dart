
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

const Color appGreen = Color(0xFF075E54);
const Color accentGreen = Color(0xFF00BFA5);
const Color darkBackground = Color(0xFF0D1117);
const Color darkCard = Color(0xFF171D22);
const Color darkField = Color(0xFF202830);
const String shopWhatsApp = '923370335444';

final FirebaseFirestore db = FirebaseFirestore.instance;

// ================= PHOTO COMPRESSION =================

Future<String> compressPhoto(XFile file) async {
  final bytes = await file.readAsBytes();
  final decoded = img.decodeImage(bytes);

  if (decoded == null) {
    throw Exception('Photo could not be processed');
  }

  for (final width in [900, 700, 500, 350]) {
    final resized = img.copyResize(
      decoded,
      width: decoded.width > width ? width : decoded.width,
    );

    for (final quality in [65, 50, 35, 25]) {
      final compressed = img.encodeJpg(resized, quality: quality);

      if (compressed.length <= 350 * 1024) {
        return base64Encode(compressed);
      }
    }
  }

  throw Exception('Please select a smaller picture.');
}

// ================= MAIN =================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: accentGreen,
          brightness: Brightness.dark,
          surface: darkCard,
        ),
        scaffoldBackgroundColor: darkBackground,
        cardColor: darkCard,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: darkBackground,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: darkCard,
          indicatorColor: appGreen,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: darkField,
          border: OutlineInputBorder(),
        ),
      ),
      home: const StartupPage(),
    );
  }
}

// ================= STARTUP =================

class StartupPage extends StatefulWidget {
  const StartupPage({super.key});

  @override
  State<StartupPage> createState() => _StartupPageState();
}

class _StartupPageState extends State<StartupPage> {
  bool loading = true;
  String error = '';

  @override
  void initState() {
    super.initState();
    startFirebase();
  }

  Future<void> startFirebase() async {
    setState(() {
      loading = true;
      error = '';
    });

    try {
      await Firebase.initializeApp().timeout(
        const Duration(seconds: 20),
      );

      if (!mounted) return;
      setState(() => loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 15),
              Text('Connecting to server...'),
            ],
          ),
        ),
      );
    }

    if (error.isNotEmpty) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(error, textAlign: TextAlign.center),
                const SizedBox(height: 15),
                FilledButton(
                  onPressed: startFirebase,
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return const AuthGate();
  }
}

// ================= AUTH GATE =================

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

        if (snapshot.data != null) {
          return const MainPage();
        }

        return const LoginPage();
      },
    );
  }
}

// ================= LOGIN / SIGNUP =================

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();

  bool isSignup = false;
  bool loading = false;
  bool hidePassword = true;

  void message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  Future<void> submit() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      message('Please enter email and password.');
      return;
    }

    if (isSignup && name.text.trim().isEmpty) {
      message('Please enter your name.');
      return;
    }

    if (password.text.length < 6) {
      message('Password must be at least 6 characters.');
      return;
    }

    setState(() => loading = true);

    try {
      if (isSignup) {
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );

        await credential.user?.updateDisplayName(name.text.trim());
        message('Account created successfully.');
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );
      }
    } on FirebaseAuthException catch (e) {
      message(authError(e.code));
    } catch (e) {
      message('Error: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  String authError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'Please enter a valid email.';
      case 'weak-password':
        return 'Please use a stronger password.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is incorrect.';
      case 'network-request-failed':
        return 'Please check your internet connection.';
      default:
        return 'Authentication error: $code';
    }
  }

  Future<void> forgotPassword() async {
    if (email.text.trim().isEmpty) {
      message('Enter your email address first.');
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email.text.trim(),
      );
      message('Password reset email has been sent.');
    } on FirebaseAuthException catch (e) {
      message(authError(e.code));
    } catch (e) {
      message('Error: $e');
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                const Icon(
                  Icons.smartphone,
                  size: 75,
                  color: accentGreen,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Balochistan Customer Service',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 25),
                Text(
                  isSignup ? 'Create Account' : 'Customer Login',
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                if (isSignup) _field(name, 'Your name'),
                _field(
                  email,
                  'Email address',
                  type: TextInputType.emailAddress,
                ),
                TextField(
                  controller: password,
                  obscureText: hidePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() => hidePassword = !hidePassword);
                      },
                      icon: Icon(
                        hidePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                    ),
                  ),
                ),
                if (!isSignup)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: forgotPassword,
                      child: const Text('Forgot Password?'),
                    ),
                  ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: loading ? null : submit,
                    child: loading
                        ? const CircularProgressIndicator()
                        : Text(isSignup ? 'SIGN UP' : 'LOGIN'),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => isSignup = !isSignup);
                  },
                  child: Text(
                    isSignup
                        ? 'Already have an account? Login'
                        : 'New customer? Create Account',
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

// ================= MAIN PAGE =================

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedTab = 0;
  bool urdu = false;

  String tr(String en, String ur) => urdu ? ur : en;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeTab(urdu: urdu),
      RepairTab(urdu: urdu),
      UcTab(urdu: urdu),
      OrdersTab(urdu: urdu),
      SupportTab(urdu: urdu),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr('Balochistan Customer Service', 'بلوچستان کسٹمر سروس'),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => setState(() => urdu = !urdu),
            child: Text(urdu ? 'English' : 'اردو'),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: IndexedStack(
        index: selectedTab,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (value) {
          setState(() => selectedTab = value);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: tr('Home', 'ہوم'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.build_circle_outlined),
            label: tr('Repair', 'مرمت'),
          ),
          const NavigationDestination(
            icon: Icon(Icons.sports_esports_outlined),
            label: 'UC',
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            label: tr('My Orders', 'میرے آرڈرز'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.support_agent_outlined),
            selectedIcon: const Icon(Icons.support_agent),
            label: tr('Support', 'سپورٹ'),
          ),
        ],
      ),
    );
  }
}

// ================= PRODUCT DATA =================

const List<Map<String, dynamic>> productCategories = [
  {
    'id': 'chargers',
    'name': 'Chargers',
    'urdu': 'چارجرز',
    'icon': Icons.battery_charging_full,
    'image':
        'https://images.unsplash.com/photo-1583863788434-e58a36330cf0?w=700',
    'products': [
      {
        'id': 101,
        'name': 'Fast Charger 20W',
        'urdu': 'فاسٹ چارجر 20 واٹ',
        'price': 1200,
        'image':
            'https://images.unsplash.com/photo-1583863788434-e58a36330cf0?w=700',
      },
      {
        'id': 102,
        'name': 'Fast Charger 25W',
        'urdu': 'فاسٹ چارجر 25 واٹ',
        'price': 1500,
        'image':
            'https://images.unsplash.com/photo-1583863788434-e58a36330cf0?w=700',
      },
      {
        'id': 103,
        'name': 'Type-C Charger',
        'urdu': 'ٹائپ سی چارجر',
        'price': 1000,
        'image':
            'https://images.unsplash.com/photo-1583863788434-e58a36330cf0?w=700',
      },
      {
        'id': 104,
        'name': 'iPhone Charger',
        'urdu': 'آئی فون چارجر',
        'price': 1800,
        'image':
            'https://images.unsplash.com/photo-1583863788434-e58a36330cf0?w=700',
      },
    ],
  },
  {
    'id': 'handsfree',
    'name': 'Handsfree',
    'urdu': 'ہینڈز فری',
    'icon': Icons.headphones,
    'image':
        'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=700',
    'products': [
      {
        'id': 201,
        'name': 'Wired Handsfree',
        'urdu': 'وائرڈ ہینڈز فری',
        'price': 650,
        'image':
            'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=700',
      },
      {
        'id': 202,
        'name': 'Bluetooth Earbuds',
        'urdu': 'بلوٹوتھ ایئر بڈز',
        'price': 1800,
        'image':
            'https://images.unsplash.com/photo-1606220945770-b5b6c2c55bf1?w=700',
      },
      {
        'id': 203,
        'name': 'Wireless Headphones',
        'urdu': 'وائرلیس ہیڈفون',
        'price': 2500,
        'image':
            'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=700',
      },
    ],
  },
  {
    'id': 'cables',
    'name': 'USB Cables',
    'urdu': 'یو ایس بی کیبلز',
    'icon': Icons.cable,
    'image':
        'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=700',
    'products': [
      {
        'id': 301,
        'name': 'Type-C Cable',
        'urdu': 'ٹائپ سی کیبل',
        'price': 350,
        'image':
            'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=700',
      },
      {
        'id': 302,
        'name': 'Micro USB Cable',
        'urdu': 'مائیکرو یو ایس بی کیبل',
        'price': 300,
        'image':
            'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=700',
      },
      {
        'id': 303,
        'name': 'iPhone Lightning Cable',
        'urdu': 'آئی فون لائٹننگ کیبل',
        'price': 550,
        'image':
            'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=700',
      },
    ],
  },
  {
    'id': 'covers',
    'name': 'Mobile Covers',
    'urdu': 'موبائل کورز',
    'icon': Icons.phone_android,
    'image':
        'https://images.unsplash.com/photo-1601593346740-925612772716?w=700',
    'products': [
      {
        'id': 401,
        'name': 'Silicone Cover',
        'urdu': 'سلیکون کور',
        'price': 500,
        'image':
            'https://images.unsplash.com/photo-1601593346740-925612772716?w=700',
      },
      {
        'id': 402,
        'name': 'Transparent Cover',
        'urdu': 'ٹرانسپیرنٹ کور',
        'price': 400,
        'image':
            'https://images.unsplash.com/photo-1601593346740-925612772716?w=700',
      },
      {
        'id': 403,
        'name': 'Heavy Duty Cover',
        'urdu': 'ہیوی ڈیوٹی کور',
        'price': 700,
        'image':
            'https://images.unsplash.com/photo-1601593346740-925612772716?w=700',
      },
    ],
  },
  {
    'id': 'protectors',
    'name': 'Screen Protectors',
    'urdu': 'اسکرین پروٹیکٹرز',
    'icon': Icons.phonelink_lock,
    'image':
        'https://images.unsplash.com/photo-1512499617640-c74ae3a79d37?w=700',
    'products': [
      {
        'id': 501,
        'name': '普通 Tempered Glass',
        'urdu': 'ٹیمپرڈ گلاس',
        'price': 300,
        'image':
            'https://images.unsplash.com/photo-1512499617640-c74ae3a79d37?w=700',
      },
      {
        'id': 502,
        'name': 'Privacy Glass',
        'urdu': 'پرائیویسی گلاس',
        'price': 600,
        'image':
            'https://images.unsplash.com/photo-1512499617640-c74ae3a79d37?w=700',
      },
      {
        'id': 503,
        'name': 'Full Glue Glass',
        'urdu': 'فل گلو گلاس',
        'price': 450,
        'image':
            'https://images.unsplash.com/photo-1512499617640-c74ae3a79d37?w=700',
      },
    ],
  },
  {
    'id': 'powerbanks',
    'name': 'Power Banks',
    'urdu': 'پاور بینکس',
    'icon': Icons.battery_5_bar,
    'image':
        'https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5?w=700',
    'products': [
      {
        'id': 601,
        'name': 'Power Bank 10000mAh',
        'urdu': 'پاور بینک 10000 ایم اے ایچ',
        'price': 2500,
        'image':
            'https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5?w=700',
      },
      {
        'id': 602,
        'name': 'Power Bank 20000mAh',
        'urdu': 'پاور بینک 20000 ایم اے ایچ',
        'price': 4000,
        'image':
            'https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5?w=700',
      },
    ],
  },
];

// ================= HOME PAGE =================

class HomeTab extends StatefulWidget {
  final bool urdu;

  const HomeTab({super.key, required this.urdu});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final search = TextEditingController();
  final Map<int, int> quantities = {};
  bool sending = false;

  String tr(String en, String ur) => widget.urdu ? ur : en;

  List<Map<String, dynamic>> get allProducts {
    return productCategories
        .expand((category) =>
            (category['products'] as List).cast<Map<String, dynamic>>())
        .toList();
  }

  int get total {
    return allProducts.fold(0, (sum, p) {
      return sum +
          ((p['price'] as int) * (quantities[p['id']] ?? 0));
    });
  }

  int get count =>
      quantities.values.fold(0, (a, b) => a + b);

  void message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  void updateQuantity(int id, int value) {
    setState(() {
      if (value <= 0) {
        quantities.remove(id);
      } else {
        quantities[id] = value;
      }
    });
  }

  Future<void> openCategory(
    Map<String, dynamic> category,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductCategoryPage(
          category: category,
          urdu: widget.urdu,
          quantities: quantities,
          onQuantityChanged: updateQuantity,
        ),
      ),
    );

    if (mounted) setState(() {});
  }

  Future<void> checkout() async {
    final selected = allProducts
        .where((p) => (quantities[p['id']] ?? 0) > 0)
        .toList();

    if (selected.isEmpty) {
      message(tr('Select products first', 'پہلے پروڈکٹ منتخب کریں'));
      return;
    }

    final name = TextEditingController();
    final phone = TextEditingController();
    final address = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Complete your order', 'آرڈر مکمل کریں')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(name, tr('Your name', 'آپ کا نام')),
              _field(
                phone,
                tr('Phone number', 'فون نمبر'),
                type: TextInputType.phone,
              ),
              _field(
                address,
                tr('Delivery address', 'ڈیلیوری کا پتہ'),
                lines: 2,
              ),
              const SizedBox(height: 8),
              Text(
                '${tr('Total', 'کل رقم')}: Rs. $total',
                style: const TextStyle(
                  color: accentGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('Cancel', 'منسوخ')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('Submit', 'جمع کریں')),
          ),
        ],
      ),
    );

    if (ok != true) {
      name.dispose();
      phone.dispose();
      address.dispose();
      return;
    }

    if (name.text.trim().isEmpty ||
        phone.text.trim().isEmpty ||
        address.text.trim().isEmpty) {
      name.dispose();
      phone.dispose();
      address.dispose();
      message(tr('Fill all details', 'تمام معلومات درج کریں'));
      return;
    }

    setState(() => sending = true);

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      await db.collection('bookings').add({
        'uid': uid,
        'type': 'accessory',
        'customerName': name.text.trim(),
        'phone': phone.text.trim(),
        'address': address.text.trim(),
        'items': selected.map((p) {
          final q = quantities[p['id']] ?? 0;

          return {
            'productId': p['id'],
            'productName': p['name'],
            'quantity': q,
            'unitPrice': p['price'],
            'subtotal': (p['price'] as int) * q,
          };
        }).toList(),
        'total': total,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() => quantities.clear());

      message(tr(
        'Order submitted successfully',
        'آرڈر جمع ہوگیا',
      ));
    } catch (e) {
      message('Error: $e');
    } finally {
      name.dispose();
      phone.dispose();
      address.dispose();
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = productCategories.where((category) {
      final categoryText =
          '${category['name']} ${category['urdu']}'.toLowerCase();

      final productText =
          (category['products'] as List).map((p) {
        return '${p['name']} ${p['urdu']}';
      }).join(' ').toLowerCase();

      return ('$categoryText $productText')
          .contains(search.text.toLowerCase());
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        // WELCOME BANNER

        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [
                Color(0xFF064E3B),
                Color(0xFF0F766E),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.smartphone,
                color: Colors.white,
                size: 42,
              ),
              const SizedBox(height: 10),
              Text(
                tr(
                  'Welcome to Balochistan Customer Service',
                  'بلوچستان کسٹمر سروس میں خوش آمدید',
                ),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                tr(
                  'Mobile accessories available in Quetta.',
                  'کوئٹہ میں موبائل لوازمات دستیاب ہیں۔',
                ),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    color: Colors.white70,
                    size: 17,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    tr('Quetta, Balochistan', 'کوئٹہ، بلوچستان'),
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // CATEGORY HEADING

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              tr('Shop by Category', 'کیٹیگری کے مطابق خریدیں'),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${filtered.length} ${tr('Categories', 'کیٹیگریز')}',
              style: const TextStyle(
                color: accentGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // SEARCH

        TextField(
          controller: search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            prefixIcon: const Icon(
              Icons.search,
              color: accentGreen,
            ),
            hintText: tr(
              'Search products or categories...',
              'پروڈکٹ یا کیٹیگری تلاش کریں...',
            ),
            filled: true,
            fillColor: darkField,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),

        const SizedBox(height: 16),

        // CATEGORY GRID

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filtered.length,
          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.82,
          ),
          itemBuilder: (context, index) {
            final category = filtered[index];
            final items = category['products'] as List;

            final categoryQuantity = items.fold<int>(
              0,
              (sum, p) =>
                  sum + (quantities[p['id']] ?? 0) as int,
            );

            return InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => openCategory(category),
              child: Card(
                clipBehavior: Clip.antiAlias,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(
                    color: Colors.white.withOpacity(0.08),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            category['image'] as String,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                Container(
                              color: darkField,
                              child: Icon(
                                category['icon'] as IconData,
                                size: 55,
                                color: accentGreen,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 9,
                            right: 9,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: appGreen,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                category['icon'] as IconData,
                                color: Colors.white,
                                size: 19,
                              ),
                            ),
                          ),
                          if (categoryQuantity > 0)
                            Positioned(
                              top: 9,
                              left: 9,
                              child: CircleAvatar(
                                radius: 14,
                                backgroundColor: accentGreen,
                                child: Text(
                                  '$categoryQuantity',
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(11),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr(
                              category['name'] as String,
                              category['urdu'] as String,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${items.length} ${tr('Items', 'آئٹمز')}',
                                style: const TextStyle(
                                  color: Colors.white60,
                                  fontSize: 12,
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios,
                                size: 15,
                                color: accentGreen,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.all(25),
            child: Center(
              child: Text(
                tr('No categories found', 'کوئی کیٹیگری نہیں ملی'),
              ),
            ),
          ),

        const SizedBox(height: 18),

        // CART SUMMARY

        Card(
          color: darkCard,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.shopping_cart,
                          color: accentGreen,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${tr('Cart items', 'کارٹ میں اشیاء')}: $count',
                          style: const TextStyle(fontSize: 15),
                        ),
                      ],
                    ),
                    Text(
                      'Rs. $total',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: accentGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: appGreen,
                      padding: const EdgeInsets.symmetric(
                        vertical: 15,
                      ),
                    ),
                    onPressed: sending ? null : checkout,
                    icon: const Icon(
                      Icons.shopping_cart_checkout,
                    ),
                    label: Text(
                      sending
                          ? tr('Sending...', 'بھیجا جا رہا ہے...')
                          : tr('CHECKOUT', 'چیک آؤٹ'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 15),

        Center(
          child: Text(
            tr(
              'Balochistan Customer Service - Quetta',
              'بلوچستان کسٹمر سروس - کوئٹہ',
            ),
            style: const TextStyle(color: Colors.white54),
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }
}

// ================= CATEGORY PRODUCTS PAGE =================

class ProductCategoryPage extends StatefulWidget {
  final Map<String, dynamic> category;
  final bool urdu;
  final Map<int, int> quantities;
  final Function(int, int) onQuantityChanged;

  const ProductCategoryPage({
    super.key,
    required this.category,
    required this.urdu,
    required this.quantities,
    required this.onQuantityChanged,
  });

  @override
  State<ProductCategoryPage> createState() =>
      _ProductCategoryPageState();
}

class _ProductCategoryPageState
    extends State<ProductCategoryPage> {
  String tr(String en, String ur) => widget.urdu ? ur : en;

  void changeQuantity(int id, int value) {
    widget.onQuantityChanged(id, value);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final products =
        (widget.category['products'] as List)
            .cast<Map<String, dynamic>>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr(
            widget.category['name'] as String,
            widget.category['urdu'] as String,
          ),
        ),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: products.length,
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.61,
        ),
        itemBuilder: (context, index) {
          final p = products[index];
          final id = p['id'] as int;
          final price = p['price'] as int;
          final q = widget.quantities[id] ?? 0;

          return Card(
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: Colors.white.withOpacity(0.08),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 5,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        p['image'] as String,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Container(
                          color: darkField,
                          child: const Icon(
                            Icons.phone_android,
                            size: 55,
                            color: accentGreen,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: appGreen,
                            borderRadius:
                                BorderRadius.circular(20),
                          ),
                          child: Text(
                            tr('Available', 'دستیاب'),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: Padding(
                    padding: const EdgeInsets.all(9),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(
                            p['name'] as String,
                            p['urdu'] as String,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Rs. $price',
                          style: const TextStyle(
                            color: accentGreen,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            IconButton.filledTonal(
                              visualDensity:
                                  VisualDensity.compact,
                              onPressed: q > 0
                                  ? () => changeQuantity(id, q - 1)
                                  : null,
                              icon: const Icon(
                                Icons.remove,
                                size: 18,
                              ),
                            ),
                            SizedBox(
                              width: 27,
                              child: Text(
                                '$q',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            IconButton.filled(
                              visualDensity:
                                  VisualDensity.compact,
                              style: IconButton.styleFrom(
                                backgroundColor: appGreen,
                              ),
                              onPressed: () =>
                                  changeQuantity(id, q + 1),
                              icon: const Icon(
                                Icons.add,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: double.infinity,
                          height: 36,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: appGreen,
                              padding: EdgeInsets.zero,
                            ),
                            onPressed: () {
                              if (q == 0) {
                                changeQuantity(id, 1);
                              } else {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      tr(
                                        'Already in cart',
                                        'پہلے ہی کارٹ میں شامل ہے',
                                      ),
                                    ),
                                  ),
                                );
                              }
                            },
                            child: Text(
                              tr('ADD TO CART', 'کارٹ میں شامل کریں'),
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ),
                        if (q > 0) ...[
                          const SizedBox(height: 5),
                          Text(
                            'Rs. ${price * q}',
                            style: const TextStyle(
                              color: accentGreen,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ================= PHOTO PICKER =================

Future<XFile?> pickPhoto(BuildContext context, bool urdu) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: Text(
              urdu ? 'گیلری سے تصویر لیں' : 'Choose from gallery',
            ),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: Text(
              urdu ? 'تصویر بنائیں' : 'Take a picture',
            ),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
        ],
      ),
    ),
  );

  if (source == null) return null;

  return ImagePicker().pickImage(
    source: source,
    imageQuality: 75,
    maxWidth: 1400,
  );
}

// ================= REPAIR BOOKING =================

class RepairTab extends StatefulWidget {
  final bool urdu;
  const RepairTab({super.key, required this.urdu});

  @override
  State<RepairTab> createState() => _RepairTabState();
}

class _RepairTabState extends State<RepairTab> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final model = TextEditingController();
  final issue = TextEditingController();

  XFile? photo;
  bool delivery = false;
  bool sending = false;

  String tr(String en, String ur) => widget.urdu ? ur : en;

  void message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  Future<void> choosePhoto() async {
    try {
      final picked = await pickPhoto(context, widget.urdu);

      if (picked != null && mounted) {
        setState(() => photo = picked);
      }
    } catch (e) {
      message('Picture error: $e');
    }
  }

  Future<void> submit() async {
    if (name.text.trim().isEmpty ||
        phone.text.trim().isEmpty ||
        model.text.trim().isEmpty ||
        issue.text.trim().isEmpty) {
      message(
        tr('Fill all required fields', 'تمام ضروری خانے پُر کریں'),
      );
      return;
    }

    setState(() => sending = true);

    try {
      String? photoBase64;

      if (photo != null) {
        photoBase64 = await compressPhoto(photo!);
      }

      await db.collection('bookings').add({
        'uid': FirebaseAuth.instance.currentUser!.uid,
        'type': 'repair',
        'name': name.text.trim(),
        'phone': phone.text.trim(),
        'mobileModel': model.text.trim(),
        'issue': issue.text.trim(),
        'service': delivery
            ? 'Home pickup/delivery'
            : 'Visit shop',
        'photoBase64': photoBase64,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      name.clear();
      phone.clear();
      model.clear();
      issue.clear();

      setState(() {
        photo = null;
        delivery = false;
      });

      message(
        tr(
          'Repair booking submitted successfully',
          'مرمت کی بکنگ کامیابی سے جمع ہوگئی',
        ),
      );
    } catch (e) {
      message('${tr('Booking failed', 'بکنگ ناکام')}: $e');
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    model.dispose();
    issue.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          tr('Repair Booking', 'مرمت کی بکنگ'),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 14),
        _field(name, tr('Your name *', 'آپ کا نام *')),
        _field(
          phone,
          tr('Phone number *', 'فون نمبر *'),
          type: TextInputType.phone,
        ),
        _field(model, tr('Mobile model *', 'موبائل ماڈل *')),
        _field(
          issue,
          tr('Describe mobile problem *', 'موبائل کا مسئلہ بتائیں *'),
          lines: 4,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: delivery,
          activeColor: accentGreen,
          onChanged: (v) => setState(() => delivery = v),
          title: Text(
            tr('Home pickup and delivery', 'گھر سے پک اپ اور ڈیلیوری'),
          ),
        ),
        OutlinedButton.icon(
          onPressed: choosePhoto,
          icon: const Icon(Icons.add_a_photo_outlined),
          label: Text(
            tr('Add mobile picture (optional)', 'موبائل کی تصویر لگائیں'),
          ),
        ),
        if (photo != null)
          _SelectedPhoto(
            file: photo!,
            onRemove: () => setState(() => photo = null),
          ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: sending ? null : submit,
          icon: sending
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send),
          label: Text(
            sending
                ? tr('Please wait...', 'انتظار کریں...')
                : tr('Submit Repair Booking', 'مرمت کی بکنگ جمع کریں'),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          tr(
            'Your booking and picture will be saved for the shop to review.',
            'آپ کی بکنگ اور تصویر دکان کے جائزے کے لیے محفوظ ہوگی۔',
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

// ================= UC ORDER =================

class UcTab extends StatefulWidget {
  final bool urdu;
  const UcTab({super.key, required this.urdu});

  @override
  State<UcTab> createState() => _UcTabState();
}

class _UcTabState extends State<UcTab> {
  final playerId = TextEditingController();
  final playerName = TextEditingController();
  final phone = TextEditingController();
  final customAmount = TextEditingController();

  final List<int> ucOptions = [60, 300, 600, 1500, 3000, 6000];

  int? selectedAmount;
  bool customSelected = false;
  XFile? receipt;
  bool sending = false;

  String tr(String en, String ur) => widget.urdu ? ur : en;

  void message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  Future<void> chooseCustomAmount() async {
    customAmount.clear();

    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Enter UC quantity', 'UC کی مقدار درج کریں')),
        content: TextField(
          controller: customAmount,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: tr('Custom quantity', 'اپنی مقدار درج کریں'),
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('Cancel', 'منسوخ')),
          ),
          FilledButton(
            onPressed: () {
              final value = int.tryParse(customAmount.text.trim());

              if (value != null && value > 0) {
                Navigator.pop(ctx, value);
              }
            },
            child: Text(tr('Select', 'منتخب کریں')),
          ),
        ],
      ),
    );

    if (result != null && mounted) {
      setState(() {
        selectedAmount = result;
        customSelected = true;
      });
    }
  }

  Future<void> chooseReceipt() async {
    try {
      final picked = await pickPhoto(context, widget.urdu);

      if (picked != null && mounted) {
        setState(() => receipt = picked);
      }
    } catch (e) {
      message('Picture error: $e');
    }
  }

  Future<void> submit() async {
    if (playerId.text.trim().isEmpty ||
        playerName.text.trim().isEmpty ||
        phone.text.trim().isEmpty ||
        selectedAmount == null ||
        receipt == null) {
      message(
        tr(
          'Fill all fields, select UC quantity and upload transaction picture.',
          'تمام معلومات درج کریں، UC کی مقدار منتخب کریں اور ٹرانزیکشن کی تصویر لگائیں۔',
        ),
      );
      return;
    }

    setState(() => sending = true);

    try {
      final receiptBase64 = await compressPhoto(receipt!);

      await db.collection('bookings').add({
        'uid': FirebaseAuth.instance.currentUser!.uid,
        'type': 'uc',
        'playerId': playerId.text.trim(),
        'playerName': playerName.text.trim(),
        'phone': phone.text.trim(),
        'ucAmount': selectedAmount,
        'receiptBase64': receiptBase64,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      playerId.clear();
      playerName.clear();
      phone.clear();

      setState(() {
        receipt = null;
        selectedAmount = null;
        customSelected = false;
      });

      message(
        tr(
          'UC order submitted successfully',
          'UC آرڈر کامیابی سے جمع ہوگیا',
        ),
      );
    } catch (e) {
      message('${tr('UC order failed', 'UC آرڈر ناکام')}: $e');
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  void dispose() {
    playerId.dispose();
    playerName.dispose();
    phone.dispose();
    customAmount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          tr('UC Order', 'UC آرڈر'),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          tr(
            'Select your UC quantity and enter player details.',
            'UC کی مقدار منتخب کریں اور پلیئر کی معلومات درج کریں۔',
          ),
        ),
        const SizedBox(height: 16),
        Text(
          tr('Select UC quantity', 'UC کی مقدار منتخب کریں'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ...ucOptions.map((amount) {
              return ChoiceChip(
                label: Text('$amount UC'),
                selected: selectedAmount == amount && !customSelected,
                onSelected: (_) {
                  setState(() {
                    selectedAmount = amount;
                    customSelected = false;
                  });
                },
              );
            }),
            ChoiceChip(
              label: Text(tr('Other', 'دیگر')),
              selected: customSelected,
              onSelected: (_) => chooseCustomAmount(),
            ),
          ],
        ),
        if (selectedAmount != null) ...[
          const SizedBox(height: 10),
          Text(
            '${tr('Selected quantity', 'منتخب کردہ مقدار')}: $selectedAmount UC',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: accentGreen,
            ),
          ),
        ],
        const SizedBox(height: 18),
        _field(playerId, 'Player ID *'),
        _field(playerName, 'Player Name *'),
        _field(
          phone,
          tr('Your phone number *', 'آپ کا فون نمبر *'),
          type: TextInputType.phone,
        ),
        OutlinedButton.icon(
          onPressed: chooseReceipt,
          icon: const Icon(Icons.upload_file),
          label: Text(
            tr(
              'Upload transaction picture *',
              'ٹرانزیکشن کی تصویر اپ لوڈ کریں',
            ),
          ),
        ),
        if (receipt != null)
          _SelectedPhoto(
            file: receipt!,
            onRemove: () => setState(() => receipt = null),
          ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: sending ? null : submit,
          icon: sending
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send),
          label: Text(
            sending
                ? tr('Please wait...', 'انتظار کریں...')
                : tr('Submit UC Order', 'UC آرڈر جمع کریں'),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          tr(
            'Your order will remain Pending until the shop checks your payment.',
            'دکان کی جانب سے ادائیگی چیک ہونے تک آرڈر Pending رہے گا۔',
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

// ================= CUSTOMER SUPPORT =================

class SupportTab extends StatelessWidget {
  final bool urdu;
  const SupportTab({super.key, required this.urdu});

  String tr(String en, String ur) => urdu ? ur : en;

  Future<void> openWhatsApp(BuildContext context) async {
    final uri = Uri.parse(
      'https://wa.me/$shopWhatsApp?text=${Uri.encodeComponent('Assalam-o-Alaikum, I need help.')}',
    );

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open WhatsApp.'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('WhatsApp error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 25),
        const Icon(
          Icons.support_agent,
          size: 85,
          color: accentGreen,
        ),
        const SizedBox(height: 15),
        Text(
          tr('Customer Support', 'کسٹمر سپورٹ'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 10),
        Text(
          tr(
            'Need help with your repair, accessories or UC order? Contact us.',
            'مرمت، موبائل لوازمات یا UC آرڈر میں مدد چاہیے؟ ہم سے رابطہ کریں۔',
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 25),
        Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFE0F2F1),
              child: Icon(Icons.chat, color: appGreen),
            ),
            title: const Text('WhatsApp Support'),
            subtitle: const Text('0337 0335444'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => openWhatsApp(context),
          ),
        ),
        const SizedBox(height: 15),
        Text(
          tr(
            'In-app support chat will be available in a future update.',
            'ایپ کے اندر چیٹ سپورٹ آئندہ اپ ڈیٹ میں دستیاب ہوگی۔',
          ),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

// ================= MY ORDERS =================

class OrdersTab extends StatelessWidget {
  final bool urdu;
  const OrdersTab({super.key, required this.urdu});

  String tr(String en, String ur) => urdu ? ur : en;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Center(
        child: Text(
          tr('Please reconnect to server', 'سرور سے دوبارہ رابطہ کریں'),
        ),
      );
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db
          .collection('bookings')
          .where('uid', isEqualTo: user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data?.docs.toList() ?? [];

        docs.sort((a, b) {
          final ad = a.data()['createdAt'] as Timestamp?;
          final bd = b.data()['createdAt'] as Timestamp?;

          return (bd?.millisecondsSinceEpoch ?? 0)
              .compareTo(ad?.millisecondsSinceEpoch ?? 0);
        });

        if (docs.isEmpty) {
          return Center(
            child: Text(
              tr('You have no orders yet.', 'ابھی آپ کا کوئی آرڈر نہیں ہے۔'),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(14),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data();
            final isUc = data['type'] == 'uc';
            final isAccessory = data['type'] == 'accessory';
            final status = (data['status'] ?? 'Pending').toString();

            final title = isAccessory
                ? 'Accessories - Rs. ${data['total'] ?? 0}'
                : isUc
                    ? 'UC Order - ${data['ucAmount'] ?? ''} UC'
                    : 'Repair - ${data['mobileModel'] ?? ''}';

            final itemText = (data['items'] as List? ?? [])
                .map((e) => '${e['productName']} x${e['quantity']}')
                .join(', ');

            final subtitle = isAccessory
                ? '$itemText\n${data['address'] ?? ''}'
                : isUc
                    ? 'Player: ${data['playerName'] ?? ''} (${data['playerId'] ?? ''})'
                    : (data['issue'] ?? '').toString();

            final photoString =
                isUc ? data['receiptBase64'] : data['photoBase64'];

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFF263B38),
                        child: Icon(
                          isAccessory
                              ? Icons.shopping_bag
                              : isUc
                                  ? Icons.sports_esports
                                  : Icons.build,
                          color: accentGreen,
                        ),
                      ),
                      title: Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        '$subtitle\n${tr('Status', 'اسٹیٹس')}: $status',
                      ),
                      isThreeLine: true,
                      trailing: Icon(
                        status.toLowerCase() == 'completed'
                            ? Icons.check_circle
                            : Icons.hourglass_top,
                        color: status.toLowerCase() == 'completed'
                            ? Colors.green
                            : Colors.orange,
                      ),
                    ),
                    if (photoString is String &&
                        photoString.isNotEmpty) ...[
                      const Divider(),
                      Text(tr('Attached picture', 'منسلک تصویر')),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(
                          base64Decode(photoString),
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Text(
                            'Picture could not be displayed',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ================= COMMON FIELD =================

Widget _field(
  TextEditingController controller,
  String label, {
  TextInputType type = TextInputType.text,
  int lines = 1,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: controller,
      keyboardType: type,
      maxLines: lines,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: darkField,
      ),
    ),
  );
}

// ================= SELECTED PHOTO =================

class _SelectedPhoto extends StatelessWidget {
  final XFile file;
  final VoidCallback onRemove;

  const _SelectedPhoto({
    required this.file,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.file(
              File(file.path),
              width: 76,
              height: 76,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text('Picture selected'),
          ),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }
}
