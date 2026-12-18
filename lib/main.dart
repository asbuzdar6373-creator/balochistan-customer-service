
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

final ValueNotifier<bool> urduMode = ValueNotifier(false);

String tr(String en, String ur) => urduMode.value ? ur : en;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const BalochistanApp());
}

const bgColor = Color(0xFFF4F7FC);
const cardColor = Color(0xFFFFFFFF);
const primaryColor = Color(0xFF0756B8);
const mutedColor = Color(0xFF64748B);
const accentColor = Color(0xFF13B8A6);

const Map<String, double> defaultUCPrices = {
  '60 UC': 150,
  '325 UC': 700,
  '660 UC': 1400,
  '1800 UC': 3500,
  '3850 UC': 7000,
  '8100 UC': 14000,
};

class Product {
  final String name, category, imageUrl;
  final double price;
  const Product(this.name, this.category, this.price, this.imageUrl);

  @override
  bool operator ==(Object other) => other is Product && other.name == name && other.category == category;

  @override
  int get hashCode => Object.hash(name, category);
}

const chargerPhoto = 'https://images.unsplash.com/photo-1583863788434-e58a36330cf0?w=500';
const headphonePhoto = 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500';
const cablePhoto = 'https://images.unsplash.com/photo-1615526675159-e248c3021d3f?w=500';
const coverPhoto = 'https://images.unsplash.com/photo-1601593346740-925612772716?w=500';
const powerBankPhoto = 'https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5?w=500';
const speakerPhoto = 'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?w=500';
const computerPhoto = 'https://images.unsplash.com/photo-1527814050087-3793815479db?w=500';
const routerPhoto = 'https://images.unsplash.com/photo-1606904825846-647eb07f5be2?w=500';
const electricPhoto = 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=500';

const categories = [
  'Chargers', 'Handsfree', 'USB Cables', 'Mobile Covers',
  'Screen Protectors', 'Power Banks', 'Bluetooth Speakers',
  'Other Accessories', 'Computer Accessories', 'Electric',
  'MP3', 'Modem / Router'
];

const categoryUrdu = {
  'Chargers':'چارجرز',
  'Handsfree':'ہینڈز فری',
  'USB Cables':'یو ایس بی کیبلز',
  'Mobile Covers':'موبائل کور',
  'Screen Protectors':'اسکرین پروٹیکٹر',
  'Power Banks':'پاور بینک',
  'Bluetooth Speakers':'بلوٹوتھ اسپیکر',
  'Other Accessories':'دیگر لوازمات',
  'Computer Accessories':'کمپیوٹر لوازمات',
  'Electric':'الیکٹرک سامان',
  'MP3':'ایم پی تھری',
  'Modem / Router':'موڈیم / راؤٹر'
};

String productName(String name) {
  if (!urduMode.value) return name;
  const names = {
    'Fast Charger':'فاسٹ چارجر',
    'Original Charger':'اصلی چارجر',
    'Type-C Charger':'ٹائپ سی چارجر',
    'Wired Handsfree':'وائرڈ ہینڈز فری',
    'Bluetooth Handsfree':'بلوٹوتھ ہینڈز فری',
    'Gaming Handsfree':'گیمنگ ہینڈز فری',
    'Type-C Cable':'ٹائپ سی کیبل',
    'iPhone Cable':'آئی فون کیبل',
    'Fast Charging Cable':'فاسٹ چارجنگ کیبل',
    'Silicone Cover':'سلیکون کور',
    'Premium Cover':'پریمیم کور',
    'Tempered Glass':'ٹمپرڈ گلاس',
    'Privacy Glass':'پرائیویسی گلاس',
    'Power Bank 10000mAh':'پاور بینک 10000mAh',
    'Power Bank 20000mAh':'پاور بینک 20000mAh',
    'Bluetooth Speaker':'بلوٹوتھ اسپیکر',
    'Computer Mouse':'کمپیوٹر ماؤس',
    'Computer Keyboard':'کمپیوٹر کی بورڈ',
    'USB Flash Drive':'یو ایس بی فلیش ڈرائیو',
    'LED Bulb':'ایل ای ڈی بلب',
    'Extension Board':'ایکسٹینشن بورڈ',
    'Electric Adapter':'الیکٹرک اڈاپٹر',
    'MP3 Player':'ایم پی تھری پلیئر',
    'MP3 Memory Card':'ایم پی تھری میموری کارڈ',
    'MP3 Cable':'ایم پی تھری کیبل',
    'WiFi Modem':'وائی فائی موڈیم',
    'WiFi Router':'وائی فائی راؤٹر',
    'Router Adapter':'راؤٹر اڈاپٹر',
    'Other Accessory':'دیگر لوازمات'
  };
  return names[name] ?? name;
}

final products = <Product>[
  Product('Fast Charger','Chargers',1200,chargerPhoto),
  Product('Original Charger','Chargers',1800,chargerPhoto),
  Product('Type-C Charger','Chargers',1500,chargerPhoto),
  Product('Wired Handsfree','Handsfree',500,headphonePhoto),
  Product('Bluetooth Handsfree','Handsfree',2500,headphonePhoto),
  Product('Gaming Handsfree','Handsfree',1800,headphonePhoto),
  Product('Type-C Cable','USB Cables',350,cablePhoto),
  Product('iPhone Cable','USB Cables',700,cablePhoto),
  Product('Fast Charging Cable','USB Cables',600,cablePhoto),
  Product('Silicone Cover','Mobile Covers',400,coverPhoto),
  Product('Premium Cover','Mobile Covers',800,coverPhoto),
  Product('Tempered Glass','Screen Protectors',300,coverPhoto),
  Product('Privacy Glass','Screen Protectors',600,coverPhoto),
  Product('Power Bank 10000mAh','Power Banks',3500,powerBankPhoto),
  Product('Power Bank 20000mAh','Power Banks',5500,powerBankPhoto),
  Product('Bluetooth Speaker','Bluetooth Speakers',2200,speakerPhoto),
  Product('Computer Mouse','Computer Accessories',900,computerPhoto),
  Product('Computer Keyboard','Computer Accessories',1800,computerPhoto),
  Product('USB Flash Drive','Computer Accessories',1200,computerPhoto),
  Product('LED Bulb','Electric',350,electricPhoto),
  Product('Extension Board','Electric',1000,electricPhoto),
  Product('Electric Adapter','Electric',500,chargerPhoto),
  Product('MP3 Player','MP3',1800,speakerPhoto),
  Product('MP3 Memory Card','MP3',700,computerPhoto),
  Product('MP3 Cable','MP3',300,cablePhoto),
  Product('WiFi Modem','Modem / Router',3500,routerPhoto),
  Product('WiFi Router','Modem / Router',4500,routerPhoto),
  Product('Router Adapter','Modem / Router',800,chargerPhoto),
  Product('Other Accessory','Other Accessories',500,coverPhoto),
];

class BalochistanApp extends StatelessWidget {
  const BalochistanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: urduMode,
      builder: (context, urdu, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Balochistan Customer Service',
          theme: ThemeData(
            brightness: Brightness.light,
            scaffoldBackgroundColor: bgColor,
            primaryColor: primaryColor,
            colorScheme: const ColorScheme.light(
              primary: primaryColor,
              secondary: accentColor,
              surface: cardColor,
              onSurface: Color(0xFF172033),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: false,
            ),
            cardColor: cardColor,
            dividerColor: const Color(0xFFE4EAF3),
            iconTheme: const IconThemeData(color: Color(0xFF172033)),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: primaryColor,
                textStyle: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryColor,
                side: const BorderSide(color: primaryColor),
                minimumSize: const Size(48, 48),
              ),
            ),
            textTheme: ThemeData.light().textTheme.apply(
              bodyColor: Color(0xFF172033),
              displayColor: Color(0xFF172033),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(48, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFFF1F5FB),
              hintStyle: const TextStyle(color: mutedColor),
              labelStyle: const TextStyle(color: Color(0xFF475569)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFDCE5F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFDCE5F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: primaryColor, width: 1.5),
              ),
            ),
            useMaterial3: true,
          ),
          builder: (context, child) => Directionality(
            textDirection: urdu ? TextDirection.rtl : TextDirection.ltr,
            child: DefaultTextStyle.merge(
              style: const TextStyle(
                fontFamilyFallback: ['Noto Nastaliq Urdu', 'Noto Naskh Arabic', 'Arial'],
              ),
              child: child!,
            ),
          ),
          home: const AuthGate(),
        );
      },
    );
  }
}

class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => urduMode.value = !urduMode.value,
      child: Text(
        urduMode.value ? 'English' : 'اردو',
        style: const TextStyle(
          color: primaryColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// ADMIN ACCESS IS VERIFIED FROM FIRESTORE USING THE SIGNED-IN USER UID.
Future<bool> isAuthorizedAdmin(User user) async {
  final adminDoc = await FirebaseFirestore.instance
      .collection('admins')
      .doc(user.uid)
      .get();

  final role = adminDoc.data()?['role'];
  return adminDoc.exists &&
      role is String &&
      role.trim().toLowerCase() == 'admin';
}

// AUTH GATE: ADMIN AND CUSTOMER ROUTING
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

        if (!snapshot.hasData) {
          return const LoginPage();
        }

        final user = snapshot.data!;
        return FutureBuilder<bool>(
          future: isAuthorizedAdmin(user),
          builder: (context, adminSnapshot) {
            if (adminSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (adminSnapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Admin verification failed. Please check your internet connection and Firestore access, then sign in again.\\n\\n${adminSnapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              );
            }
            return adminSnapshot.data == true
                ? const AdminDashboard()
                : const MainScreen();
          },
        );
      },
    );
  }
}

// LOGIN PAGE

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
  bool adminMode = false;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  Future<void> login() async {
    final enteredEmail = email.text.trim().toLowerCase();

    if (enteredEmail.isEmpty || password.text.isEmpty) {
      message(tr(
        'Please enter email and password',
        'ای میل اور پاس ورڈ درج کریں',
      ));
      return;
    }

    setState(() => loading = true);

    try {
      final credential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: enteredEmail,
        password: password.text,
      );

      if (adminMode) {
        final authorized = await isAuthorizedAdmin(credential.user!);
        if (!authorized) {
          await FirebaseAuth.instance.signOut();
          message(tr(
            'This account is not listed as an admin in Firestore.',
            'یہ اکاؤنٹ فائر اسٹور میں ایڈمن کے طور پر موجود نہیں ہے۔',
          ));
        }
      }
    } on FirebaseAuthException catch (e) {
      message(e.message ?? tr('Login failed', 'لاگ ان ناکام ہوگیا'));
    } catch (e) {
      message('Error: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> signup() async {
    final enteredEmail = email.text.trim().toLowerCase();

    if (adminMode) {
      message(tr(
        'Admin cannot create an account here',
        'ایڈمن یہاں نیا اکاؤنٹ نہیں بنا سکتا',
      ));
      return;
    }

    if (enteredEmail.isEmpty || password.text.length < 6) {
      message(tr(
        'Enter email and a password of at least 6 characters',
        'ای میل اور کم از کم 6 حروف کا پاس ورڈ درج کریں',
      ));
      return;
    }

    setState(() => loading = true);

    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: enteredEmail,
        password: password.text,
      );

      message(tr(
        'Customer account created successfully',
        'کسٹمر اکاؤنٹ کامیابی سے بن گیا',
      ));
    } on FirebaseAuthException catch (e) {
      message(e.message ?? tr(
        'Account creation failed',
        'اکاؤنٹ نہیں بن سکا',
      ));
    } catch (e) {
      message('Error: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> forgotPassword() async {
    if (email.text.trim().isEmpty) {
      message(tr(
        'Please enter your email first',
        'پہلے اپنی ای میل درج کریں',
      ));
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email.text.trim(),
      );

      message(tr(
        'Password reset email has been sent',
        'پاس ورڈ ری سیٹ ای میل بھیج دی گئی',
      ));
    } on FirebaseAuthException catch (e) {
      message(e.message ?? tr(
        'Unable to send reset email',
        'ای میل نہیں بھیجی جا سکی',
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: () => urduMode.value = !urduMode.value,
            child: Text(
              urduMode.value ? 'English' : 'اردو',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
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
                style: const TextStyle(
                  color: Color(0xFF172033),
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),
              Text(
                tr('Select Login Type', 'لاگ ان کی قسم منتخب کریں'),
                style: const TextStyle(
                  color: Color(0xFF172033),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: loading
                          ? null
                          : () => setState(() => adminMode = false),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            !adminMode ? primaryColor : cardColor,
                        foregroundColor:
                            !adminMode ? Colors.white : const Color(0xFF172033),
                      ),
                      child: Text(
                        tr('Customer Login', 'کسٹمر لاگ ان'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: loading
                          ? null
                          : () => setState(() => adminMode = true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            adminMode ? primaryColor : cardColor,
                        foregroundColor:
                            adminMode ? Colors.white : const Color(0xFF172033),
                      ),
                      child: Text(
                        tr('Admin Login', 'ایڈمن لاگ ان'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              Text(
                adminMode
                    ? tr('Admin Login', 'ایڈمن لاگ ان')
                    : tr('Customer Login', 'کسٹمر لاگ ان'),
                style: const TextStyle(
                  color: Color(0xFF172033),
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: email,
                style: const TextStyle(color: Color(0xFF172033), fontSize: 16),
                cursorColor: primaryColor,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: tr('Email Address', 'ای میل ایڈریس'),
                  prefixIcon: const Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: password,
                style: const TextStyle(color: Color(0xFF172033), fontSize: 16),
                cursorColor: primaryColor,
                obscureText: obscure,
                decoration: InputDecoration(
                  labelText: tr('Password', 'پاس ورڈ'),
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => obscure = !obscure),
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
                  child: Text(
                    tr('Forgot Password?', 'پاس ورڈ بھول گئے؟'),
                  ),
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
                        : Text(tr('LOGIN', 'لاگ ان')),
                  ),
                ),
              ),
              if (!adminMode) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: loading ? null : signup,
                    child: Text(
                      tr(
                        'CREATE NEW CUSTOMER ACCOUNT',
                        'نیا کسٹمر اکاؤنٹ بنائیں',
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ADMIN DASHBOARD — full shop management
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr('Super Admin Panel', 'سپر ایڈمن پینل')),
          actions: [
            IconButton(
              onPressed: () => FirebaseAuth.instance.signOut(),
              icon: const Icon(Icons.logout, color: Colors.white),
              tooltip: tr('Logout', 'لاگ آؤٹ'),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: tr('Shop Orders', 'دکان کے آرڈرز'), icon: const Icon(Icons.shopping_bag_outlined)),
              Tab(text: tr('Repairs', 'مرمت'), icon: const Icon(Icons.build_outlined)),
              Tab(text: tr('PUBG UC Orders', 'یو سی آرڈرز'), icon: const Icon(Icons.sports_esports)),
              Tab(text: tr('Support', 'کسٹمر چیٹس'), icon: const Icon(Icons.chat)),
              Tab(text: tr('UC Prices', 'یو سی قیمتیں'), icon: const Icon(Icons.price_change)),
              Tab(text: tr('Catalog', 'کیٹلاگ'), icon: const Icon(Icons.inventory_2_outlined)),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            AdminRecordsTab(collection: 'orders', repair: false),
            AdminRecordsTab(collection: 'repair_bookings', repair: true),
            AdminUCOrdersTab(),
            AdminSupportChatsTab(),
            UCPricesAdminTab(),
            AdminCatalogTab(),
          ],
        ),
      ),
    );
  }
}

class AdminUCOrdersTab extends StatelessWidget {
  const AdminUCOrdersTab({super.key});

  Future<void> _setStatus(String id, String status) async {
    await FirebaseDatabase.instance.ref().child('pubg_uc_orders').child(id)
        .update({'status': status, 'updatedAt': ServerValue.timestamp});
  }

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseDatabase.instance.ref().child('pubg_uc_orders');
    return StreamBuilder<DatabaseEvent>(
      stream: ref.orderByChild('createdAt').onValue,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text(tr('Unable to load UC orders. Check Realtime Database rules.', 'یو سی آرڈرز لوڈ نہیں ہوئے۔')));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final raw = snapshot.data?.snapshot.value;
        if (raw is! Map || raw.isEmpty) {
          return Center(child: Text(tr('No PUBG UC orders yet', 'ابھی کوئی یو سی آرڈر نہیں')));
        }
        final entries = raw.entries.toList()
          ..sort((a, b) {
            final av = (a.value is Map ? (a.value as Map)['createdAt'] : 0) as num? ?? 0;
            final bv = (b.value is Map ? (b.value as Map)['createdAt'] : 0) as num? ?? 0;
            return bv.compareTo(av);
          });
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            final data = Map<String, dynamic>.from(entry.value as Map);
            final status = (data['status'] ?? 'Pending').toString();
            final imageData = (data['imageBase64'] ?? '').toString();
            Widget proof = const SizedBox.shrink();
            if (imageData.isNotEmpty) {
              try {
                proof = Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Image.memory(base64Decode(imageData), height: 130, fit: BoxFit.contain),
                );
              } catch (_) {
                proof = Text(tr('Attached image could not be displayed', 'تصویر نہیں کھل سکی'));
              }
            }
            return Card(
              color: cardColor,
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(child: Text((data['playerName'] ?? 'Player').toString(),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                      PopupMenuButton<String>(
                        initialValue: status,
                        onSelected: (v) async {
                          try {
                            await _setStatus(entry.key.toString(), v);
                          } catch (e) {
                            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Status update failed: $e')));
                          }
                        },
                        itemBuilder: (_) => ['Pending', 'Confirmed', 'Processing', 'Completed', 'Cancelled']
                          .map((v) => PopupMenuItem(value: v, child: Text(v))).toList(),
                        child: Chip(label: Text(status)),
                      ),
                    ]),
                    const SizedBox(height: 6),
                    Text('Player ID: ${data['playerId'] ?? ''}'),
                    Text('Package: ${data['package'] ?? ''}  •  Rs. ${data['price'] ?? 0}'),
                    Text('Phone: ${data['phone'] ?? ''}'),
                    proof,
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


class AdminCatalogTab extends StatefulWidget {
  const AdminCatalogTab({super.key});
  @override
  State<AdminCatalogTab> createState() => _AdminCatalogTabState();
}

class _AdminCatalogTabState extends State<AdminCatalogTab> {
  final db = FirebaseFirestore.instance;
  final storage = FirebaseStorage.instance;

  @override
  void initState() {
    super.initState();
    seedDefaultCatalog();
  }

  // Make the app's built-in categories and products editable from Admin Panel.
  Future<void> seedDefaultCatalog() async {
    try {
      final categorySnapshot = await db.collection('categories').get();
      final existingCategoryNames = categorySnapshot.docs
          .map((d) => (d.data()['name'] ?? '').toString().toLowerCase())
          .toSet();
      final productSnapshot = await db.collection('products').get();
      final existingProductNames = productSnapshot.docs
          .map((d) => (d.data()['name'] ?? '').toString().toLowerCase())
          .toSet();
      final batch = db.batch();

      final categoryImages = <String, String>{
        'Chargers': chargerPhoto,
        'Handsfree': headphonePhoto,
        'USB Cables': cablePhoto,
        'Mobile Covers': coverPhoto,
        'Screen Protectors': coverPhoto,
        'Power Banks': powerBankPhoto,
        'Bluetooth Speakers': speakerPhoto,
        'Other Accessories': coverPhoto,
        'Computer Accessories': computerPhoto,
        'Electric': electricPhoto,
        'MP3': speakerPhoto,
        'Modem / Router': routerPhoto,
      };

      for (final name in categories) {
        if (!existingCategoryNames.contains(name.toLowerCase())) {
          final id = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
          batch.set(db.collection('categories').doc(id), {
            'name': name,
            'imageUrl': categoryImages[name] ?? '',
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }

      for (final p in products) {
        if (!existingProductNames.contains(p.name.toLowerCase())) {
          final id = p.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
          batch.set(db.collection('products').doc(id), {
            'name': p.name,
            'category': p.category,
            'price': p.price,
            'description': '',
            'imageUrls': [p.imageUrl],
            'imageUrl': p.imageUrl,
            'available': true,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Default catalog setup failed: $e');
    }
  }

  Future<String?> uploadOne(ImageSource source, String folder) async {
    final file = await ImagePicker().pickImage(source: source, imageQuality: 82, maxWidth: 1600);
    if (file == null) return null;
    final ref = storage.ref().child('catalog/$folder/${DateTime.now().microsecondsSinceEpoch}_${file.name}');
    await ref.putFile(File(file.path));
    return ref.getDownloadURL();
  }

  Future<List<String>> uploadMany(List<String> old) async {
    final files = await ImagePicker().pickMultiImage(imageQuality: 82, maxWidth: 1600);
    final result = <String>[...old];
    for (final file in files) {
      final ref = storage.ref().child('catalog/products/${DateTime.now().microsecondsSinceEpoch}_${file.name}');
      await ref.putFile(File(file.path));
      result.add(await ref.getDownloadURL());
    }
    return result;
  }

  Future<void> categoryDialog([QueryDocumentSnapshot<Map<String, dynamic>>? doc]) async {
    final name = TextEditingController(text: doc?.data()['name']?.toString() ?? '');
    var image = doc?.data()['imageUrl']?.toString() ?? '';
    await showDialog<void>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setD) => AlertDialog(
      title: Text(doc == null ? tr('Add category', 'نئی کیٹیگری') : tr('Edit category', 'کیٹیگری تبدیل کریں')),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: InputDecoration(labelText: tr('Category name', 'کیٹیگری کا نام'))),
        if (image.isNotEmpty) Padding(padding: const EdgeInsets.all(8), child: Image.network(image, height: 90)),
        OutlinedButton.icon(onPressed: () async { try { final u = await uploadOne(ImageSource.gallery, 'categories'); if (u != null) setD(() => image = u); } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: $e'))); } }, icon: const Icon(Icons.image), label: Text(tr('Choose category picture', 'کیٹیگری کی تصویر منتخب کریں'))),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Cancel', 'منسوخ'))),
        ElevatedButton(onPressed: () async {
          if (name.text.trim().isEmpty) return;
          try { await db.collection('categories').doc(doc?.id).set({'name': name.text.trim(), 'imageUrl': image, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true)); if (ctx.mounted) Navigator.pop(ctx); }
          catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e'))); }
        }, child: Text(tr('Save', 'محفوظ کریں'))),
      ],
    )));
    name.dispose();
  }

  Future<void> productDialog([QueryDocumentSnapshot<Map<String, dynamic>>? doc]) async {
    final d = doc?.data() ?? <String, dynamic>{};
    final name = TextEditingController(text: d['name']?.toString() ?? '');
    final price = TextEditingController(text: d['price']?.toString() ?? '');
    final description = TextEditingController(text: d['description']?.toString() ?? '');
    final categoryDocs = await db.collection('categories').get();
    final names = categoryDocs.docs.map((e) => e.data()['name']?.toString() ?? '').where((e) => e.isNotEmpty).toList();
    var category = d['category']?.toString() ?? (names.isEmpty ? '' : names.first);
    var images = List<String>.from(d['imageUrls'] ?? (d['imageUrl'] == null || d['imageUrl'] == '' ? <String>[] : [d['imageUrl']]));
    var available = d['available'] as bool? ?? true;
    if (!mounted) return;
    await showDialog<void>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setD) => AlertDialog(
      title: Text(doc == null ? tr('Add product', 'نئی پروڈکٹ') : tr('Edit product', 'پروڈکٹ تبدیل کریں')),
      content: SizedBox(width: 420, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: InputDecoration(labelText: tr('Product name', 'پروڈکٹ کا نام'))),
        TextField(controller: price, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: tr('Price (PKR)', 'قیمت (روپے)'))),
        if (names.isNotEmpty) DropdownButtonFormField<String>(value: names.contains(category) ? category : names.first, decoration: InputDecoration(labelText: tr('Category', 'کیٹیگری')), items: names.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setD(() => category = v ?? category)),
        TextField(controller: description, maxLines: 2, decoration: InputDecoration(labelText: tr('Description', 'تفصیل'))),
        SwitchListTile(value: available, title: Text(tr('Available / in stock', 'دستیاب ہے')), onChanged: (v) => setD(() => available = v)),
        if (images.isNotEmpty) SizedBox(height: 90, child: ListView(scrollDirection: Axis.horizontal, children: images.map((u) => Padding(padding: const EdgeInsets.all(4), child: Stack(children: [Image.network(u, height: 80, width: 80, fit: BoxFit.cover), Positioned(right: 0, child: IconButton(onPressed: () => setD(() => images.remove(u)), icon: const Icon(Icons.cancel, color: Colors.red))) ]))).toList())),
        OutlinedButton.icon(onPressed: () async { try { final v = await uploadMany(images); setD(() => images = v); } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: $e'))); } }, icon: const Icon(Icons.add_photo_alternate), label: Text(tr('Add multiple pictures', 'متعدد تصاویر شامل کریں'))),
      ]))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Cancel', 'منسوخ'))),
        ElevatedButton(onPressed: () async {
          final p = double.tryParse(price.text.trim());
          if (name.text.trim().isEmpty || p == null || p < 0 || category.isEmpty) return;
          try {
            await db.collection('products').doc(doc?.id).set({'name': name.text.trim(), 'price': p, 'category': category, 'description': description.text.trim(), 'imageUrls': images, 'imageUrl': images.isEmpty ? '' : images.first, 'available': available, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
            if (ctx.mounted) Navigator.pop(ctx);
          } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e'))); }
        }, child: Text(tr('Save product', 'پروڈکٹ محفوظ کریں'))),
      ],
    )));
    name.dispose(); price.dispose(); description.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(12), children: [
    Row(children: [Expanded(child: Text(tr('Categories', 'کیٹیگریز'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))), ElevatedButton.icon(onPressed: () => categoryDialog(), icon: const Icon(Icons.add), label: Text(tr('Add', 'شامل کریں')))]),
    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(stream: db.collection('categories').orderBy('name').snapshots(), builder: (context, snap) {
      if (snap.hasError) return Text(tr('Could not load categories. Check Firestore rules.', 'کیٹیگریز لوڈ نہیں ہو سکیں۔'));
      final docs = snap.data?.docs ?? [];
      return Column(children: docs.map((doc) => Card(color: cardColor, child: ListTile(
        leading: (doc.data()['imageUrl'] ?? '').toString().isEmpty ? const CircleAvatar(child: Icon(Icons.category)) : CircleAvatar(backgroundImage: NetworkImage(doc.data()['imageUrl'])),
        title: Text(doc.data()['name']?.toString() ?? ''),
        trailing: Wrap(children: [
          IconButton(onPressed: () => categoryDialog(doc), icon: const Icon(Icons.edit_outlined)),
          IconButton(onPressed: () => db.collection('categories').doc(doc.id).delete(), icon: const Icon(Icons.delete_outline, color: Colors.red)),
        ]),
      ))).toList());
    }),
    const Divider(height: 28),
    Row(children: [Expanded(child: Text(tr('Products', 'پروڈکٹس'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))), ElevatedButton.icon(onPressed: () => productDialog(), icon: const Icon(Icons.add), label: Text(tr('Add product', 'پروڈکٹ شامل کریں')))]),
    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(stream: db.collection('products').orderBy('name').snapshots(), builder: (context, snap) {
      if (snap.hasError) return Text(tr('Could not load products. Check Firestore rules.', 'پروڈکٹس لوڈ نہیں ہو سکیں۔'));
      final docs = snap.data?.docs ?? [];
      return Column(children: docs.map((doc) {
        final x = doc.data(); final img = (x['imageUrl'] ?? '').toString();
        return Card(color: cardColor, child: ListTile(
          leading: img.isEmpty ? const CircleAvatar(child: Icon(Icons.inventory_2)) : CircleAvatar(backgroundImage: NetworkImage(img)),
          title: Text(x['name']?.toString() ?? ''),
          subtitle: Text('Rs. ${x['price'] ?? 0} • ${x['category'] ?? ''} • ${(x['available'] ?? true) ? tr('Available', 'دستیاب') : tr('Out of stock', 'اسٹاک ختم')}'),
          trailing: Wrap(children: [
            IconButton(onPressed: () => productDialog(doc), icon: const Icon(Icons.edit_outlined)),
            IconButton(onPressed: () => db.collection('products').doc(doc.id).delete(), icon: const Icon(Icons.delete_outline, color: Colors.red)),
          ]),
        ));
      }).toList());
    }),
  ]);
}


class AdminRecordsTab extends StatelessWidget {
  final String collection;
  final bool repair;
  const AdminRecordsTab({super.key, required this.collection, required this.repair});

  Future<void> updateStatus(String id, String status) {
    return FirebaseFirestore.instance.collection(collection).doc(id).update({'status': status});
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection(collection).orderBy('createdAt', descending: true).limit(100).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text(tr('Unable to load records. Check Firestore rules.', 'ریکارڈ لوڈ نہیں ہو سکا۔ فائر اسٹور رولز چیک کریں۔')));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(child: Text(repair ? tr('No repair bookings yet', 'ابھی کوئی مرمت بکنگ نہیں') : tr('No shop orders yet', 'ابھی کوئی آرڈر نہیں')));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data();
            final status = (data['status'] ?? 'Pending').toString();
            final title = repair ? (data['name'] ?? 'Customer').toString() : (data['customerName'] ?? 'Customer').toString();
            final details = repair
                ? '${data['phone'] ?? ''} • ${data['mobileModel'] ?? ''}\n${data['issue'] ?? ''}\n${data['serviceType'] ?? ''}'
                : '${data['phone'] ?? ''} • Rs. ${data['total'] ?? 0}\n${data['deliveryType'] ?? 'Not specified'} • ${data['paymentMethod'] ?? 'Not specified'}\n${data['address'] ?? ''}';
            return Card(
              color: cardColor,
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                      PopupMenuButton<String>(
                        initialValue: status,
                        onSelected: (value) async {
                          try {
                            await updateStatus(doc.id, value);
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Status update failed: $e')));
                            }
                          }
                        },
                        itemBuilder: (_) => ['Pending', 'Confirmed', 'Processing', 'Ready', 'Completed', 'Cancelled']
                            .map((v) => PopupMenuItem(value: v, child: Text(v))).toList(),
                        child: Chip(label: Text(status), backgroundColor: primaryColor.withOpacity(0.15)),
                      ),
                    ]),
                    const SizedBox(height: 6),
                    Text(details, style: const TextStyle(color: mutedColor)),
                    if (!repair && data['items'] is List)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text((data['items'] as List).map((item) => '${item['product']} x${item['quantity']}').join(', ')),
                      ),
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


class UCPricesAdminTab extends StatelessWidget {
  const UCPricesAdminTab({super.key});

  Future<void> editPrice(BuildContext context, String package, double currentPrice) async {
    final controller = TextEditingController(text: currentPrice.toStringAsFixed(0));
    final newPrice = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${tr('Set price for', 'قیمت مقرر کریں')}: $package'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: tr('Price in PKR', 'قیمت پاکستانی روپے میں'),
            prefixText: 'Rs. ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(tr('Cancel', 'منسوخ')),
          ),
          ElevatedButton(
            onPressed: () {
              final value = double.tryParse(controller.text.trim());
              if (value == null || value < 0) return;
              Navigator.pop(dialogContext, value);
            },
            child: Text(tr('Save', 'محفوظ کریں')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (newPrice == null) return;

    try {
      final ref = FirebaseFirestore.instance.collection('settings').doc('pubg_uc_prices');
      final snapshot = await ref.get();
      final data = snapshot.data() ?? <String, dynamic>{};
      final prices = Map<String, dynamic>.from(data['prices'] ?? {});
      prices[package] = newPrice;
      await ref.set({'prices': prices}, SetOptions(merge: true));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('UC price updated', 'یو سی قیمت اپ ڈیٹ ہوگئی'))),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Price update failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseFirestore.instance.collection('settings').doc('pubg_uc_prices');
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: ref.snapshots(),
      builder: (context, snapshot) {
        final saved = snapshot.data?.data()?['prices'];
        final prices = saved is Map ? Map<String, dynamic>.from(saved) : <String, dynamic>{};
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              tr('Manage PUBG UC package prices', 'پب جی یو سی پیکج کی قیمتیں تبدیل کریں'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(tr('Changes appear automatically in the customer UC tab.', 'تبدیلیاں کسٹمر کے یو سی ٹیب میں خود نظر آئیں گی۔')),
            const SizedBox(height: 12),
            ...defaultUCPrices.entries.map((entry) {
              final price = (prices[entry.key] as num?)?.toDouble() ?? entry.value;
              return Card(
                color: cardColor,
                child: ListTile(
                  title: Text(entry.key),
                  subtitle: Text('Rs. ${price.toStringAsFixed(0)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit, color: primaryColor),
                    onPressed: () => editPrice(context, entry.key, price),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

// CUSTOMER MAIN SCREEN

// CUSTOMER MAIN SCREEN

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedTab = 0;
  final Map<Product, int> cart = {};

  int get cartCount => cart.values.fold(0, (a, b) => a + b);

  double get cartTotal =>
      cart.entries.fold(0, (sum, e) => sum + e.key.price * e.value);

  void addProduct(Product p) =>
      setState(() => cart[p] = (cart[p] ?? 0) + 1);

  void decreaseProduct(Product p) => setState(() {
        if (cart.containsKey(p)) {
          if (cart[p]! > 1) {
            cart[p] = cart[p]! - 1;
          } else {
            cart.remove(p);
          }
        }
      });

  Future<void> placeOrder(
    String name,
    String phone,
    String address,
    String deliveryType,
    String paymentMethod,
  ) async {
    if (cart.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;

    final items = cart.entries.map((e) => {
          'product': e.key.name,
          'category': e.key.category,
          'price': e.key.price,
          'quantity': e.value,
        }).toList();

    try {
      await FirebaseFirestore.instance.collection('orders').add({
        'customerName': name,
        'phone': phone,
        'address': address,
        'deliveryType': deliveryType,
        'paymentMethod': paymentMethod,
        'email': user?.email ?? '',
        'userId': user?.uid ?? '',
        'items': items,
        'total': cartTotal,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() {
        cart.clear();
        selectedTab = 0;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Order submitted successfully!',
              'آرڈر کامیابی سے جمع ہوگیا',
            ),
          ),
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
        onCheckout: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CheckoutPage(onSubmit: placeOrder),
          ),
        ),
      ),
      const OrdersPage(),
      const RepairPage(),
      const UCPage(),
      const SupportPage(),
    ];

    final labels = [
      tr('Home', 'ہوم'),
      tr('Cart', 'کارٹ'),
      tr('Orders', 'آرڈرز'),
      tr('Repair', 'مرمت'),
      tr('PUBG UC', 'پب جی یو سی'),
      tr('Support', 'سپورٹ'),
    ];

    final icons = [
      Icons.home_outlined,
      Icons.shopping_cart_outlined,
      Icons.receipt_long_outlined,
      Icons.build_circle_outlined,
      Icons.sports_esports_outlined,
      Icons.support_agent,
    ];

    return Scaffold(
      body: IndexedStack(index: selectedTab, children: pages),
      bottomNavigationBar: NavigationBar(
        backgroundColor: cardColor,
        indicatorColor: primaryColor.withOpacity(0.2),
        selectedIndex: selectedTab,
        onDestinationSelected: (i) => setState(() => selectedTab = i),
        destinations: List.generate(
          6,
          (i) => NavigationDestination(
            icon: i == 1
                ? Badge(
                    isLabelVisible: cartCount > 0,
                    label: Text('$cartCount'),
                    child: Icon(icons[i]),
                  )
                : Icon(icons[i]),
            label: labels[i],
          ),
        ),
      ),
    );
  }
}


class AdminSupportChatsTab extends StatelessWidget {
  const AdminSupportChatsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('support_chats')
          .orderBy('lastMessageAt', descending: true)
          .limit(100)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text(tr(
            'Unable to load chats. Check Firestore rules.',
            'چیٹس لوڈ نہیں ہو سکیں۔ فائر اسٹور رولز چیک کریں۔',
          )));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(child: Text(tr(
            'No customer messages yet',
            'ابھی کوئی کسٹمر پیغام نہیں آیا',
          )));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data();
            final email = (data['email'] ?? 'Customer').toString();
            final lastMessage = (data['lastMessage'] ?? '').toString();
            return Card(
              color: cardColor,
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: primaryColor,
                  child: Icon(Icons.person, color: bgColor),
                ),
                title: Text(email),
                subtitle: Text(lastMessage, maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: const Icon(Icons.chevron_right, color: primaryColor),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SupportChatPage(
                      chatId: doc.id,
                      isAdmin: true,
                      customerEmail: email,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// HOME PAGE

class HomePage extends StatelessWidget {
  final Map<Product, int> cart;
  final Function(Product) onAdd, onDecrease;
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
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final liveProducts = docs.isEmpty
            ? products
            : docs.where((doc) => doc.data()['available'] != false).map((doc) {
                final d = doc.data();
                final images = d['imageUrls'];
                final imageUrl = (d['imageUrl'] ?? (images is List && images.isNotEmpty ? images.first : '')).toString();
                return Product(
                  (d['name'] ?? '').toString(),
                  (d['category'] ?? '').toString(),
                  (d['price'] as num?)?.toDouble() ?? 0,
                  imageUrl,
                );
              }).where((p) => p.name.isNotEmpty && p.category.isNotEmpty).toList();
        final visibleProducts = liveProducts;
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
                      const Icon(Icons.location_on, color: primaryColor),
                      const Text('Quetta'),
                      const LanguageButton(),
                      IconButton(
                        tooltip: tr('Logout', 'لاگ آؤٹ'),
                        onPressed: () => FirebaseAuth.instance.signOut(),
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
                        colors: [Color(0xFF087F70), cardColor],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Welcome!', 'خوش آمدید!'),
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tr(
                            'Mobile Repairing & Accessories',
                            'موبائل مرمت اور لوازمات',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tr(
                            'Quality Service at Your Doorstep',
                            'بہترین سروس آپ کی دہلیز پر',
                          ),
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    tr('Categories', 'اقسام'),
                    style: const TextStyle(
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
                      itemBuilder: (context, i) => GestureDetector(
                        onTap: () => onCategoryTap(categories[i]),
                        child: Center(
                          child: Text(
                            urduMode.value
                                ? categoryUrdu[categories[i]]!
                                : categories[i],
                            style: const TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    tr('Featured Accessories', 'نمایاں لوازمات'),
                    style: const TextStyle(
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
                (context, i) {
                  final p = visibleProducts[i];
                  final q = cart[p] ?? 0;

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
                            onTap: () => onCategoryTap(p.category),
                            child: SizedBox(
                              width: double.infinity,
                              child: Image.network(
                                p.imageUrl,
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
                            productName(p.name),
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
                            'Rs. ${p.price.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () => onDecrease(p),
                              icon: const Icon(
                                Icons.remove_circle_outline,
                                size: 21,
                              ),
                            ),
                            Text(
                              '$q',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () => onAdd(p),
                              icon: const Icon(
                                Icons.add_circle,
                                color: primaryColor,
                                size: 21,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
                childCount: visibleProducts.length,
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
          const SliverToBoxAdapter(child: SizedBox(height: 25)),
        ],
      ),
    );
      },
    );
  }
}

// CATEGORY PAGE

class CategoryPage extends StatelessWidget {
  final String category;
  final Map<Product, int> cart;
  final Function(Product) onAdd, onDecrease;

  const CategoryPage({
    super.key,
    required this.category,
    required this.cart,
    required this.onAdd,
    required this.onDecrease,
  });

  IconData get categoryIcon {
    switch (category) {
      case 'Chargers': return Icons.battery_charging_full_rounded;
      case 'Handsfree': return Icons.headphones_rounded;
      case 'USB Cables': return Icons.usb_rounded;
      case 'Mobile Covers': return Icons.phone_iphone_rounded;
      case 'Screen Protectors': return Icons.phone_android_rounded;
      case 'Power Banks': return Icons.battery_5_bar_rounded;
      case 'Bluetooth Speakers': return Icons.speaker_rounded;
      case 'Computer Accessories': return Icons.computer_rounded;
      case 'Electric': return Icons.lightbulb_outline_rounded;
      case 'MP3': return Icons.music_note_rounded;
      case 'Modem / Router': return Icons.router_rounded;
      default: return Icons.widgets_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final sourceProducts = docs.isEmpty
            ? products
            : docs.where((doc) => doc.data()['available'] != false).map((doc) {
                final d = doc.data();
                final images = d['imageUrls'];
                final imageUrl = (d['imageUrl'] ?? (images is List && images.isNotEmpty ? images.first : '')).toString();
                return Product(
                  (d['name'] ?? '').toString(),
                  (d['category'] ?? '').toString(),
                  (d['price'] as num?)?.toDouble() ?? 0,
                  imageUrl,
                );
              }).where((p) => p.name.isNotEmpty && p.category.isNotEmpty).toList();
        final items = sourceProducts.where((p) => p.category == category).toList();
        final title = urduMode.value ? (categoryUrdu[category] ?? category) : category;
        final selectedCount = items.fold<int>(0, (sum, p) => sum + (cart[p] ?? 0));

        return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Center(
              child: Badge(
                isLabelVisible: selectedCount > 0,
                label: Text('$selectedCount'),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
          ),
        ],
      ),
      body: items.isEmpty
          ? Center(
              child: Text(tr('No products available', 'کوئی پروڈکٹ دستیاب نہیں')),
            )
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF063B8F), Color(0xFF1674E8), Color(0xFF5AA7FF)],
                          begin: AlignmentDirectional.topStart,
                          end: AlignmentDirectional.bottomEnd,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: 58,
                            width: 58,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(categoryIcon, color: Colors.white, size: 32),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  urduMode.value
                                      ? '${items.length} پروڈکٹس دستیاب ہیں'
                                      : '${items.length} products available',
                                  style: TextStyle(color: Colors.white.withOpacity(0.9)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.68,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final p = items[index];
                        final quantity = cart[p] ?? 0;
                        return Container(
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFE5EBF3)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.035),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                                  child: Container(
                                    color: const Color(0xFFF8FAFF),
                                    padding: const EdgeInsets.all(8),
                                    child: Image.network(
                                    p.imageUrl,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => Container(
                                      color: bgColor,
                                      child: const Icon(Icons.image_not_supported_outlined, size: 38, color: mutedColor),
                                    ),
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      productName(p.name),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      'Rs. ${p.price.toStringAsFixed(0)}',
                                      style: const TextStyle(color: primaryColor, fontSize: 15, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 7),
                                    Row(
                                      children: [
                                        _CategoryQuantityButton(
                                          icon: Icons.remove_rounded,
                                          onTap: quantity > 0 ? () => onDecrease(p) : null,
                                        ),
                                        Expanded(
                                          child: Center(
                                            child: Text(
                                              '$quantity',
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                            ),
                                          ),
                                        ),
                                        _CategoryQuantityButton(
                                          icon: Icons.add_rounded,
                                          onTap: () => onAdd(p),
                                          filled: true,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      childCount: items.length,
                    ),
                  ),
                ),
              ],
            ),
        );
      },
    );
  }
}

class _CategoryQuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;

  const _CategoryQuantityButton({
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 34,
      child: IconButton(
        onPressed: onTap,
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          backgroundColor: filled ? primaryColor : const Color(0xFFEAF0F8),
          foregroundColor: filled ? Colors.white : primaryColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        icon: Icon(icon, size: 19),
      ),
    );
  }
}

// PRODUCT CARD

class ProductCard extends StatelessWidget {
  final Product product;
  final int quantity;
  final VoidCallback onAdd, onDecrease;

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
                  productName(product.name),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Text(
                  'Rs. ${product.price.toStringAsFixed(0)}',
                  style: const TextStyle(color: primaryColor),
                ),
                if (quantity > 0)
                  Text(
                    '${tr('Selected', 'منتخب')}: $quantity',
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

// CART PAGE

class CartPage extends StatelessWidget {
  final Map<Product, int> cart;
  final double total;
  final Function(Product) onAdd, onDecrease;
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
      appBar: AppBar(title: Text(tr('My Cart', 'میرا کارٹ'))),
      body: cart.isEmpty
          ? Center(
              child: Text(
                tr('Your cart is empty', 'آپ کا کارٹ خالی ہے'),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: cart.entries
                        .map(
                          (e) => ProductCard(
                            product: e.key,
                            quantity: e.value,
                            onAdd: () => onAdd(e.key),
                            onDecrease: () => onDecrease(e.key),
                          ),
                        )
                        .toList(),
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
                          Text(tr('Total Amount', 'کل رقم')),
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
                          child: Text(
                            tr('Proceed to Checkout', 'چیک آؤٹ کریں'),
                          ),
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

// CHECKOUT PAGE

class CheckoutPage extends StatefulWidget {
  final Future<void> Function(String, String, String, String, String) onSubmit;

  const CheckoutPage({super.key, required this.onSubmit});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();

  String deliveryType = 'Shop Pickup';
  String paymentMethod = 'Cash at Shop';
  bool submitting = false;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (name.text.trim().isEmpty ||
        phone.text.trim().isEmpty ||
        (deliveryType == 'Home Delivery' && address.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('Please complete all fields', 'تمام خانے پُر کریں')),
        ),
      );
      return;
    }

    setState(() => submitting = true);

    await widget.onSubmit(
      name.text.trim(),
      phone.text.trim(),
      address.text.trim(),
      deliveryType,
      paymentMethod,
    );

    if (mounted) setState(() => submitting = false);

    if (mounted && Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('Checkout', 'چیک آؤٹ'))),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              tr('Customer Information', 'کسٹمر کی معلومات'),
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: name,
              decoration: InputDecoration(
                labelText: tr('Full Name', 'پورا نام'),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: tr('Phone Number', 'فون نمبر'),
              ),
            ),
            const SizedBox(height: 15),
            Text(tr('Delivery Option', 'ڈیلیوری کا طریقہ'), style: const TextStyle(fontWeight: FontWeight.bold)),
            DropdownButtonFormField<String>(
              value: deliveryType,
              decoration: InputDecoration(labelText: tr('Choose pickup or delivery', 'پک اپ یا ڈیلیوری منتخب کریں')),
              items: [
                DropdownMenuItem(value: 'Shop Pickup', child: Text(tr('Shop Pickup', 'دکان سے وصول کریں'))),
                DropdownMenuItem(value: 'Home Delivery', child: Text(tr('Home Delivery', 'گھر پر ڈیلیوری'))),
              ],
              onChanged: (value) { if (value != null) setState(() => deliveryType = value); },
            ),
            const SizedBox(height: 15),
            if (deliveryType == 'Home Delivery') ...[
              TextField(
                controller: address,
                maxLines: 3,
                decoration: InputDecoration(labelText: tr('Full Delivery Address', 'مکمل ڈیلیوری پتہ')),
              ),
              const SizedBox(height: 15),
            ],
            Text(tr('Payment Method', 'ادائیگی کا طریقہ'), style: const TextStyle(fontWeight: FontWeight.bold)),
            DropdownButtonFormField<String>(
              value: paymentMethod,
              decoration: InputDecoration(labelText: tr('Choose payment method', 'ادائیگی منتخب کریں')),
              items: [
                DropdownMenuItem(value: 'Cash on Delivery', child: Text(tr('Cash on Delivery', 'ڈیلیوری پر نقد'))),
                DropdownMenuItem(value: 'Cash at Shop', child: Text(tr('Cash at Shop', 'دکان پر نقد'))),
                DropdownMenuItem(value: 'Easypaisa', child: const Text('Easypaisa')),
                DropdownMenuItem(value: 'JazzCash', child: const Text('JazzCash')),
                DropdownMenuItem(value: 'Bank Transfer', child: Text(tr('Bank Transfer', 'بینک ٹرانسفر'))),
              ],
              onChanged: (value) { if (value != null) setState(() => paymentMethod = value); },
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: submitting ? null : submit,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: submitting
                    ? const CircularProgressIndicator()
                    : Text(tr('Place Order', 'آرڈر جمع کریں')),
              ),
            ),
          ],
        ),
      );
}

// REPAIR PAGE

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
    if ([name, phone, model, issue]
        .any((c) => c.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('Please fill all fields', 'تمام خانے پُر کریں')),
        ),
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
        SnackBar(
          content: Text(
            tr('Repair booking submitted!', 'مرمت کی بکنگ جمع ہوگئی!'),
          ),
        ),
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
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(tr('Mobile Repair Booking', 'موبائل مرمت کی بکنگ')),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(
                labelText: tr('Customer Name', 'کسٹمر کا نام'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: tr('Phone Number', 'فون نمبر'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: model,
              decoration: InputDecoration(
                labelText: tr('Mobile Model', 'موبائل ماڈل'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: issue,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: tr('Describe Mobile Problem', 'موبائل کا مسئلہ بتائیں'),
              ),
            ),
            const SizedBox(height: 15),
            Text(tr('Service Type', 'سروس کی قسم')),
            DropdownButton<String>(
              value: serviceType,
              isExpanded: true,
              items: [
                DropdownMenuItem(
                  value: 'At Shop',
                  child: Text(tr('At Shop', 'دکان پر')),
                ),
                DropdownMenuItem(
                  value: 'Home Delivery',
                  child: Text(tr('Home Delivery', 'گھر پر ڈیلیوری')),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => serviceType = v);
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: submitting ? null : submitRepair,
              child: submitting
                  ? const CircularProgressIndicator()
                  : Text(tr('Submit Repair Booking', 'مرمت کی بکنگ جمع کریں')),
            ),
          ],
        ),
      );
}

// PUBG UC PAGE

class UCPage extends StatefulWidget {
  const UCPage({super.key});

  @override
  State<UCPage> createState() => _UCPageState();
}

class _UCPageState extends State<UCPage> {
  final playerId = TextEditingController();
  final playerName = TextEditingController();
  final phone = TextEditingController();

  String selectedPackage = '60 UC';
  bool submitting = false;

  final packages = [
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

  Future<void> submitUCOrder() async {
    if (playerId.text.trim().isEmpty ||
        playerName.text.trim().isEmpty ||
        phone.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(
          'Please complete all fields',
          'تمام خانے پُر کریں',
        ))),
      );
      return;
    }

    setState(() => submitting = true);
    try {
      final priceDoc = await FirebaseFirestore.instance
          .collection('settings')
          .doc('pubg_uc_prices')
          .get();
      final savedPrices = priceDoc.data()?['prices'];
      final price = savedPrices is Map && savedPrices[selectedPackage] is num
          ? (savedPrices[selectedPackage] as num).toDouble()
          : (defaultUCPrices[selectedPackage] ?? 0);

      final orderRef =
          FirebaseDatabase.instance.ref().child('pubg_uc_orders').push();

      await orderRef.set({
        'playerId': playerId.text.trim(),
        'playerName': playerName.text.trim(),
        'phone': phone.text.trim(),
        'package': selectedPackage,
        'price': price,
        'currency': 'PKR',
        'userId': FirebaseAuth.instance.currentUser?.uid ?? '',
        'status': 'Pending',
        'createdAt': ServerValue.timestamp,
      });

      if (!mounted) return;
      playerId.clear();
      playerName.clear();
      phone.clear();
      setState(() => selectedPackage = '60 UC');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(
          'PUBG UC order submitted successfully!',
          'پب جی یو سی آرڈر جمع ہوگیا!',
        ))),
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
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('PUBG UC Order', 'پب جی یو سی آرڈر'))),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Icon(Icons.sports_esports, color: primaryColor, size: 65),
            const SizedBox(height: 15),
            Text(
              tr('PUBG UC Top Up', 'پب جی یو سی ٹاپ اپ'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: playerId,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: tr('PUBG Player ID', 'پب جی پلیئر آئی ڈی'),
                prefixIcon: const Icon(Icons.numbers),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: playerName,
              decoration: InputDecoration(
                labelText: tr('Player Name', 'پلیئر کا نام'),
                prefixIcon: const Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: tr('Mobile Number', 'موبائل نمبر'),
                prefixIcon: const Icon(Icons.phone),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              tr('Select UC Package', 'یو سی پیکج منتخب کریں'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('settings')
                  .doc('pubg_uc_prices')
                  .snapshots(),
              builder: (context, priceSnapshot) {
                final saved = priceSnapshot.data?.data()?['prices'];
                final prices = saved is Map
                    ? Map<String, dynamic>.from(saved)
                    : <String, dynamic>{};
                double priceFor(String package) =>
                    (prices[package] as num?)?.toDouble() ??
                    (defaultUCPrices[package] ?? 0);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      value: selectedPackage,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.shopping_bag),
                      ),
                      items: packages.map((p) => DropdownMenuItem(
                        value: p,
                        child: Text('$p  •  Rs. ${priceFor(p).toStringAsFixed(0)}'),
                      )).toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => selectedPackage = v);
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${tr('Package price', 'پیکج کی قیمت')}: Rs. ${priceFor(selectedPackage).toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: primaryColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                );
              },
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
                      : Text(tr('Submit UC Order', 'یو سی آرڈر جمع کریں')),
                ),
              ),
            ),
          ],
        ),
      );
}

// ORDERS PAGE

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: Text(tr('My Orders', 'میرے آرڈرز'))),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: userId)
            .orderBy('createdAt', descending: true)
            .limit(50)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                tr('Unable to load orders', 'آرڈرز لوڈ نہیں ہو سکے'),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(tr('No orders found', 'کوئی آرڈر نہیں ملا')),
            );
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
                    '${tr('Phone', 'فون')}: ${data['phone'] ?? ''}\n'
                    '${tr('Status', 'حیثیت')}: ${data['status'] ?? 'Pending'}',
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

// IN-APP CUSTOMER SUPPORT CHAT

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    return SupportChatPage(
      chatId: user.uid,
      isAdmin: false,
      customerEmail: user.email ?? 'Customer',
    );
  }
}

class SupportChatPage extends StatefulWidget {
  final String chatId;
  final bool isAdmin;
  final String customerEmail;

  const SupportChatPage({
    super.key,
    required this.chatId,
    required this.isAdmin,
    required this.customerEmail,
  });

  @override
  State<SupportChatPage> createState() => _SupportChatPageState();
}

class _SupportChatPageState extends State<SupportChatPage> {
  final messageController = TextEditingController();
  final scrollController = ScrollController();
  bool sending = false;

  CollectionReference<Map<String, dynamic>> get messagesRef =>
      FirebaseFirestore.instance
          .collection('support_chats')
          .doc(widget.chatId)
          .collection('messages');

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty || sending) return;

    setState(() => sending = true);
    try {
      final user = FirebaseAuth.instance.currentUser!;
      final chatRef = FirebaseFirestore.instance
          .collection('support_chats')
          .doc(widget.chatId);

      await chatRef.set({
        'userId': widget.chatId,
        'email': widget.customerEmail,
        'lastMessage': text,
        'lastMessageAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await messagesRef.add({
        'text': text,
        'senderId': user.uid,
        'senderRole': widget.isAdmin ? 'admin' : 'customer',
        'createdAt': FieldValue.serverTimestamp(),
      });

      messageController.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Message send failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isAdmin
            ? widget.customerEmail
            : tr('Customer Support Chat', 'کسٹمر سپورٹ چیٹ')),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: messagesRef.orderBy('createdAt').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text(tr(
                    'Chat unavailable. Check Firestore rules.',
                    'چیٹ دستیاب نہیں۔ فائر اسٹور رولز چیک کریں۔',
                  )));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return Center(child: Text(tr(
                    'Send us a message. Our team will reply here.',
                    'ہمیں پیغام بھیجیں، ہماری ٹیم یہیں جواب دے گی۔',
                  )));
                }
                return ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(14),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data();
                    final mine = widget.isAdmin
                        ? data['senderRole'] == 'admin'
                        : data['senderRole'] == 'customer';
                    return Align(
                      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.78,
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: mine ? primaryColor : const Color(0xFFE8EEF7),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          (data['text'] ?? '').toString(),
                          style: TextStyle(
                            color: mine ? Colors.white : const Color(0xFF172033),
                            fontSize: 15,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              color: cardColor,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => sendMessage(),
                      decoration: InputDecoration(
                        hintText: tr('Type your message...', 'اپنا پیغام لکھیں...'),
                        filled: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: sending ? null : sendMessage,
                    icon: sending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                    style: IconButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: bgColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
), '');
          batch.set(db.collection('categories').doc(id), {
            'name': name,
            'imageUrl': categoryImages[name] ?? '',
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }

      for (final p in products) {
        if (!existingProductNames.contains(p.name.toLowerCase())) {
          final id = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
          batch.set(db.collection('categories').doc(id), {
            'name': name,
            'imageUrl': categoryImages[name] ?? '',
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }

      for (final p in products) {
        if (!existingProductNames.contains(p.name.toLowerCase())) {
          final id = p.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
          batch.set(db.collection('products').doc(id), {
            'name': p.name,
            'category': p.category,
            'price': p.price,
            'description': '',
            'imageUrls': [p.imageUrl],
            'imageUrl': p.imageUrl,
            'available': true,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Default catalog setup failed: $e');
    }
  }

  Future<String?> uploadOne(ImageSource source, String folder) async {
    final file = await ImagePicker().pickImage(source: source, imageQuality: 82, maxWidth: 1600);
    if (file == null) return null;
    final ref = storage.ref().child('catalog/$folder/${DateTime.now().microsecondsSinceEpoch}_${file.name}');
    await ref.putFile(File(file.path));
    return ref.getDownloadURL();
  }

  Future<List<String>> uploadMany(List<String> old) async {
    final files = await ImagePicker().pickMultiImage(imageQuality: 82, maxWidth: 1600);
    final result = <String>[...old];
    for (final file in files) {
      final ref = storage.ref().child('catalog/products/${DateTime.now().microsecondsSinceEpoch}_${file.name}');
      await ref.putFile(File(file.path));
      result.add(await ref.getDownloadURL());
    }
    return result;
  }

  Future<void> categoryDialog([QueryDocumentSnapshot<Map<String, dynamic>>? doc]) async {
    final name = TextEditingController(text: doc?.data()['name']?.toString() ?? '');
    var image = doc?.data()['imageUrl']?.toString() ?? '';
    await showDialog<void>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setD) => AlertDialog(
      title: Text(doc == null ? tr('Add category', 'نئی کیٹیگری') : tr('Edit category', 'کیٹیگری تبدیل کریں')),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: InputDecoration(labelText: tr('Category name', 'کیٹیگری کا نام'))),
        if (image.isNotEmpty) Padding(padding: const EdgeInsets.all(8), child: Image.network(image, height: 90)),
        OutlinedButton.icon(onPressed: () async { try { final u = await uploadOne(ImageSource.gallery, 'categories'); if (u != null) setD(() => image = u); } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: $e'))); } }, icon: const Icon(Icons.image), label: Text(tr('Choose category picture', 'کیٹیگری کی تصویر منتخب کریں'))),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Cancel', 'منسوخ'))),
        ElevatedButton(onPressed: () async {
          if (name.text.trim().isEmpty) return;
          try { await db.collection('categories').doc(doc?.id).set({'name': name.text.trim(), 'imageUrl': image, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true)); if (ctx.mounted) Navigator.pop(ctx); }
          catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e'))); }
        }, child: Text(tr('Save', 'محفوظ کریں'))),
      ],
    )));
    name.dispose();
  }

  Future<void> productDialog([QueryDocumentSnapshot<Map<String, dynamic>>? doc]) async {
    final d = doc?.data() ?? <String, dynamic>{};
    final name = TextEditingController(text: d['name']?.toString() ?? '');
    final price = TextEditingController(text: d['price']?.toString() ?? '');
    final description = TextEditingController(text: d['description']?.toString() ?? '');
    final categoryDocs = await db.collection('categories').get();
    final names = categoryDocs.docs.map((e) => e.data()['name']?.toString() ?? '').where((e) => e.isNotEmpty).toList();
    var category = d['category']?.toString() ?? (names.isEmpty ? '' : names.first);
    var images = List<String>.from(d['imageUrls'] ?? (d['imageUrl'] == null || d['imageUrl'] == '' ? <String>[] : [d['imageUrl']]));
    var available = d['available'] as bool? ?? true;
    if (!mounted) return;
    await showDialog<void>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setD) => AlertDialog(
      title: Text(doc == null ? tr('Add product', 'نئی پروڈکٹ') : tr('Edit product', 'پروڈکٹ تبدیل کریں')),
      content: SizedBox(width: 420, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: InputDecoration(labelText: tr('Product name', 'پروڈکٹ کا نام'))),
        TextField(controller: price, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: tr('Price (PKR)', 'قیمت (روپے)'))),
        if (names.isNotEmpty) DropdownButtonFormField<String>(value: names.contains(category) ? category : names.first, decoration: InputDecoration(labelText: tr('Category', 'کیٹیگری')), items: names.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setD(() => category = v ?? category)),
        TextField(controller: description, maxLines: 2, decoration: InputDecoration(labelText: tr('Description', 'تفصیل'))),
        SwitchListTile(value: available, title: Text(tr('Available / in stock', 'دستیاب ہے')), onChanged: (v) => setD(() => available = v)),
        if (images.isNotEmpty) SizedBox(height: 90, child: ListView(scrollDirection: Axis.horizontal, children: images.map((u) => Padding(padding: const EdgeInsets.all(4), child: Stack(children: [Image.network(u, height: 80, width: 80, fit: BoxFit.cover), Positioned(right: 0, child: IconButton(onPressed: () => setD(() => images.remove(u)), icon: const Icon(Icons.cancel, color: Colors.red))) ]))).toList())),
        OutlinedButton.icon(onPressed: () async { try { final v = await uploadMany(images); setD(() => images = v); } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: $e'))); } }, icon: const Icon(Icons.add_photo_alternate), label: Text(tr('Add multiple pictures', 'متعدد تصاویر شامل کریں'))),
      ]))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Cancel', 'منسوخ'))),
        ElevatedButton(onPressed: () async {
          final p = double.tryParse(price.text.trim());
          if (name.text.trim().isEmpty || p == null || p < 0 || category.isEmpty) return;
          try {
            await db.collection('products').doc(doc?.id).set({'name': name.text.trim(), 'price': p, 'category': category, 'description': description.text.trim(), 'imageUrls': images, 'imageUrl': images.isEmpty ? '' : images.first, 'available': available, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
            if (ctx.mounted) Navigator.pop(ctx);
          } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e'))); }
        }, child: Text(tr('Save product', 'پروڈکٹ محفوظ کریں'))),
      ],
    )));
    name.dispose(); price.dispose(); description.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(12), children: [
    Row(children: [Expanded(child: Text(tr('Categories', 'کیٹیگریز'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))), ElevatedButton.icon(onPressed: () => categoryDialog(), icon: const Icon(Icons.add), label: Text(tr('Add', 'شامل کریں')))]),
    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(stream: db.collection('categories').orderBy('name').snapshots(), builder: (context, snap) {
      if (snap.hasError) return Text(tr('Could not load categories. Check Firestore rules.', 'کیٹیگریز لوڈ نہیں ہو سکیں۔'));
      final docs = snap.data?.docs ?? [];
      return Column(children: docs.map((doc) => Card(color: cardColor, child: ListTile(
        leading: (doc.data()['imageUrl'] ?? '').toString().isEmpty ? const CircleAvatar(child: Icon(Icons.category)) : CircleAvatar(backgroundImage: NetworkImage(doc.data()['imageUrl'])),
        title: Text(doc.data()['name']?.toString() ?? ''),
        trailing: Wrap(children: [
          IconButton(onPressed: () => categoryDialog(doc), icon: const Icon(Icons.edit_outlined)),
          IconButton(onPressed: () => db.collection('categories').doc(doc.id).delete(), icon: const Icon(Icons.delete_outline, color: Colors.red)),
        ]),
      ))).toList());
    }),
    const Divider(height: 28),
    Row(children: [Expanded(child: Text(tr('Products', 'پروڈکٹس'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))), ElevatedButton.icon(onPressed: () => productDialog(), icon: const Icon(Icons.add), label: Text(tr('Add product', 'پروڈکٹ شامل کریں')))]),
    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(stream: db.collection('products').orderBy('name').snapshots(), builder: (context, snap) {
      if (snap.hasError) return Text(tr('Could not load products. Check Firestore rules.', 'پروڈکٹس لوڈ نہیں ہو سکیں۔'));
      final docs = snap.data?.docs ?? [];
      return Column(children: docs.map((doc) {
        final x = doc.data(); final img = (x['imageUrl'] ?? '').toString();
        return Card(color: cardColor, child: ListTile(
          leading: img.isEmpty ? const CircleAvatar(child: Icon(Icons.inventory_2)) : CircleAvatar(backgroundImage: NetworkImage(img)),
          title: Text(x['name']?.toString() ?? ''),
          subtitle: Text('Rs. ${x['price'] ?? 0} • ${x['category'] ?? ''} • ${(x['available'] ?? true) ? tr('Available', 'دستیاب') : tr('Out of stock', 'اسٹاک ختم')}'),
          trailing: Wrap(children: [
            IconButton(onPressed: () => productDialog(doc), icon: const Icon(Icons.edit_outlined)),
            IconButton(onPressed: () => db.collection('products').doc(doc.id).delete(), icon: const Icon(Icons.delete_outline, color: Colors.red)),
          ]),
        ));
      }).toList());
    }),
  ]);
}


class AdminRecordsTab extends StatelessWidget {
  final String collection;
  final bool repair;
  const AdminRecordsTab({super.key, required this.collection, required this.repair});

  Future<void> updateStatus(String id, String status) {
    return FirebaseFirestore.instance.collection(collection).doc(id).update({'status': status});
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection(collection).orderBy('createdAt', descending: true).limit(100).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text(tr('Unable to load records. Check Firestore rules.', 'ریکارڈ لوڈ نہیں ہو سکا۔ فائر اسٹور رولز چیک کریں۔')));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(child: Text(repair ? tr('No repair bookings yet', 'ابھی کوئی مرمت بکنگ نہیں') : tr('No shop orders yet', 'ابھی کوئی آرڈر نہیں')));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data();
            final status = (data['status'] ?? 'Pending').toString();
            final title = repair ? (data['name'] ?? 'Customer').toString() : (data['customerName'] ?? 'Customer').toString();
            final details = repair
                ? '${data['phone'] ?? ''} • ${data['mobileModel'] ?? ''}\n${data['issue'] ?? ''}\n${data['serviceType'] ?? ''}'
                : '${data['phone'] ?? ''} • Rs. ${data['total'] ?? 0}\n${data['deliveryType'] ?? 'Not specified'} • ${data['paymentMethod'] ?? 'Not specified'}\n${data['address'] ?? ''}';
            return Card(
              color: cardColor,
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                      PopupMenuButton<String>(
                        initialValue: status,
                        onSelected: (value) async {
                          try {
                            await updateStatus(doc.id, value);
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Status update failed: $e')));
                            }
                          }
                        },
                        itemBuilder: (_) => ['Pending', 'Confirmed', 'Processing', 'Ready', 'Completed', 'Cancelled']
                            .map((v) => PopupMenuItem(value: v, child: Text(v))).toList(),
                        child: Chip(label: Text(status), backgroundColor: primaryColor.withOpacity(0.15)),
                      ),
                    ]),
                    const SizedBox(height: 6),
                    Text(details, style: const TextStyle(color: mutedColor)),
                    if (!repair && data['items'] is List)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text((data['items'] as List).map((item) => '${item['product']} x${item['quantity']}').join(', ')),
                      ),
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


class UCPricesAdminTab extends StatelessWidget {
  const UCPricesAdminTab({super.key});

  Future<void> editPrice(BuildContext context, String package, double currentPrice) async {
    final controller = TextEditingController(text: currentPrice.toStringAsFixed(0));
    final newPrice = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${tr('Set price for', 'قیمت مقرر کریں')}: $package'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: tr('Price in PKR', 'قیمت پاکستانی روپے میں'),
            prefixText: 'Rs. ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(tr('Cancel', 'منسوخ')),
          ),
          ElevatedButton(
            onPressed: () {
              final value = double.tryParse(controller.text.trim());
              if (value == null || value < 0) return;
              Navigator.pop(dialogContext, value);
            },
            child: Text(tr('Save', 'محفوظ کریں')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (newPrice == null) return;

    try {
      final ref = FirebaseFirestore.instance.collection('settings').doc('pubg_uc_prices');
      final snapshot = await ref.get();
      final data = snapshot.data() ?? <String, dynamic>{};
      final prices = Map<String, dynamic>.from(data['prices'] ?? {});
      prices[package] = newPrice;
      await ref.set({'prices': prices}, SetOptions(merge: true));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('UC price updated', 'یو سی قیمت اپ ڈیٹ ہوگئی'))),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Price update failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseFirestore.instance.collection('settings').doc('pubg_uc_prices');
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: ref.snapshots(),
      builder: (context, snapshot) {
        final saved = snapshot.data?.data()?['prices'];
        final prices = saved is Map ? Map<String, dynamic>.from(saved) : <String, dynamic>{};
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              tr('Manage PUBG UC package prices', 'پب جی یو سی پیکج کی قیمتیں تبدیل کریں'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(tr('Changes appear automatically in the customer UC tab.', 'تبدیلیاں کسٹمر کے یو سی ٹیب میں خود نظر آئیں گی۔')),
            const SizedBox(height: 12),
            ...defaultUCPrices.entries.map((entry) {
              final price = (prices[entry.key] as num?)?.toDouble() ?? entry.value;
              return Card(
                color: cardColor,
                child: ListTile(
                  title: Text(entry.key),
                  subtitle: Text('Rs. ${price.toStringAsFixed(0)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit, color: primaryColor),
                    onPressed: () => editPrice(context, entry.key, price),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

// CUSTOMER MAIN SCREEN

// CUSTOMER MAIN SCREEN

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedTab = 0;
  final Map<Product, int> cart = {};

  int get cartCount => cart.values.fold(0, (a, b) => a + b);

  double get cartTotal =>
      cart.entries.fold(0, (sum, e) => sum + e.key.price * e.value);

  void addProduct(Product p) =>
      setState(() => cart[p] = (cart[p] ?? 0) + 1);

  void decreaseProduct(Product p) => setState(() {
        if (cart.containsKey(p)) {
          if (cart[p]! > 1) {
            cart[p] = cart[p]! - 1;
          } else {
            cart.remove(p);
          }
        }
      });

  Future<void> placeOrder(
    String name,
    String phone,
    String address,
    String deliveryType,
    String paymentMethod,
  ) async {
    if (cart.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;

    final items = cart.entries.map((e) => {
          'product': e.key.name,
          'category': e.key.category,
          'price': e.key.price,
          'quantity': e.value,
        }).toList();

    try {
      await FirebaseFirestore.instance.collection('orders').add({
        'customerName': name,
        'phone': phone,
        'address': address,
        'deliveryType': deliveryType,
        'paymentMethod': paymentMethod,
        'email': user?.email ?? '',
        'userId': user?.uid ?? '',
        'items': items,
        'total': cartTotal,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() {
        cart.clear();
        selectedTab = 0;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Order submitted successfully!',
              'آرڈر کامیابی سے جمع ہوگیا',
            ),
          ),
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
        onCheckout: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CheckoutPage(onSubmit: placeOrder),
          ),
        ),
      ),
      const OrdersPage(),
      const RepairPage(),
      const UCPage(),
      const SupportPage(),
    ];

    final labels = [
      tr('Home', 'ہوم'),
      tr('Cart', 'کارٹ'),
      tr('Orders', 'آرڈرز'),
      tr('Repair', 'مرمت'),
      tr('PUBG UC', 'پب جی یو سی'),
      tr('Support', 'سپورٹ'),
    ];

    final icons = [
      Icons.home_outlined,
      Icons.shopping_cart_outlined,
      Icons.receipt_long_outlined,
      Icons.build_circle_outlined,
      Icons.sports_esports_outlined,
      Icons.support_agent,
    ];

    return Scaffold(
      body: IndexedStack(index: selectedTab, children: pages),
      bottomNavigationBar: NavigationBar(
        backgroundColor: cardColor,
        indicatorColor: primaryColor.withOpacity(0.2),
        selectedIndex: selectedTab,
        onDestinationSelected: (i) => setState(() => selectedTab = i),
        destinations: List.generate(
          6,
          (i) => NavigationDestination(
            icon: i == 1
                ? Badge(
                    isLabelVisible: cartCount > 0,
                    label: Text('$cartCount'),
                    child: Icon(icons[i]),
                  )
                : Icon(icons[i]),
            label: labels[i],
          ),
        ),
      ),
    );
  }
}


class AdminSupportChatsTab extends StatelessWidget {
  const AdminSupportChatsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('support_chats')
          .orderBy('lastMessageAt', descending: true)
          .limit(100)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text(tr(
            'Unable to load chats. Check Firestore rules.',
            'چیٹس لوڈ نہیں ہو سکیں۔ فائر اسٹور رولز چیک کریں۔',
          )));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(child: Text(tr(
            'No customer messages yet',
            'ابھی کوئی کسٹمر پیغام نہیں آیا',
          )));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data();
            final email = (data['email'] ?? 'Customer').toString();
            final lastMessage = (data['lastMessage'] ?? '').toString();
            return Card(
              color: cardColor,
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: primaryColor,
                  child: Icon(Icons.person, color: bgColor),
                ),
                title: Text(email),
                subtitle: Text(lastMessage, maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: const Icon(Icons.chevron_right, color: primaryColor),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SupportChatPage(
                      chatId: doc.id,
                      isAdmin: true,
                      customerEmail: email,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// HOME PAGE

class HomePage extends StatelessWidget {
  final Map<Product, int> cart;
  final Function(Product) onAdd, onDecrease;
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
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final liveProducts = docs.isEmpty
            ? products
            : docs.where((doc) => doc.data()['available'] != false).map((doc) {
                final d = doc.data();
                final images = d['imageUrls'];
                final imageUrl = (d['imageUrl'] ?? (images is List && images.isNotEmpty ? images.first : '')).toString();
                return Product(
                  (d['name'] ?? '').toString(),
                  (d['category'] ?? '').toString(),
                  (d['price'] as num?)?.toDouble() ?? 0,
                  imageUrl,
                );
              }).where((p) => p.name.isNotEmpty && p.category.isNotEmpty).toList();
        final visibleProducts = liveProducts;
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
                      const Icon(Icons.location_on, color: primaryColor),
                      const Text('Quetta'),
                      const LanguageButton(),
                      IconButton(
                        tooltip: tr('Logout', 'لاگ آؤٹ'),
                        onPressed: () => FirebaseAuth.instance.signOut(),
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
                        colors: [Color(0xFF087F70), cardColor],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Welcome!', 'خوش آمدید!'),
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tr(
                            'Mobile Repairing & Accessories',
                            'موبائل مرمت اور لوازمات',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tr(
                            'Quality Service at Your Doorstep',
                            'بہترین سروس آپ کی دہلیز پر',
                          ),
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    tr('Categories', 'اقسام'),
                    style: const TextStyle(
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
                      itemBuilder: (context, i) => GestureDetector(
                        onTap: () => onCategoryTap(categories[i]),
                        child: Center(
                          child: Text(
                            urduMode.value
                                ? categoryUrdu[categories[i]]!
                                : categories[i],
                            style: const TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    tr('Featured Accessories', 'نمایاں لوازمات'),
                    style: const TextStyle(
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
                (context, i) {
                  final p = visibleProducts[i];
                  final q = cart[p] ?? 0;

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
                            onTap: () => onCategoryTap(p.category),
                            child: SizedBox(
                              width: double.infinity,
                              child: Image.network(
                                p.imageUrl,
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
                            productName(p.name),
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
                            'Rs. ${p.price.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () => onDecrease(p),
                              icon: const Icon(
                                Icons.remove_circle_outline,
                                size: 21,
                              ),
                            ),
                            Text(
                              '$q',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () => onAdd(p),
                              icon: const Icon(
                                Icons.add_circle,
                                color: primaryColor,
                                size: 21,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
                childCount: visibleProducts.length,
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
          const SliverToBoxAdapter(child: SizedBox(height: 25)),
        ],
      ),
    );
      },
    );
  }
}

// CATEGORY PAGE

class CategoryPage extends StatelessWidget {
  final String category;
  final Map<Product, int> cart;
  final Function(Product) onAdd, onDecrease;

  const CategoryPage({
    super.key,
    required this.category,
    required this.cart,
    required this.onAdd,
    required this.onDecrease,
  });

  IconData get categoryIcon {
    switch (category) {
      case 'Chargers': return Icons.battery_charging_full_rounded;
      case 'Handsfree': return Icons.headphones_rounded;
      case 'USB Cables': return Icons.usb_rounded;
      case 'Mobile Covers': return Icons.phone_iphone_rounded;
      case 'Screen Protectors': return Icons.phone_android_rounded;
      case 'Power Banks': return Icons.battery_5_bar_rounded;
      case 'Bluetooth Speakers': return Icons.speaker_rounded;
      case 'Computer Accessories': return Icons.computer_rounded;
      case 'Electric': return Icons.lightbulb_outline_rounded;
      case 'MP3': return Icons.music_note_rounded;
      case 'Modem / Router': return Icons.router_rounded;
      default: return Icons.widgets_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final sourceProducts = docs.isEmpty
            ? products
            : docs.where((doc) => doc.data()['available'] != false).map((doc) {
                final d = doc.data();
                final images = d['imageUrls'];
                final imageUrl = (d['imageUrl'] ?? (images is List && images.isNotEmpty ? images.first : '')).toString();
                return Product(
                  (d['name'] ?? '').toString(),
                  (d['category'] ?? '').toString(),
                  (d['price'] as num?)?.toDouble() ?? 0,
                  imageUrl,
                );
              }).where((p) => p.name.isNotEmpty && p.category.isNotEmpty).toList();
        final items = sourceProducts.where((p) => p.category == category).toList();
        final title = urduMode.value ? (categoryUrdu[category] ?? category) : category;
        final selectedCount = items.fold<int>(0, (sum, p) => sum + (cart[p] ?? 0));

        return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Center(
              child: Badge(
                isLabelVisible: selectedCount > 0,
                label: Text('$selectedCount'),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
          ),
        ],
      ),
      body: items.isEmpty
          ? Center(
              child: Text(tr('No products available', 'کوئی پروڈکٹ دستیاب نہیں')),
            )
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF063B8F), Color(0xFF1674E8), Color(0xFF5AA7FF)],
                          begin: AlignmentDirectional.topStart,
                          end: AlignmentDirectional.bottomEnd,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: 58,
                            width: 58,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(categoryIcon, color: Colors.white, size: 32),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  urduMode.value
                                      ? '${items.length} پروڈکٹس دستیاب ہیں'
                                      : '${items.length} products available',
                                  style: TextStyle(color: Colors.white.withOpacity(0.9)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.68,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final p = items[index];
                        final quantity = cart[p] ?? 0;
                        return Container(
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFE5EBF3)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.035),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                                  child: Container(
                                    color: const Color(0xFFF8FAFF),
                                    padding: const EdgeInsets.all(8),
                                    child: Image.network(
                                    p.imageUrl,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => Container(
                                      color: bgColor,
                                      child: const Icon(Icons.image_not_supported_outlined, size: 38, color: mutedColor),
                                    ),
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      productName(p.name),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      'Rs. ${p.price.toStringAsFixed(0)}',
                                      style: const TextStyle(color: primaryColor, fontSize: 15, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 7),
                                    Row(
                                      children: [
                                        _CategoryQuantityButton(
                                          icon: Icons.remove_rounded,
                                          onTap: quantity > 0 ? () => onDecrease(p) : null,
                                        ),
                                        Expanded(
                                          child: Center(
                                            child: Text(
                                              '$quantity',
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                            ),
                                          ),
                                        ),
                                        _CategoryQuantityButton(
                                          icon: Icons.add_rounded,
                                          onTap: () => onAdd(p),
                                          filled: true,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      childCount: items.length,
                    ),
                  ),
                ),
              ],
            ),
        );
      },
    );
  }
}

class _CategoryQuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;

  const _CategoryQuantityButton({
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 34,
      child: IconButton(
        onPressed: onTap,
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          backgroundColor: filled ? primaryColor : const Color(0xFFEAF0F8),
          foregroundColor: filled ? Colors.white : primaryColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        icon: Icon(icon, size: 19),
      ),
    );
  }
}

// PRODUCT CARD

class ProductCard extends StatelessWidget {
  final Product product;
  final int quantity;
  final VoidCallback onAdd, onDecrease;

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
                  productName(product.name),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Text(
                  'Rs. ${product.price.toStringAsFixed(0)}',
                  style: const TextStyle(color: primaryColor),
                ),
                if (quantity > 0)
                  Text(
                    '${tr('Selected', 'منتخب')}: $quantity',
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

// CART PAGE

class CartPage extends StatelessWidget {
  final Map<Product, int> cart;
  final double total;
  final Function(Product) onAdd, onDecrease;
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
      appBar: AppBar(title: Text(tr('My Cart', 'میرا کارٹ'))),
      body: cart.isEmpty
          ? Center(
              child: Text(
                tr('Your cart is empty', 'آپ کا کارٹ خالی ہے'),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: cart.entries
                        .map(
                          (e) => ProductCard(
                            product: e.key,
                            quantity: e.value,
                            onAdd: () => onAdd(e.key),
                            onDecrease: () => onDecrease(e.key),
                          ),
                        )
                        .toList(),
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
                          Text(tr('Total Amount', 'کل رقم')),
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
                          child: Text(
                            tr('Proceed to Checkout', 'چیک آؤٹ کریں'),
                          ),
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

// CHECKOUT PAGE

class CheckoutPage extends StatefulWidget {
  final Future<void> Function(String, String, String, String, String) onSubmit;

  const CheckoutPage({super.key, required this.onSubmit});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();

  String deliveryType = 'Shop Pickup';
  String paymentMethod = 'Cash at Shop';
  bool submitting = false;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (name.text.trim().isEmpty ||
        phone.text.trim().isEmpty ||
        (deliveryType == 'Home Delivery' && address.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('Please complete all fields', 'تمام خانے پُر کریں')),
        ),
      );
      return;
    }

    setState(() => submitting = true);

    await widget.onSubmit(
      name.text.trim(),
      phone.text.trim(),
      address.text.trim(),
      deliveryType,
      paymentMethod,
    );

    if (mounted) setState(() => submitting = false);

    if (mounted && Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('Checkout', 'چیک آؤٹ'))),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              tr('Customer Information', 'کسٹمر کی معلومات'),
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: name,
              decoration: InputDecoration(
                labelText: tr('Full Name', 'پورا نام'),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: tr('Phone Number', 'فون نمبر'),
              ),
            ),
            const SizedBox(height: 15),
            Text(tr('Delivery Option', 'ڈیلیوری کا طریقہ'), style: const TextStyle(fontWeight: FontWeight.bold)),
            DropdownButtonFormField<String>(
              value: deliveryType,
              decoration: InputDecoration(labelText: tr('Choose pickup or delivery', 'پک اپ یا ڈیلیوری منتخب کریں')),
              items: [
                DropdownMenuItem(value: 'Shop Pickup', child: Text(tr('Shop Pickup', 'دکان سے وصول کریں'))),
                DropdownMenuItem(value: 'Home Delivery', child: Text(tr('Home Delivery', 'گھر پر ڈیلیوری'))),
              ],
              onChanged: (value) { if (value != null) setState(() => deliveryType = value); },
            ),
            const SizedBox(height: 15),
            if (deliveryType == 'Home Delivery') ...[
              TextField(
                controller: address,
                maxLines: 3,
                decoration: InputDecoration(labelText: tr('Full Delivery Address', 'مکمل ڈیلیوری پتہ')),
              ),
              const SizedBox(height: 15),
            ],
            Text(tr('Payment Method', 'ادائیگی کا طریقہ'), style: const TextStyle(fontWeight: FontWeight.bold)),
            DropdownButtonFormField<String>(
              value: paymentMethod,
              decoration: InputDecoration(labelText: tr('Choose payment method', 'ادائیگی منتخب کریں')),
              items: [
                DropdownMenuItem(value: 'Cash on Delivery', child: Text(tr('Cash on Delivery', 'ڈیلیوری پر نقد'))),
                DropdownMenuItem(value: 'Cash at Shop', child: Text(tr('Cash at Shop', 'دکان پر نقد'))),
                DropdownMenuItem(value: 'Easypaisa', child: const Text('Easypaisa')),
                DropdownMenuItem(value: 'JazzCash', child: const Text('JazzCash')),
                DropdownMenuItem(value: 'Bank Transfer', child: Text(tr('Bank Transfer', 'بینک ٹرانسفر'))),
              ],
              onChanged: (value) { if (value != null) setState(() => paymentMethod = value); },
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: submitting ? null : submit,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: submitting
                    ? const CircularProgressIndicator()
                    : Text(tr('Place Order', 'آرڈر جمع کریں')),
              ),
            ),
          ],
        ),
      );
}

// REPAIR PAGE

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
    if ([name, phone, model, issue]
        .any((c) => c.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('Please fill all fields', 'تمام خانے پُر کریں')),
        ),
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
        SnackBar(
          content: Text(
            tr('Repair booking submitted!', 'مرمت کی بکنگ جمع ہوگئی!'),
          ),
        ),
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
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(tr('Mobile Repair Booking', 'موبائل مرمت کی بکنگ')),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(
                labelText: tr('Customer Name', 'کسٹمر کا نام'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: tr('Phone Number', 'فون نمبر'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: model,
              decoration: InputDecoration(
                labelText: tr('Mobile Model', 'موبائل ماڈل'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: issue,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: tr('Describe Mobile Problem', 'موبائل کا مسئلہ بتائیں'),
              ),
            ),
            const SizedBox(height: 15),
            Text(tr('Service Type', 'سروس کی قسم')),
            DropdownButton<String>(
              value: serviceType,
              isExpanded: true,
              items: [
                DropdownMenuItem(
                  value: 'At Shop',
                  child: Text(tr('At Shop', 'دکان پر')),
                ),
                DropdownMenuItem(
                  value: 'Home Delivery',
                  child: Text(tr('Home Delivery', 'گھر پر ڈیلیوری')),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => serviceType = v);
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: submitting ? null : submitRepair,
              child: submitting
                  ? const CircularProgressIndicator()
                  : Text(tr('Submit Repair Booking', 'مرمت کی بکنگ جمع کریں')),
            ),
          ],
        ),
      );
}

// PUBG UC PAGE

class UCPage extends StatefulWidget {
  const UCPage({super.key});

  @override
  State<UCPage> createState() => _UCPageState();
}

class _UCPageState extends State<UCPage> {
  final playerId = TextEditingController();
  final playerName = TextEditingController();
  final phone = TextEditingController();

  final picker = ImagePicker();

  String selectedPackage = '60 UC';
  File? selectedImage;
  bool submitting = false;

  final packages = [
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
      final image = await picker.pickImage(
        source: source,
        imageQuality: 60,
        maxWidth: 900,
        maxHeight: 900,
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
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: primaryColor),
              title: Text(tr('Camera', 'کیمرہ')),
              onTap: () {
                Navigator.pop(context);
                pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: primaryColor),
              title: Text(tr('Gallery', 'گیلری')),
              onTap: () {
                Navigator.pop(context);
                pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> submitUCOrder() async {
    if (playerId.text.trim().isEmpty ||
        playerName.text.trim().isEmpty ||
        phone.text.trim().isEmpty ||
        selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Please complete all fields and attach a picture',
              'تمام خانے پُر کریں اور تصویر لگائیں',
            ),
          ),
        ),
      );
      return;
    }

    setState(() => submitting = true);

    try {
      final priceDoc = await FirebaseFirestore.instance
          .collection('settings')
          .doc('pubg_uc_prices')
          .get();
      final savedPrices = priceDoc.data()?['prices'];
      final price = savedPrices is Map && savedPrices[selectedPackage] is num
          ? (savedPrices[selectedPackage] as num).toDouble()
          : (defaultUCPrices[selectedPackage] ?? 0);

      final orderRef =
          FirebaseDatabase.instance.ref().child('pubg_uc_orders').push();

      // Store a compressed image directly in Realtime Database.
      // This UC upload does not use Firebase Storage.
      final imageBytes = await selectedImage!.readAsBytes();
      if (imageBytes.length > 700 * 1024) {
        throw Exception('Image is too large. Please choose a smaller picture.');
      }
      final imageBase64 = base64Encode(imageBytes);

      await orderRef.set({
        'playerId': playerId.text.trim(),
        'playerName': playerName.text.trim(),
        'phone': phone.text.trim(),
        'package': selectedPackage,
        'price': price,
        'currency': 'PKR',
        'imageBase64': imageBase64,
        'imageMimeType': 'image/jpeg',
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
        SnackBar(
          content: Text(
            tr(
              'PUBG UC order submitted successfully!',
              'پب جی یو سی آرڈر جمع ہوگیا!',
            ),
          ),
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
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('PUBG UC Order', 'پب جی یو سی آرڈر'))),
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
              tr('PUBG UC Top Up', 'پب جی یو سی ٹاپ اپ'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: playerId,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: tr('PUBG Player ID', 'پب جی پلیئر آئی ڈی'),
                prefixIcon: const Icon(Icons.numbers),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: playerName,
              decoration: InputDecoration(
                labelText: tr('Player Name', 'پلیئر کا نام'),
                prefixIcon: const Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: tr('Mobile Number', 'موبائل نمبر'),
                prefixIcon: const Icon(Icons.phone),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              tr('Select UC Package', 'یو سی پیکج منتخب کریں'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('settings')
                  .doc('pubg_uc_prices')
                  .snapshots(),
              builder: (context, priceSnapshot) {
                final saved = priceSnapshot.data?.data()?['prices'];
                final prices = saved is Map ? Map<String, dynamic>.from(saved) : <String, dynamic>{};
                double priceFor(String package) =>
                    (prices[package] as num?)?.toDouble() ?? (defaultUCPrices[package] ?? 0);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      value: selectedPackage,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.shopping_bag),
                      ),
                      items: packages.map((p) => DropdownMenuItem(
                        value: p,
                        child: Text('$p  •  Rs. ${priceFor(p).toStringAsFixed(0)}'),
                      )).toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => selectedPackage = v);
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${tr('Package price', 'پیکج کی قیمت')}: Rs. ${priceFor(selectedPackage).toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: primaryColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            Text(
              tr(
                'Attach Payment / Order Picture',
                'ادائیگی / آرڈر کی تصویر لگائیں',
              ),
              style: const TextStyle(fontWeight: FontWeight.bold),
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
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.add_a_photo,
                            color: primaryColor,
                            size: 40,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tr(
                              'Choose Camera or Gallery',
                              'کیمرہ یا گیلری منتخب کریں',
                            ),
                          ),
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
                      : Text(tr('Submit UC Order', 'یو سی آرڈر جمع کریں')),
                ),
              ),
            ),
          ],
        ),
      );
}

// ORDERS PAGE

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: Text(tr('My Orders', 'میرے آرڈرز'))),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: userId)
            .orderBy('createdAt', descending: true)
            .limit(50)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                tr('Unable to load orders', 'آرڈرز لوڈ نہیں ہو سکے'),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(tr('No orders found', 'کوئی آرڈر نہیں ملا')),
            );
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
                    '${tr('Phone', 'فون')}: ${data['phone'] ?? ''}\n'
                    '${tr('Status', 'حیثیت')}: ${data['status'] ?? 'Pending'}',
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

// IN-APP CUSTOMER SUPPORT CHAT

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    return SupportChatPage(
      chatId: user.uid,
      isAdmin: false,
      customerEmail: user.email ?? 'Customer',
    );
  }
}

class SupportChatPage extends StatefulWidget {
  final String chatId;
  final bool isAdmin;
  final String customerEmail;

  const SupportChatPage({
    super.key,
    required this.chatId,
    required this.isAdmin,
    required this.customerEmail,
  });

  @override
  State<SupportChatPage> createState() => _SupportChatPageState();
}

class _SupportChatPageState extends State<SupportChatPage> {
  final messageController = TextEditingController();
  final scrollController = ScrollController();
  bool sending = false;

  CollectionReference<Map<String, dynamic>> get messagesRef =>
      FirebaseFirestore.instance
          .collection('support_chats')
          .doc(widget.chatId)
          .collection('messages');

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty || sending) return;

    setState(() => sending = true);
    try {
      final user = FirebaseAuth.instance.currentUser!;
      final chatRef = FirebaseFirestore.instance
          .collection('support_chats')
          .doc(widget.chatId);

      await chatRef.set({
        'userId': widget.chatId,
        'email': widget.customerEmail,
        'lastMessage': text,
        'lastMessageAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await messagesRef.add({
        'text': text,
        'senderId': user.uid,
        'senderRole': widget.isAdmin ? 'admin' : 'customer',
        'createdAt': FieldValue.serverTimestamp(),
      });

      messageController.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Message send failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isAdmin
            ? widget.customerEmail
            : tr('Customer Support Chat', 'کسٹمر سپورٹ چیٹ')),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: messagesRef.orderBy('createdAt').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text(tr(
                    'Chat unavailable. Check Firestore rules.',
                    'چیٹ دستیاب نہیں۔ فائر اسٹور رولز چیک کریں۔',
                  )));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return Center(child: Text(tr(
                    'Send us a message. Our team will reply here.',
                    'ہمیں پیغام بھیجیں، ہماری ٹیم یہیں جواب دے گی۔',
                  )));
                }
                return ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(14),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data();
                    final mine = widget.isAdmin
                        ? data['senderRole'] == 'admin'
                        : data['senderRole'] == 'customer';
                    return Align(
                      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.78,
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: mine ? primaryColor : const Color(0xFFE8EEF7),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          (data['text'] ?? '').toString(),
                          style: TextStyle(
                            color: mine ? Colors.white : const Color(0xFF172033),
                            fontSize: 15,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              color: cardColor,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => sendMessage(),
                      decoration: InputDecoration(
                        hintText: tr('Type your message...', 'اپنا پیغام لکھیں...'),
                        filled: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: sending ? null : sendMessage,
                    icon: sending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                    style: IconButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: bgColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
), '');
          batch.set(db.collection('products').doc(id), {
            'name': p.name,
            'category': p.category,
            'price': p.price,
            'description': '',
            'imageUrls': [p.imageUrl],
            'imageUrl': p.imageUrl,
            'available': true,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Default catalog setup failed: $e');
    }
  }

  Future<String?> uploadOne(ImageSource source, String folder) async {
    final file = await ImagePicker().pickImage(source: source, imageQuality: 82, maxWidth: 1600);
    if (file == null) return null;
    final ref = storage.ref().child('catalog/$folder/${DateTime.now().microsecondsSinceEpoch}_${file.name}');
    await ref.putFile(File(file.path));
    return ref.getDownloadURL();
  }

  Future<List<String>> uploadMany(List<String> old) async {
    final files = await ImagePicker().pickMultiImage(imageQuality: 82, maxWidth: 1600);
    final result = <String>[...old];
    for (final file in files) {
      final ref = storage.ref().child('catalog/products/${DateTime.now().microsecondsSinceEpoch}_${file.name}');
      await ref.putFile(File(file.path));
      result.add(await ref.getDownloadURL());
    }
    return result;
  }

  Future<void> categoryDialog([QueryDocumentSnapshot<Map<String, dynamic>>? doc]) async {
    final name = TextEditingController(text: doc?.data()['name']?.toString() ?? '');
    var image = doc?.data()['imageUrl']?.toString() ?? '';
    await showDialog<void>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setD) => AlertDialog(
      title: Text(doc == null ? tr('Add category', 'نئی کیٹیگری') : tr('Edit category', 'کیٹیگری تبدیل کریں')),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: InputDecoration(labelText: tr('Category name', 'کیٹیگری کا نام'))),
        if (image.isNotEmpty) Padding(padding: const EdgeInsets.all(8), child: Image.network(image, height: 90)),
        OutlinedButton.icon(onPressed: () async { try { final u = await uploadOne(ImageSource.gallery, 'categories'); if (u != null) setD(() => image = u); } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: $e'))); } }, icon: const Icon(Icons.image), label: Text(tr('Choose category picture', 'کیٹیگری کی تصویر منتخب کریں'))),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Cancel', 'منسوخ'))),
        ElevatedButton(onPressed: () async {
          if (name.text.trim().isEmpty) return;
          try { await db.collection('categories').doc(doc?.id).set({'name': name.text.trim(), 'imageUrl': image, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true)); if (ctx.mounted) Navigator.pop(ctx); }
          catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e'))); }
        }, child: Text(tr('Save', 'محفوظ کریں'))),
      ],
    )));
    name.dispose();
  }

  Future<void> productDialog([QueryDocumentSnapshot<Map<String, dynamic>>? doc]) async {
    final d = doc?.data() ?? <String, dynamic>{};
    final name = TextEditingController(text: d['name']?.toString() ?? '');
    final price = TextEditingController(text: d['price']?.toString() ?? '');
    final description = TextEditingController(text: d['description']?.toString() ?? '');
    final categoryDocs = await db.collection('categories').get();
    final names = categoryDocs.docs.map((e) => e.data()['name']?.toString() ?? '').where((e) => e.isNotEmpty).toList();
    var category = d['category']?.toString() ?? (names.isEmpty ? '' : names.first);
    var images = List<String>.from(d['imageUrls'] ?? (d['imageUrl'] == null || d['imageUrl'] == '' ? <String>[] : [d['imageUrl']]));
    var available = d['available'] as bool? ?? true;
    if (!mounted) return;
    await showDialog<void>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setD) => AlertDialog(
      title: Text(doc == null ? tr('Add product', 'نئی پروڈکٹ') : tr('Edit product', 'پروڈکٹ تبدیل کریں')),
      content: SizedBox(width: 420, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: InputDecoration(labelText: tr('Product name', 'پروڈکٹ کا نام'))),
        TextField(controller: price, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: tr('Price (PKR)', 'قیمت (روپے)'))),
        if (names.isNotEmpty) DropdownButtonFormField<String>(value: names.contains(category) ? category : names.first, decoration: InputDecoration(labelText: tr('Category', 'کیٹیگری')), items: names.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setD(() => category = v ?? category)),
        TextField(controller: description, maxLines: 2, decoration: InputDecoration(labelText: tr('Description', 'تفصیل'))),
        SwitchListTile(value: available, title: Text(tr('Available / in stock', 'دستیاب ہے')), onChanged: (v) => setD(() => available = v)),
        if (images.isNotEmpty) SizedBox(height: 90, child: ListView(scrollDirection: Axis.horizontal, children: images.map((u) => Padding(padding: const EdgeInsets.all(4), child: Stack(children: [Image.network(u, height: 80, width: 80, fit: BoxFit.cover), Positioned(right: 0, child: IconButton(onPressed: () => setD(() => images.remove(u)), icon: const Icon(Icons.cancel, color: Colors.red))) ]))).toList())),
        OutlinedButton.icon(onPressed: () async { try { final v = await uploadMany(images); setD(() => images = v); } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: $e'))); } }, icon: const Icon(Icons.add_photo_alternate), label: Text(tr('Add multiple pictures', 'متعدد تصاویر شامل کریں'))),
      ]))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Cancel', 'منسوخ'))),
        ElevatedButton(onPressed: () async {
          final p = double.tryParse(price.text.trim());
          if (name.text.trim().isEmpty || p == null || p < 0 || category.isEmpty) return;
          try {
            await db.collection('products').doc(doc?.id).set({'name': name.text.trim(), 'price': p, 'category': category, 'description': description.text.trim(), 'imageUrls': images, 'imageUrl': images.isEmpty ? '' : images.first, 'available': available, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
            if (ctx.mounted) Navigator.pop(ctx);
          } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e'))); }
        }, child: Text(tr('Save product', 'پروڈکٹ محفوظ کریں'))),
      ],
    )));
    name.dispose(); price.dispose(); description.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(12), children: [
    Row(children: [Expanded(child: Text(tr('Categories', 'کیٹیگریز'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))), ElevatedButton.icon(onPressed: () => categoryDialog(), icon: const Icon(Icons.add), label: Text(tr('Add', 'شامل کریں')))]),
    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(stream: db.collection('categories').orderBy('name').snapshots(), builder: (context, snap) {
      if (snap.hasError) return Text(tr('Could not load categories. Check Firestore rules.', 'کیٹیگریز لوڈ نہیں ہو سکیں۔'));
      final docs = snap.data?.docs ?? [];
      return Column(children: docs.map((doc) => Card(color: cardColor, child: ListTile(
        leading: (doc.data()['imageUrl'] ?? '').toString().isEmpty ? const CircleAvatar(child: Icon(Icons.category)) : CircleAvatar(backgroundImage: NetworkImage(doc.data()['imageUrl'])),
        title: Text(doc.data()['name']?.toString() ?? ''),
        trailing: Wrap(children: [
          IconButton(onPressed: () => categoryDialog(doc), icon: const Icon(Icons.edit_outlined)),
          IconButton(onPressed: () => db.collection('categories').doc(doc.id).delete(), icon: const Icon(Icons.delete_outline, color: Colors.red)),
        ]),
      ))).toList());
    }),
    const Divider(height: 28),
    Row(children: [Expanded(child: Text(tr('Products', 'پروڈکٹس'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))), ElevatedButton.icon(onPressed: () => productDialog(), icon: const Icon(Icons.add), label: Text(tr('Add product', 'پروڈکٹ شامل کریں')))]),
    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(stream: db.collection('products').orderBy('name').snapshots(), builder: (context, snap) {
      if (snap.hasError) return Text(tr('Could not load products. Check Firestore rules.', 'پروڈکٹس لوڈ نہیں ہو سکیں۔'));
      final docs = snap.data?.docs ?? [];
      return Column(children: docs.map((doc) {
        final x = doc.data(); final img = (x['imageUrl'] ?? '').toString();
        return Card(color: cardColor, child: ListTile(
          leading: img.isEmpty ? const CircleAvatar(child: Icon(Icons.inventory_2)) : CircleAvatar(backgroundImage: NetworkImage(img)),
          title: Text(x['name']?.toString() ?? ''),
          subtitle: Text('Rs. ${x['price'] ?? 0} • ${x['category'] ?? ''} • ${(x['available'] ?? true) ? tr('Available', 'دستیاب') : tr('Out of stock', 'اسٹاک ختم')}'),
          trailing: Wrap(children: [
            IconButton(onPressed: () => productDialog(doc), icon: const Icon(Icons.edit_outlined)),
            IconButton(onPressed: () => db.collection('products').doc(doc.id).delete(), icon: const Icon(Icons.delete_outline, color: Colors.red)),
          ]),
        ));
      }).toList());
    }),
  ]);
}


class AdminRecordsTab extends StatelessWidget {
  final String collection;
  final bool repair;
  const AdminRecordsTab({super.key, required this.collection, required this.repair});

  Future<void> updateStatus(String id, String status) {
    return FirebaseFirestore.instance.collection(collection).doc(id).update({'status': status});
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection(collection).orderBy('createdAt', descending: true).limit(100).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text(tr('Unable to load records. Check Firestore rules.', 'ریکارڈ لوڈ نہیں ہو سکا۔ فائر اسٹور رولز چیک کریں۔')));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(child: Text(repair ? tr('No repair bookings yet', 'ابھی کوئی مرمت بکنگ نہیں') : tr('No shop orders yet', 'ابھی کوئی آرڈر نہیں')));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data();
            final status = (data['status'] ?? 'Pending').toString();
            final title = repair ? (data['name'] ?? 'Customer').toString() : (data['customerName'] ?? 'Customer').toString();
            final details = repair
                ? '${data['phone'] ?? ''} • ${data['mobileModel'] ?? ''}\n${data['issue'] ?? ''}\n${data['serviceType'] ?? ''}'
                : '${data['phone'] ?? ''} • Rs. ${data['total'] ?? 0}\n${data['deliveryType'] ?? 'Not specified'} • ${data['paymentMethod'] ?? 'Not specified'}\n${data['address'] ?? ''}';
            return Card(
              color: cardColor,
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                      PopupMenuButton<String>(
                        initialValue: status,
                        onSelected: (value) async {
                          try {
                            await updateStatus(doc.id, value);
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Status update failed: $e')));
                            }
                          }
                        },
                        itemBuilder: (_) => ['Pending', 'Confirmed', 'Processing', 'Ready', 'Completed', 'Cancelled']
                            .map((v) => PopupMenuItem(value: v, child: Text(v))).toList(),
                        child: Chip(label: Text(status), backgroundColor: primaryColor.withOpacity(0.15)),
                      ),
                    ]),
                    const SizedBox(height: 6),
                    Text(details, style: const TextStyle(color: mutedColor)),
                    if (!repair && data['items'] is List)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text((data['items'] as List).map((item) => '${item['product']} x${item['quantity']}').join(', ')),
                      ),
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


class UCPricesAdminTab extends StatelessWidget {
  const UCPricesAdminTab({super.key});

  Future<void> editPrice(BuildContext context, String package, double currentPrice) async {
    final controller = TextEditingController(text: currentPrice.toStringAsFixed(0));
    final newPrice = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${tr('Set price for', 'قیمت مقرر کریں')}: $package'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: tr('Price in PKR', 'قیمت پاکستانی روپے میں'),
            prefixText: 'Rs. ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(tr('Cancel', 'منسوخ')),
          ),
          ElevatedButton(
            onPressed: () {
              final value = double.tryParse(controller.text.trim());
              if (value == null || value < 0) return;
              Navigator.pop(dialogContext, value);
            },
            child: Text(tr('Save', 'محفوظ کریں')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (newPrice == null) return;

    try {
      final ref = FirebaseFirestore.instance.collection('settings').doc('pubg_uc_prices');
      final snapshot = await ref.get();
      final data = snapshot.data() ?? <String, dynamic>{};
      final prices = Map<String, dynamic>.from(data['prices'] ?? {});
      prices[package] = newPrice;
      await ref.set({'prices': prices}, SetOptions(merge: true));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('UC price updated', 'یو سی قیمت اپ ڈیٹ ہوگئی'))),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Price update failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseFirestore.instance.collection('settings').doc('pubg_uc_prices');
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: ref.snapshots(),
      builder: (context, snapshot) {
        final saved = snapshot.data?.data()?['prices'];
        final prices = saved is Map ? Map<String, dynamic>.from(saved) : <String, dynamic>{};
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              tr('Manage PUBG UC package prices', 'پب جی یو سی پیکج کی قیمتیں تبدیل کریں'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(tr('Changes appear automatically in the customer UC tab.', 'تبدیلیاں کسٹمر کے یو سی ٹیب میں خود نظر آئیں گی۔')),
            const SizedBox(height: 12),
            ...defaultUCPrices.entries.map((entry) {
              final price = (prices[entry.key] as num?)?.toDouble() ?? entry.value;
              return Card(
                color: cardColor,
                child: ListTile(
                  title: Text(entry.key),
                  subtitle: Text('Rs. ${price.toStringAsFixed(0)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit, color: primaryColor),
                    onPressed: () => editPrice(context, entry.key, price),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

// CUSTOMER MAIN SCREEN

// CUSTOMER MAIN SCREEN

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedTab = 0;
  final Map<Product, int> cart = {};

  int get cartCount => cart.values.fold(0, (a, b) => a + b);

  double get cartTotal =>
      cart.entries.fold(0, (sum, e) => sum + e.key.price * e.value);

  void addProduct(Product p) =>
      setState(() => cart[p] = (cart[p] ?? 0) + 1);

  void decreaseProduct(Product p) => setState(() {
        if (cart.containsKey(p)) {
          if (cart[p]! > 1) {
            cart[p] = cart[p]! - 1;
          } else {
            cart.remove(p);
          }
        }
      });

  Future<void> placeOrder(
    String name,
    String phone,
    String address,
    String deliveryType,
    String paymentMethod,
  ) async {
    if (cart.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;

    final items = cart.entries.map((e) => {
          'product': e.key.name,
          'category': e.key.category,
          'price': e.key.price,
          'quantity': e.value,
        }).toList();

    try {
      await FirebaseFirestore.instance.collection('orders').add({
        'customerName': name,
        'phone': phone,
        'address': address,
        'deliveryType': deliveryType,
        'paymentMethod': paymentMethod,
        'email': user?.email ?? '',
        'userId': user?.uid ?? '',
        'items': items,
        'total': cartTotal,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() {
        cart.clear();
        selectedTab = 0;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Order submitted successfully!',
              'آرڈر کامیابی سے جمع ہوگیا',
            ),
          ),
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
        onCheckout: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CheckoutPage(onSubmit: placeOrder),
          ),
        ),
      ),
      const OrdersPage(),
      const RepairPage(),
      const UCPage(),
      const SupportPage(),
    ];

    final labels = [
      tr('Home', 'ہوم'),
      tr('Cart', 'کارٹ'),
      tr('Orders', 'آرڈرز'),
      tr('Repair', 'مرمت'),
      tr('PUBG UC', 'پب جی یو سی'),
      tr('Support', 'سپورٹ'),
    ];

    final icons = [
      Icons.home_outlined,
      Icons.shopping_cart_outlined,
      Icons.receipt_long_outlined,
      Icons.build_circle_outlined,
      Icons.sports_esports_outlined,
      Icons.support_agent,
    ];

    return Scaffold(
      body: IndexedStack(index: selectedTab, children: pages),
      bottomNavigationBar: NavigationBar(
        backgroundColor: cardColor,
        indicatorColor: primaryColor.withOpacity(0.2),
        selectedIndex: selectedTab,
        onDestinationSelected: (i) => setState(() => selectedTab = i),
        destinations: List.generate(
          6,
          (i) => NavigationDestination(
            icon: i == 1
                ? Badge(
                    isLabelVisible: cartCount > 0,
                    label: Text('$cartCount'),
                    child: Icon(icons[i]),
                  )
                : Icon(icons[i]),
            label: labels[i],
          ),
        ),
      ),
    );
  }
}


class AdminSupportChatsTab extends StatelessWidget {
  const AdminSupportChatsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('support_chats')
          .orderBy('lastMessageAt', descending: true)
          .limit(100)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text(tr(
            'Unable to load chats. Check Firestore rules.',
            'چیٹس لوڈ نہیں ہو سکیں۔ فائر اسٹور رولز چیک کریں۔',
          )));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(child: Text(tr(
            'No customer messages yet',
            'ابھی کوئی کسٹمر پیغام نہیں آیا',
          )));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data();
            final email = (data['email'] ?? 'Customer').toString();
            final lastMessage = (data['lastMessage'] ?? '').toString();
            return Card(
              color: cardColor,
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: primaryColor,
                  child: Icon(Icons.person, color: bgColor),
                ),
                title: Text(email),
                subtitle: Text(lastMessage, maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: const Icon(Icons.chevron_right, color: primaryColor),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SupportChatPage(
                      chatId: doc.id,
                      isAdmin: true,
                      customerEmail: email,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// HOME PAGE

class HomePage extends StatelessWidget {
  final Map<Product, int> cart;
  final Function(Product) onAdd, onDecrease;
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
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final liveProducts = docs.isEmpty
            ? products
            : docs.where((doc) => doc.data()['available'] != false).map((doc) {
                final d = doc.data();
                final images = d['imageUrls'];
                final imageUrl = (d['imageUrl'] ?? (images is List && images.isNotEmpty ? images.first : '')).toString();
                return Product(
                  (d['name'] ?? '').toString(),
                  (d['category'] ?? '').toString(),
                  (d['price'] as num?)?.toDouble() ?? 0,
                  imageUrl,
                );
              }).where((p) => p.name.isNotEmpty && p.category.isNotEmpty).toList();
        final visibleProducts = liveProducts;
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
                      const Icon(Icons.location_on, color: primaryColor),
                      const Text('Quetta'),
                      const LanguageButton(),
                      IconButton(
                        tooltip: tr('Logout', 'لاگ آؤٹ'),
                        onPressed: () => FirebaseAuth.instance.signOut(),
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
                        colors: [Color(0xFF087F70), cardColor],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Welcome!', 'خوش آمدید!'),
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tr(
                            'Mobile Repairing & Accessories',
                            'موبائل مرمت اور لوازمات',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tr(
                            'Quality Service at Your Doorstep',
                            'بہترین سروس آپ کی دہلیز پر',
                          ),
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    tr('Categories', 'اقسام'),
                    style: const TextStyle(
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
                      itemBuilder: (context, i) => GestureDetector(
                        onTap: () => onCategoryTap(categories[i]),
                        child: Center(
                          child: Text(
                            urduMode.value
                                ? categoryUrdu[categories[i]]!
                                : categories[i],
                            style: const TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    tr('Featured Accessories', 'نمایاں لوازمات'),
                    style: const TextStyle(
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
                (context, i) {
                  final p = visibleProducts[i];
                  final q = cart[p] ?? 0;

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
                            onTap: () => onCategoryTap(p.category),
                            child: SizedBox(
                              width: double.infinity,
                              child: Image.network(
                                p.imageUrl,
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
                            productName(p.name),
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
                            'Rs. ${p.price.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () => onDecrease(p),
                              icon: const Icon(
                                Icons.remove_circle_outline,
                                size: 21,
                              ),
                            ),
                            Text(
                              '$q',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () => onAdd(p),
                              icon: const Icon(
                                Icons.add_circle,
                                color: primaryColor,
                                size: 21,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
                childCount: visibleProducts.length,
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
          const SliverToBoxAdapter(child: SizedBox(height: 25)),
        ],
      ),
    );
      },
    );
  }
}

// CATEGORY PAGE

class CategoryPage extends StatelessWidget {
  final String category;
  final Map<Product, int> cart;
  final Function(Product) onAdd, onDecrease;

  const CategoryPage({
    super.key,
    required this.category,
    required this.cart,
    required this.onAdd,
    required this.onDecrease,
  });

  IconData get categoryIcon {
    switch (category) {
      case 'Chargers': return Icons.battery_charging_full_rounded;
      case 'Handsfree': return Icons.headphones_rounded;
      case 'USB Cables': return Icons.usb_rounded;
      case 'Mobile Covers': return Icons.phone_iphone_rounded;
      case 'Screen Protectors': return Icons.phone_android_rounded;
      case 'Power Banks': return Icons.battery_5_bar_rounded;
      case 'Bluetooth Speakers': return Icons.speaker_rounded;
      case 'Computer Accessories': return Icons.computer_rounded;
      case 'Electric': return Icons.lightbulb_outline_rounded;
      case 'MP3': return Icons.music_note_rounded;
      case 'Modem / Router': return Icons.router_rounded;
      default: return Icons.widgets_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final sourceProducts = docs.isEmpty
            ? products
            : docs.where((doc) => doc.data()['available'] != false).map((doc) {
                final d = doc.data();
                final images = d['imageUrls'];
                final imageUrl = (d['imageUrl'] ?? (images is List && images.isNotEmpty ? images.first : '')).toString();
                return Product(
                  (d['name'] ?? '').toString(),
                  (d['category'] ?? '').toString(),
                  (d['price'] as num?)?.toDouble() ?? 0,
                  imageUrl,
                );
              }).where((p) => p.name.isNotEmpty && p.category.isNotEmpty).toList();
        final items = sourceProducts.where((p) => p.category == category).toList();
        final title = urduMode.value ? (categoryUrdu[category] ?? category) : category;
        final selectedCount = items.fold<int>(0, (sum, p) => sum + (cart[p] ?? 0));

        return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Center(
              child: Badge(
                isLabelVisible: selectedCount > 0,
                label: Text('$selectedCount'),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
          ),
        ],
      ),
      body: items.isEmpty
          ? Center(
              child: Text(tr('No products available', 'کوئی پروڈکٹ دستیاب نہیں')),
            )
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF063B8F), Color(0xFF1674E8), Color(0xFF5AA7FF)],
                          begin: AlignmentDirectional.topStart,
                          end: AlignmentDirectional.bottomEnd,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: 58,
                            width: 58,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(categoryIcon, color: Colors.white, size: 32),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  urduMode.value
                                      ? '${items.length} پروڈکٹس دستیاب ہیں'
                                      : '${items.length} products available',
                                  style: TextStyle(color: Colors.white.withOpacity(0.9)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.68,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final p = items[index];
                        final quantity = cart[p] ?? 0;
                        return Container(
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFE5EBF3)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.035),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                                  child: Container(
                                    color: const Color(0xFFF8FAFF),
                                    padding: const EdgeInsets.all(8),
                                    child: Image.network(
                                    p.imageUrl,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => Container(
                                      color: bgColor,
                                      child: const Icon(Icons.image_not_supported_outlined, size: 38, color: mutedColor),
                                    ),
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      productName(p.name),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      'Rs. ${p.price.toStringAsFixed(0)}',
                                      style: const TextStyle(color: primaryColor, fontSize: 15, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 7),
                                    Row(
                                      children: [
                                        _CategoryQuantityButton(
                                          icon: Icons.remove_rounded,
                                          onTap: quantity > 0 ? () => onDecrease(p) : null,
                                        ),
                                        Expanded(
                                          child: Center(
                                            child: Text(
                                              '$quantity',
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                            ),
                                          ),
                                        ),
                                        _CategoryQuantityButton(
                                          icon: Icons.add_rounded,
                                          onTap: () => onAdd(p),
                                          filled: true,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      childCount: items.length,
                    ),
                  ),
                ),
              ],
            ),
        );
      },
    );
  }
}

class _CategoryQuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;

  const _CategoryQuantityButton({
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 34,
      child: IconButton(
        onPressed: onTap,
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          backgroundColor: filled ? primaryColor : const Color(0xFFEAF0F8),
          foregroundColor: filled ? Colors.white : primaryColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        icon: Icon(icon, size: 19),
      ),
    );
  }
}

// PRODUCT CARD

class ProductCard extends StatelessWidget {
  final Product product;
  final int quantity;
  final VoidCallback onAdd, onDecrease;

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
                  productName(product.name),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Text(
                  'Rs. ${product.price.toStringAsFixed(0)}',
                  style: const TextStyle(color: primaryColor),
                ),
                if (quantity > 0)
                  Text(
                    '${tr('Selected', 'منتخب')}: $quantity',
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

// CART PAGE

class CartPage extends StatelessWidget {
  final Map<Product, int> cart;
  final double total;
  final Function(Product) onAdd, onDecrease;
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
      appBar: AppBar(title: Text(tr('My Cart', 'میرا کارٹ'))),
      body: cart.isEmpty
          ? Center(
              child: Text(
                tr('Your cart is empty', 'آپ کا کارٹ خالی ہے'),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: cart.entries
                        .map(
                          (e) => ProductCard(
                            product: e.key,
                            quantity: e.value,
                            onAdd: () => onAdd(e.key),
                            onDecrease: () => onDecrease(e.key),
                          ),
                        )
                        .toList(),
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
                          Text(tr('Total Amount', 'کل رقم')),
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
                          child: Text(
                            tr('Proceed to Checkout', 'چیک آؤٹ کریں'),
                          ),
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

// CHECKOUT PAGE

class CheckoutPage extends StatefulWidget {
  final Future<void> Function(String, String, String, String, String) onSubmit;

  const CheckoutPage({super.key, required this.onSubmit});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();

  String deliveryType = 'Shop Pickup';
  String paymentMethod = 'Cash at Shop';
  bool submitting = false;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (name.text.trim().isEmpty ||
        phone.text.trim().isEmpty ||
        (deliveryType == 'Home Delivery' && address.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('Please complete all fields', 'تمام خانے پُر کریں')),
        ),
      );
      return;
    }

    setState(() => submitting = true);

    await widget.onSubmit(
      name.text.trim(),
      phone.text.trim(),
      address.text.trim(),
      deliveryType,
      paymentMethod,
    );

    if (mounted) setState(() => submitting = false);

    if (mounted && Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('Checkout', 'چیک آؤٹ'))),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              tr('Customer Information', 'کسٹمر کی معلومات'),
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: name,
              decoration: InputDecoration(
                labelText: tr('Full Name', 'پورا نام'),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: tr('Phone Number', 'فون نمبر'),
              ),
            ),
            const SizedBox(height: 15),
            Text(tr('Delivery Option', 'ڈیلیوری کا طریقہ'), style: const TextStyle(fontWeight: FontWeight.bold)),
            DropdownButtonFormField<String>(
              value: deliveryType,
              decoration: InputDecoration(labelText: tr('Choose pickup or delivery', 'پک اپ یا ڈیلیوری منتخب کریں')),
              items: [
                DropdownMenuItem(value: 'Shop Pickup', child: Text(tr('Shop Pickup', 'دکان سے وصول کریں'))),
                DropdownMenuItem(value: 'Home Delivery', child: Text(tr('Home Delivery', 'گھر پر ڈیلیوری'))),
              ],
              onChanged: (value) { if (value != null) setState(() => deliveryType = value); },
            ),
            const SizedBox(height: 15),
            if (deliveryType == 'Home Delivery') ...[
              TextField(
                controller: address,
                maxLines: 3,
                decoration: InputDecoration(labelText: tr('Full Delivery Address', 'مکمل ڈیلیوری پتہ')),
              ),
              const SizedBox(height: 15),
            ],
            Text(tr('Payment Method', 'ادائیگی کا طریقہ'), style: const TextStyle(fontWeight: FontWeight.bold)),
            DropdownButtonFormField<String>(
              value: paymentMethod,
              decoration: InputDecoration(labelText: tr('Choose payment method', 'ادائیگی منتخب کریں')),
              items: [
                DropdownMenuItem(value: 'Cash on Delivery', child: Text(tr('Cash on Delivery', 'ڈیلیوری پر نقد'))),
                DropdownMenuItem(value: 'Cash at Shop', child: Text(tr('Cash at Shop', 'دکان پر نقد'))),
                DropdownMenuItem(value: 'Easypaisa', child: const Text('Easypaisa')),
                DropdownMenuItem(value: 'JazzCash', child: const Text('JazzCash')),
                DropdownMenuItem(value: 'Bank Transfer', child: Text(tr('Bank Transfer', 'بینک ٹرانسفر'))),
              ],
              onChanged: (value) { if (value != null) setState(() => paymentMethod = value); },
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: submitting ? null : submit,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: submitting
                    ? const CircularProgressIndicator()
                    : Text(tr('Place Order', 'آرڈر جمع کریں')),
              ),
            ),
          ],
        ),
      );
}

// REPAIR PAGE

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
    if ([name, phone, model, issue]
        .any((c) => c.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('Please fill all fields', 'تمام خانے پُر کریں')),
        ),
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
        SnackBar(
          content: Text(
            tr('Repair booking submitted!', 'مرمت کی بکنگ جمع ہوگئی!'),
          ),
        ),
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
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(tr('Mobile Repair Booking', 'موبائل مرمت کی بکنگ')),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(
                labelText: tr('Customer Name', 'کسٹمر کا نام'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: tr('Phone Number', 'فون نمبر'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: model,
              decoration: InputDecoration(
                labelText: tr('Mobile Model', 'موبائل ماڈل'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: issue,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: tr('Describe Mobile Problem', 'موبائل کا مسئلہ بتائیں'),
              ),
            ),
            const SizedBox(height: 15),
            Text(tr('Service Type', 'سروس کی قسم')),
            DropdownButton<String>(
              value: serviceType,
              isExpanded: true,
              items: [
                DropdownMenuItem(
                  value: 'At Shop',
                  child: Text(tr('At Shop', 'دکان پر')),
                ),
                DropdownMenuItem(
                  value: 'Home Delivery',
                  child: Text(tr('Home Delivery', 'گھر پر ڈیلیوری')),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => serviceType = v);
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: submitting ? null : submitRepair,
              child: submitting
                  ? const CircularProgressIndicator()
                  : Text(tr('Submit Repair Booking', 'مرمت کی بکنگ جمع کریں')),
            ),
          ],
        ),
      );
}

// PUBG UC PAGE

class UCPage extends StatefulWidget {
  const UCPage({super.key});

  @override
  State<UCPage> createState() => _UCPageState();
}

class _UCPageState extends State<UCPage> {
  final playerId = TextEditingController();
  final playerName = TextEditingController();
  final phone = TextEditingController();

  final picker = ImagePicker();

  String selectedPackage = '60 UC';
  File? selectedImage;
  bool submitting = false;

  final packages = [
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
      final image = await picker.pickImage(
        source: source,
        imageQuality: 60,
        maxWidth: 900,
        maxHeight: 900,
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
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: primaryColor),
              title: Text(tr('Camera', 'کیمرہ')),
              onTap: () {
                Navigator.pop(context);
                pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: primaryColor),
              title: Text(tr('Gallery', 'گیلری')),
              onTap: () {
                Navigator.pop(context);
                pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> submitUCOrder() async {
    if (playerId.text.trim().isEmpty ||
        playerName.text.trim().isEmpty ||
        phone.text.trim().isEmpty ||
        selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Please complete all fields and attach a picture',
              'تمام خانے پُر کریں اور تصویر لگائیں',
            ),
          ),
        ),
      );
      return;
    }

    setState(() => submitting = true);

    try {
      final priceDoc = await FirebaseFirestore.instance
          .collection('settings')
          .doc('pubg_uc_prices')
          .get();
      final savedPrices = priceDoc.data()?['prices'];
      final price = savedPrices is Map && savedPrices[selectedPackage] is num
          ? (savedPrices[selectedPackage] as num).toDouble()
          : (defaultUCPrices[selectedPackage] ?? 0);

      final orderRef =
          FirebaseDatabase.instance.ref().child('pubg_uc_orders').push();

      // Store a compressed image directly in Realtime Database.
      // This UC upload does not use Firebase Storage.
      final imageBytes = await selectedImage!.readAsBytes();
      if (imageBytes.length > 700 * 1024) {
        throw Exception('Image is too large. Please choose a smaller picture.');
      }
      final imageBase64 = base64Encode(imageBytes);

      await orderRef.set({
        'playerId': playerId.text.trim(),
        'playerName': playerName.text.trim(),
        'phone': phone.text.trim(),
        'package': selectedPackage,
        'price': price,
        'currency': 'PKR',
        'imageBase64': imageBase64,
        'imageMimeType': 'image/jpeg',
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
        SnackBar(
          content: Text(
            tr(
              'PUBG UC order submitted successfully!',
              'پب جی یو سی آرڈر جمع ہوگیا!',
            ),
          ),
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
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('PUBG UC Order', 'پب جی یو سی آرڈر'))),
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
              tr('PUBG UC Top Up', 'پب جی یو سی ٹاپ اپ'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: playerId,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: tr('PUBG Player ID', 'پب جی پلیئر آئی ڈی'),
                prefixIcon: const Icon(Icons.numbers),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: playerName,
              decoration: InputDecoration(
                labelText: tr('Player Name', 'پلیئر کا نام'),
                prefixIcon: const Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: tr('Mobile Number', 'موبائل نمبر'),
                prefixIcon: const Icon(Icons.phone),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              tr('Select UC Package', 'یو سی پیکج منتخب کریں'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('settings')
                  .doc('pubg_uc_prices')
                  .snapshots(),
              builder: (context, priceSnapshot) {
                final saved = priceSnapshot.data?.data()?['prices'];
                final prices = saved is Map ? Map<String, dynamic>.from(saved) : <String, dynamic>{};
                double priceFor(String package) =>
                    (prices[package] as num?)?.toDouble() ?? (defaultUCPrices[package] ?? 0);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      value: selectedPackage,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.shopping_bag),
                      ),
                      items: packages.map((p) => DropdownMenuItem(
                        value: p,
                        child: Text('$p  •  Rs. ${priceFor(p).toStringAsFixed(0)}'),
                      )).toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => selectedPackage = v);
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${tr('Package price', 'پیکج کی قیمت')}: Rs. ${priceFor(selectedPackage).toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: primaryColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            Text(
              tr(
                'Attach Payment / Order Picture',
                'ادائیگی / آرڈر کی تصویر لگائیں',
              ),
              style: const TextStyle(fontWeight: FontWeight.bold),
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
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.add_a_photo,
                            color: primaryColor,
                            size: 40,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tr(
                              'Choose Camera or Gallery',
                              'کیمرہ یا گیلری منتخب کریں',
                            ),
                          ),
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
                      : Text(tr('Submit UC Order', 'یو سی آرڈر جمع کریں')),
                ),
              ),
            ),
          ],
        ),
      );
}

// ORDERS PAGE

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: Text(tr('My Orders', 'میرے آرڈرز'))),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: userId)
            .orderBy('createdAt', descending: true)
            .limit(50)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                tr('Unable to load orders', 'آرڈرز لوڈ نہیں ہو سکے'),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(tr('No orders found', 'کوئی آرڈر نہیں ملا')),
            );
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
                    '${tr('Phone', 'فون')}: ${data['phone'] ?? ''}\n'
                    '${tr('Status', 'حیثیت')}: ${data['status'] ?? 'Pending'}',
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

// IN-APP CUSTOMER SUPPORT CHAT

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    return SupportChatPage(
      chatId: user.uid,
      isAdmin: false,
      customerEmail: user.email ?? 'Customer',
    );
  }
}

class SupportChatPage extends StatefulWidget {
  final String chatId;
  final bool isAdmin;
  final String customerEmail;

  const SupportChatPage({
    super.key,
    required this.chatId,
    required this.isAdmin,
    required this.customerEmail,
  });

  @override
  State<SupportChatPage> createState() => _SupportChatPageState();
}

class _SupportChatPageState extends State<SupportChatPage> {
  final messageController = TextEditingController();
  final scrollController = ScrollController();
  bool sending = false;

  CollectionReference<Map<String, dynamic>> get messagesRef =>
      FirebaseFirestore.instance
          .collection('support_chats')
          .doc(widget.chatId)
          .collection('messages');

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty || sending) return;

    setState(() => sending = true);
    try {
      final user = FirebaseAuth.instance.currentUser!;
      final chatRef = FirebaseFirestore.instance
          .collection('support_chats')
          .doc(widget.chatId);

      await chatRef.set({
        'userId': widget.chatId,
        'email': widget.customerEmail,
        'lastMessage': text,
        'lastMessageAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await messagesRef.add({
        'text': text,
        'senderId': user.uid,
        'senderRole': widget.isAdmin ? 'admin' : 'customer',
        'createdAt': FieldValue.serverTimestamp(),
      });

      messageController.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Message send failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isAdmin
            ? widget.customerEmail
            : tr('Customer Support Chat', 'کسٹمر سپورٹ چیٹ')),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: messagesRef.orderBy('createdAt').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text(tr(
                    'Chat unavailable. Check Firestore rules.',
                    'چیٹ دستیاب نہیں۔ فائر اسٹور رولز چیک کریں۔',
                  )));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return Center(child: Text(tr(
                    'Send us a message. Our team will reply here.',
                    'ہمیں پیغام بھیجیں، ہماری ٹیم یہیں جواب دے گی۔',
                  )));
                }
                return ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(14),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data();
                    final mine = widget.isAdmin
                        ? data['senderRole'] == 'admin'
                        : data['senderRole'] == 'customer';
                    return Align(
                      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.78,
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: mine ? primaryColor : const Color(0xFFE8EEF7),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          (data['text'] ?? '').toString(),
                          style: TextStyle(
                            color: mine ? Colors.white : const Color(0xFF172033),
                            fontSize: 15,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              color: cardColor,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => sendMessage(),
                      decoration: InputDecoration(
                        hintText: tr('Type your message...', 'اپنا پیغام لکھیں...'),
                        filled: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: sending ? null : sendMessage,
                    icon: sending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                    style: IconButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: bgColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
