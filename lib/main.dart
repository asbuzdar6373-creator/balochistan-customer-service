
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

const Color appGreen = Color(0xFF075E54);
const String shopWhatsApp = '923370335444';

void main() {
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
        colorSchemeSeed: appGreen,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7FAF9),
      ),
      home: const StartupPage(),
    );
  }
}

// ================= STARTUP AND FIREBASE =================

class StartupPage extends StatefulWidget {
  const StartupPage({super.key});

  @override
  State<StartupPage> createState() => _StartupPageState();
}

class _StartupPageState extends State<StartupPage> {
  bool loading = true;
  bool ready = false;
  String error = '';

  @override
  void initState() {
    super.initState();
    startFirebase();
  }

  Future<void> startFirebase() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      ready = false;
      error = '';
    });

    try {
      await Firebase.initializeApp().timeout(
        const Duration(seconds: 20),
        onTimeout: () {
          throw TimeoutException(
            'Firebase initialization timeout. Internet check karein.',
          );
        },
      );

      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInAnonymously().timeout(
          const Duration(seconds: 15),
          onTimeout: () {
            throw TimeoutException(
              'Firebase login timeout. Dobara koshish karein.',
            );
          },
        );
      }

      if (!mounted) return;

      setState(() {
        ready = true;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        loading = false;
        ready = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (ready) {
      return const MainPage();
    }

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.smartphone,
                size: 75,
                color: appGreen,
              ),
              const SizedBox(height: 15),
              const Text(
                'Balochistan Customer Service',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 25),
              if (loading) ...[
                const CircularProgressIndicator(
                  color: appGreen,
                ),
                const SizedBox(height: 15),
                const Text('Connecting to server...'),
              ],
              if (!loading && error.isNotEmpty) ...[
                const Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 45,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Connection failed!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  error,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: startFirebase,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                ),
              ],
            ],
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
      HomeTab(
        urdu: urdu,
        onRepair: () => setState(() => selectedTab = 1),
        onUc: () => setState(() => selectedTab = 2),
        onOrders: () => setState(() => selectedTab = 3),
      ),
      RepairTab(urdu: urdu),
      UcTab(urdu: urdu),
      OrdersTab(urdu: urdu),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr(
            'Balochistan Customer Service',
            'بلوچستان کسٹمر سروس',
          ),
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
          NavigationDestination(
            icon: const Icon(Icons.sports_esports_outlined),
            label: 'UC',
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            label: tr('My Orders', 'میرے آرڈرز'),
          ),
        ],
      ),
    );
  }
}

// ================= HOME AND ACCESSORIES =================

class HomeTab extends StatefulWidget {
  final bool urdu;
  final VoidCallback onRepair;
  final VoidCallback onUc;
  final VoidCallback onOrders;

  const HomeTab({
    super.key,
    required this.urdu,
    required this.onRepair,
    required this.onUc,
    required this.onOrders,
  });

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final search = TextEditingController();
  final Map<int, int> quantities = {};
  bool sending = false;

  String tr(String en, String ur) => widget.urdu ? ur : en;

  final products = const [
    {
      'id': 1,
      'name': 'Fast Charger',
      'urdu': 'فاسٹ چارجر',
      'price': 1200,
      'image':
          'https://images.unsplash.com/photo-1583863788434-e58a36330cf0?w=500'
    },
    {
      'id': 2,
      'name': 'Handsfree',
      'urdu': 'ہینڈز فری',
      'price': 650,
      'image':
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500'
    },
    {
      'id': 3,
      'name': 'USB Cable',
      'urdu': 'یو ایس بی کیبل',
      'price': 350,
      'image':
          'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=500'
    },
    {
      'id': 4,
      'name': 'Mobile Cover',
      'urdu': 'موبائل کور',
      'price': 500,
      'image':
          'https://images.unsplash.com/photo-1601593346740-925612772716?w=500'
    },
    {
      'id': 5,
      'name': 'Screen Protector',
      'urdu': 'اسکرین پروٹیکٹر',
      'price': 300,
      'image':
          'https://images.unsplash.com/photo-1512499617640-c74ae3a79d37?w=500'
    },
    {
      'id': 6,
      'name': 'Power Bank',
      'urdu': 'پاور بینک',
      'price': 2500,
      'image':
          'https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5?w=500'
    },
  ];

  int get total => products.fold(
        0,
        (sum, p) =>
            sum + ((p['price'] as int) * (quantities[p['id']] ?? 0)),
      );

  int get count => quantities.values.fold(0, (a, b) => a + b);

  Future<void> checkout() async {
    final selected = products
        .where((p) => (quantities[p['id']] ?? 0) > 0)
        .toList();

    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Please select products first',
              'پہلے پروڈکٹ منتخب کریں',
            ),
          ),
        ),
      );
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
              Text('${tr('Total', 'کل رقم')}: Rs. $total'),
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

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Please fill all details',
              'تمام معلومات درج کریں',
            ),
          ),
        ),
      );
      return;
    }

    setState(() => sending = true);

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      await FirebaseFirestore.instance.collection('bookings').add({
        'uid': uid,
        'type': 'accessory',
        'customerName': name.text.trim(),
        'phone': phone.text.trim(),
        'address': address.text.trim(),
        'items': selected.map((p) {
          return {
            'productId': p['id'],
            'productName': p['name'],
            'quantity': quantities[p['id']],
            'unitPrice': p['price'],
            'subtotal':
                (p['price'] as int) * (quantities[p['id']] ?? 0),
          };
        }).toList(),
        'total': total,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() => quantities.clear());

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Order submitted successfully',
              'آپ کا آرڈر جمع ہو گیا ہے',
            ),
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      name.dispose();
      phone.dispose();
      address.dispose();

      if (mounted) {
        setState(() => sending = false);
      }
    }
  }

  Future<void> openWhatsApp() async {
    final uri = Uri.parse(
      'https://wa.me/$shopWhatsApp?text=${Uri.encodeComponent('Assalam-o-Alaikum, I need help.')}',
    );

    try {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('WhatsApp error: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = products.where((p) {
      return ('${p['name']} ${p['urdu']}')
          .toLowerCase()
          .contains(search.text.toLowerCase());
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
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
              Text(
                tr(
                  'Mobile repair, accessories and UC orders in Quetta.',
                  'کوئٹہ میں موبائل مرمت، لوازمات اور UC آرڈرز',
                ),
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _HomeAction(
          icon: Icons.build_circle_outlined,
          title: tr('Mobile Repair', 'موبائل مرمت'),
          subtitle: tr(
            'Book repair and upload phone picture',
            'مرمت بک کریں اور تصویر لگائیں',
          ),
          onTap: widget.onRepair,
        ),
        _HomeAction(
          icon: Icons.sports_esports_outlined,
          title: tr('UC Order', 'UC آرڈر'),
          subtitle: tr(
            'Enter player ID and payment proof',
            'Player ID اور ادائیگی کی تصویر',
          ),
          onTap: widget.onUc,
        ),
        _HomeAction(
          icon: Icons.receipt_long_outlined,
          title: tr('My Orders', 'میرے آرڈرز'),
          subtitle: tr(
            'Check your order status',
            'اپنے آرڈر کا اسٹیٹس دیکھیں',
          ),
          onTap: widget.onOrders,
        ),
        const SizedBox(height: 12),
        Text(
          tr('Accessories', 'موبائل لوازمات'),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: tr(
              'Search accessories',
              'لوازمات تلاش کریں',
            ),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        ...filtered.map((p) {
          final id = p['id'] as int;
          final q = quantities[id] ?? 0;

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      p['image'] as String,
                      width: 76,
                      height: 76,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return const SizedBox(
                          width: 76,
                          height: 76,
                          child: Icon(
                            Icons.phone_android,
                            size: 38,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(
                            p['name'] as String,
                            p['urdu'] as String,
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text('Rs. ${p['price']}'),
                        Row(
                          children: [
                            IconButton(
                              onPressed: q > 0
                                  ? () {
                                      setState(() {
                                        quantities[id] = q - 1;
                                      });
                                    }
                                  : null,
                              icon: const Icon(
                                Icons.remove_circle_outline,
                              ),
                            ),
                            Text('$q'),
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  quantities[id] = q + 1;
                                });
                              },
                              icon: const Icon(
                                Icons.add_circle_outline,
                              ),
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
        }),
        Card(
          child: ListTile(
            title: Text(
              '${tr('Cart items', 'کارٹ میں اشیاء')}: $count',
            ),
            subtitle: Text(
              '${tr('Total', 'کل رقم')}: Rs. $total',
            ),
            trailing: ElevatedButton(
              onPressed: sending ? null : checkout,
              child: Text(
                sending
                    ? tr('Sending...', 'جمع ہو رہا ہے')
                    : tr('Checkout', 'آرڈر کریں'),
              ),
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.chat,
              color: appGreen,
            ),
            title: Text(
              tr('Contact Support', 'کسٹمر سپورٹ'),
            ),
            subtitle: const Text('WhatsApp: 0337 0335444'),
            onTap: openWhatsApp,
          ),
        ),
        Center(
          child: Text(
            tr('Quetta, Balochistan', 'کوئٹہ، بلوچستان'),
          ),
        ),
      ],
    );
  }
}

// ================= HOME ACTION BUTTON =================

class _HomeAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _HomeAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 7,
        ),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE0F2F1),
          child: Icon(icon, color: appGreen),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }
}

// ================= REPAIR BOOKING =================

class RepairTab extends StatefulWidget {
  final bool urdu;

  const RepairTab({
    super.key,
    required this.urdu,
  });

  @override
  State<RepairTab> createState() => _RepairTabState();
}

class _RepairTabState extends State<RepairTab> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final model = TextEditingController();
  final issue = TextEditingController();
  final picker = ImagePicker();

  XFile? photo;
  bool delivery = false;
  bool sending = false;

  String tr(String en, String ur) => widget.urdu ? ur : en;

  Future<void> choosePhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(
                tr(
                  'Choose from gallery',
                  'گیلری سے تصویر لیں',
                ),
              ),
              onTap: () {
                Navigator.pop(context, ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(
                tr('Take a picture', 'تصویر بنائیں'),
              ),
              onTap: () {
                Navigator.pop(context, ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    try {
      final picked = await picker.pickImage(
        source: source,
        imageQuality: 75,
        maxWidth: 1400,
      );

      if (picked != null && mounted) {
        setState(() => photo = picked);
      }
    } catch (e) {
      if (mounted) {
        _message('Picture error: $e');
      }
    }
  }

  Future<String?> uploadPhoto(
    XFile file,
    String folder,
  ) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}.jpg';

    final ref = FirebaseStorage.instance.ref(
      '$folder/$uid/$fileName',
    );

    await ref.putFile(File(file.path));
    return await ref.getDownloadURL();
  }

  Future<void> submit() async {
    if (name.text.trim().isEmpty ||
        phone.text.trim().isEmpty ||
        model.text.trim().isEmpty ||
        issue.text.trim().isEmpty) {
      _message(
        tr(
          'Please fill in all required fields.',
          'براہ کرم تمام ضروری خانے پُر کریں۔',
        ),
      );
      return;
    }

    setState(() => sending = true);

    try {
      String? photoUrl;

      if (photo != null) {
        photoUrl = await uploadPhoto(
          photo!,
          'repair_photos',
        );
      }

      await FirebaseFirestore.instance.collection('bookings').add({
        'uid': FirebaseAuth.instance.currentUser!.uid,
        'type': 'repair',
        'name': name.text.trim(),
        'phone': phone.text.trim(),
        'mobileModel': model.text.trim(),
        'issue': issue.text.trim(),
        'service': delivery
            ? 'Home pickup/delivery'
            : 'Visit shop',
        'photoUrl': photoUrl,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      _message(
        tr(
          'Repair booking submitted successfully.',
          'مرمت کی بکنگ کامیابی سے جمع ہوگئی۔',
        ),
      );

      name.clear();
      phone.clear();
      model.clear();
      issue.clear();

      setState(() {
        photo = null;
        delivery = false;
      });
    } catch (e) {
      _message(
        '${tr('Could not submit booking', 'بکنگ جمع نہیں ہو سکی')}: $e',
      );
    } finally {
      if (mounted) {
        setState(() => sending = false);
      }
    }
  }

  void _message(String value) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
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
        _field(
          model,
          tr('Mobile model *', 'موبائل ماڈل *'),
        ),
        _field(
          issue,
          tr(
            'Describe mobile problem *',
            'موبائل کا مسئلہ بتائیں *',
          ),
          lines: 4,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: delivery,
          onChanged: (value) {
            setState(() => delivery = value);
          },
          title: Text(
            tr(
              'Home pickup and delivery',
              'گھر سے پک اپ اور ڈیلیوری',
            ),
          ),
        ),
        OutlinedButton.icon(
          onPressed: choosePhoto,
          icon: const Icon(Icons.add_a_photo_outlined),
          label: Text(
            tr(
              'Add mobile picture (optional)',
              'موبائل کی تصویر لگائیں (اختیاری)',
            ),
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
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Icon(Icons.send),
          label: Text(
            sending
                ? tr('Please wait...', 'انتظار کریں...')
                : tr(
                    'Submit Repair Booking',
                    'مرمت کی بکنگ جمع کریں',
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          tr(
            'Your booking and picture will be saved in the app for the shop to review.',
            'آپ کی بکنگ اور تصویر دکان کے جائزے کے لیے ایپ میں محفوظ ہوگی۔',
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

  const UcTab({
    super.key,
    required this.urdu,
  });

  @override
  State<UcTab> createState() => _UcTabState();
}

class _UcTabState extends State<UcTab> {
  final playerId = TextEditingController();
  final playerName = TextEditingController();
  final phone = TextEditingController();
  final amount = TextEditingController();
  final picker = ImagePicker();

  XFile? receipt;
  bool sending = false;

  String tr(String en, String ur) => widget.urdu ? ur : en;

  Future<void> chooseReceipt() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(
                tr(
                  'Choose transaction picture',
                  'ٹرانزیکشن کی تصویر منتخب کریں',
                ),
              ),
              onTap: () {
                Navigator.pop(context, ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(
                tr(
                  'Take transaction picture',
                  'ٹرانزیکشن کی تصویر بنائیں',
                ),
              ),
              onTap: () {
                Navigator.pop(context, ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    try {
      final picked = await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
      );

      if (picked != null && mounted) {
        setState(() => receipt = picked);
      }
    } catch (e) {
      if (mounted) {
        _message('Picture error: $e');
      }
    }
  }

  Future<void> submit() async {
    if (playerId.text.trim().isEmpty ||
        playerName.text.trim().isEmpty ||
        phone.text.trim().isEmpty ||
        amount.text.trim().isEmpty ||
        receipt == null) {
      _message(
        tr(
          'Enter player ID, player name, phone, UC amount and upload transaction picture.',
          'Player ID، Player Name، فون نمبر، UC کی مقدار درج کریں اور ٹرانزیکشن کی تصویر لگائیں۔',
        ),
      );
      return;
    }

    setState(() => sending = true);

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}.jpg';

      final storageRef = FirebaseStorage.instance.ref(
        'uc_receipts/$uid/$fileName',
      );

      await storageRef.putFile(File(receipt!.path));
      final receiptUrl = await storageRef.getDownloadURL();

      await FirebaseFirestore.instance.collection('bookings').add({
        'uid': uid,
        'type': 'uc',
        'playerId': playerId.text.trim(),
        'playerName': playerName.text.trim(),
        'phone': phone.text.trim(),
        'ucAmount': amount.text.trim(),
        'transactionPhotoUrl': receiptUrl,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      _message(
        tr(
          'UC order submitted successfully.',
          'UC آرڈر کامیابی سے جمع ہوگیا۔',
        ),
      );

      playerId.clear();
      playerName.clear();
      phone.clear();
      amount.clear();

      setState(() => receipt = null);
    } catch (e) {
      _message(
        '${tr('Could not submit UC order', 'UC آرڈر جمع نہیں ہو سکا')}: $e',
      );
    } finally {
      if (mounted) {
        setState(() => sending = false);
      }
    }
  }

  void _message(String value) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  @override
  void dispose() {
    playerId.dispose();
    playerName.dispose();
    phone.dispose();
    amount.dispose();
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
            'Enter your player details and attach your transaction proof.',
            'اپنی پلیئر کی معلومات درج کریں اور ٹرانزیکشن کا ثبوت اپ لوڈ کریں۔',
          ),
        ),
        const SizedBox(height: 16),
        _field(
          playerId,
          tr('Player ID *', 'Player ID *'),
        ),
        _field(
          playerName,
          tr('Player Name *', 'Player Name *'),
        ),
        _field(
          phone,
          tr('Your phone number *', 'آپ کا فون نمبر *'),
          type: TextInputType.phone,
        ),
        _field(
          amount,
          tr('UC amount / package *', 'UC کی مقدار / پیکیج *'),
        ),
        OutlinedButton.icon(
          onPressed: chooseReceipt,
          icon: const Icon(Icons.upload_file),
          label: Text(
            tr(
              'Upload transaction picture *',
              'ٹرانزیکشن کی تصویر اپ لوڈ کریں *',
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
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Icon(Icons.send),
          label: Text(
            sending
                ? tr('Please wait...', 'انتظار کریں...')
                : tr(
                    'Submit UC Order',
                    'UC آرڈر جمع کریں',
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          tr(
            'Your order will be saved with Pending status until the shop checks your payment.',
            'دکان کی جانب سے ادائیگی چیک ہونے تک آپ کا آرڈر Pending رہے گا۔',
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

// ================= MY ORDERS =================

class OrdersTab extends StatelessWidget {
  final bool urdu;

  const OrdersTab({
    super.key,
    required this.urdu,
  });

  String tr(String en, String ur) => urdu ? ur : en;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Center(
        child: Text(
          tr(
            'Please reconnect to the server.',
            'براہ کرم سرور سے دوبارہ رابطہ کریں۔',
          ),
        ),
      );
    }

    final uid = user.uid;

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('bookings')
          .where('uid', isEqualTo: uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Text(
                '${tr('Error loading orders', 'آرڈرز لوڈ نہیں ہو سکے')}: ${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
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
              tr(
                'You have no orders yet.',
                'ابھی آپ کا کوئی آرڈر نہیں ہے۔',
              ),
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

            final status =
                (data['status'] ?? 'Pending').toString();

            final title = isAccessory
                ? tr(
                    'Accessories Order - Rs. ${data['total'] ?? 0}',
                    'لوازمات کا آرڈر - Rs. ${data['total'] ?? 0}',
                  )
                : isUc
                    ? '${tr('UC Order', 'UC آرڈر')} - ${data['ucAmount'] ?? ''}'
                    : '${tr('Repair', 'مرمت')} - ${data['mobileModel'] ?? ''}';

            final itemText = (data['items'] as List? ?? [])
                .map((e) {
                  return '${e['productName']} x${e['quantity']}';
                }).join(', ');

            final subtitle = isAccessory
                ? '$itemText\n${data['address'] ?? ''}'
                : isUc
                    ? 'Player: ${data['playerName'] ?? ''} (${data['playerId'] ?? ''})'
                    : (data['issue'] ?? '').toString();

            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFE0F2F1),
                  child: Icon(
                    isAccessory
                        ? Icons.shopping_bag
                        : (isUc
                            ? Icons.sports_esports
                            : Icons.build),
                    color: appGreen,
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
            );
          },
        );
      },
    );
  }
}

// ================= COMMON TEXT FIELD =================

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
        fillColor: Colors.white,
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
