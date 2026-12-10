
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MobileCareApp());
}

String makeEmail(String phone) {
  String p = phone.replaceAll(RegExp(r'[^0-9]'), '');
  if (p.startsWith('0')) {
    p = '92${p.substring(1)}';
  } else if (!p.startsWith('92')) {
    p = '92$p';
  }
  return '$p@bcs-login.com';
}

class MobileCareApp extends StatelessWidget {
  const MobileCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Balochistan Customer Service',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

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
          return const HomePage();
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
  final name = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();

  bool register = false;
  bool loading = false;

  Future<void> submit() async {
    if (phone.text.trim().isEmpty ||
        password.text.isEmpty ||
        (register && name.text.trim().isEmpty)) {
      message('Please fill all required fields');
      return;
    }

    if (phone.text.replaceAll(RegExp(r'[^0-9]'), '').length < 10) {
      message('Enter a valid mobile number');
      return;
    }

    if (password.text.length < 6) {
      message('Password must be at least 6 characters');
      return;
    }

    setState(() => loading = true);

    try {
      final email = makeEmail(phone.text.trim());

      if (register) {
        final result = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
          email: email,
          password: password.text,
        );

        await FirebaseFirestore.instance
            .collection('users')
            .doc(result.user!.uid)
            .set({
          'name': name.text.trim(),
          'phone': phone.text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password.text,
        );
      }
    } on FirebaseAuthException catch (e) {
      String error = 'Something went wrong';

      if (e.code == 'email-already-in-use') {
        error = 'This number is already registered. Please login.';
      } else if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        error = 'Mobile number or password is incorrect';
      } else if (e.code == 'weak-password') {
        error = 'Please use a stronger password';
      } else if (e.code == 'network-request-failed') {
        error = 'Please check your internet connection';
      }

      message(error);
    } catch (e) {
      message('Error: $e');
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Balochistan Customer Service'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Icon(
            Icons.phone_android,
            size: 85,
            color: Colors.blue,
          ),
          const SizedBox(height: 15),
          Text(
            register ? 'Create Account' : 'Customer Login',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 25),

          if (register) ...[
            TextField(
              controller: name,
              decoration: const InputDecoration(
                labelText: 'Customer Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
          ],

          TextField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Mobile Number',
              hintText: '03XXXXXXXXX',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 15),

          TextField(
            controller: password,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),

          FilledButton(
            onPressed: loading ? null : submit,
            child: loading
                ? const CircularProgressIndicator(
                    color: Colors.white,
                  )
                : Text(register ? 'Register' : 'Login'),
          ),

          TextButton(
            onPressed: () {
              setState(() => register = !register);
            },
            child: Text(
              register
                  ? 'Already have an account? Login'
                  : 'New customer? Create Account',
            ),
          ),

          const Text(
            'Note: Mobile number ownership is not verified without OTP.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int page = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomeContent(),
      const BookingPage(),
      const AccessoriesPage(),
      const SupportPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Balochistan Customer Service'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: pages[page],
      bottomNavigationBar: NavigationBar(
        selectedIndex: page,
        onDestinationSelected: (i) {
          setState(() => page = i);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.build),
            label: 'Repair',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_bag),
            label: 'Accessories',
          ),
          NavigationDestination(
            icon: Icon(Icons.support_agent),
            label: 'Support',
          ),
        ],
      ),
    );
  }
}

// HOME SCREEN

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  final searchController = TextEditingController();

  final List<Map<String, dynamic>> products = [
    {
      'name': 'Mobile Chargers',
      'price': 1200,
      'icon': Icons.battery_charging_full,
    },
    {
      'name': 'Charging Cables',
      'price': 400,
      'icon': Icons.usb,
    },
    {
      'name': 'Handsfree',
      'price': 700,
      'icon': Icons.headphones,
    },
    {
      'name': 'Mobile Covers',
      'price': 500,
      'icon': Icons.phone_android,
    },
    {
      'name': 'Screen Protectors',
      'price': 300,
      'icon': Icons.shield,
    },
    {
      'name': 'Power Banks',
      'price': 2500,
      'icon': Icons.battery_full,
    },
    {
      'name': 'Bluetooth Earbuds',
      'price': 1800,
      'icon': Icons.bluetooth_audio,
    },
    {
      'name': 'Mobile Holders',
      'price': 600,
      'icon': Icons.phone_iphone,
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredProducts = products.where((product) {
      return product['name']
          .toString()
          .toLowerCase()
          .contains(searchController.text.toLowerCase());
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: searchController,
            onChanged: (value) {
              setState(() {});
            },
            decoration: InputDecoration(
              hintText: 'Search accessories...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  searchController.clear();
                  setState(() {});
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        ),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Mobile Accessories',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        Expanded(
          child: filteredProducts.isEmpty
              ? const Center(
                  child: Text('No accessories found'),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: filteredProducts.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.85,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index];

                    return Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              product['icon'] as IconData,
                              size: 55,
                              color: Colors.blue,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              product['name'].toString(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Rs. ${product['price']}',
                              style: const TextStyle(
                                color: Colors.green,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// REPAIR BOOKING

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final model = TextEditingController();
  final issue = TextEditingController();

  bool loading = false;

  Future<void> submit() async {
    if (name.text.trim().isEmpty ||
        phone.text.trim().isEmpty ||
        model.text.trim().isEmpty ||
        issue.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields'),
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final user = FirebaseAuth.instance.currentUser!;

      await FirebaseFirestore.instance
          .collection('bookings')
          .add({
        'userId': user.uid,
        'name': name.text.trim(),
        'phone': phone.text.trim(),
        'model': model.text.trim(),
        'issue': issue.text.trim(),
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      name.clear();
      phone.clear();
      model.clear();
      issue.clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Your repair booking has been submitted!',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Booking failed: $e'),
          ),
        );
      }
    }

    if (mounted) {
      setState(() => loading = false);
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
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Mobile Repair Booking',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),

        TextField(
          controller: name,
          decoration: const InputDecoration(
            labelText: 'Customer Name',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 15),

        TextField(
          controller: phone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Phone Number',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 15),

        TextField(
          controller: model,
          decoration: const InputDecoration(
            labelText: 'Mobile Model',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 15),

        TextField(
          controller: issue,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Describe Mobile Problem',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 20),

        FilledButton(
          onPressed: loading ? null : submit,
          child: loading
              ? const CircularProgressIndicator(
                  color: Colors.white,
                )
              : const Text('Submit Repair Request'),
        ),
      ],
    );
  }
}

// ACCESSORIES PAGE

class AccessoriesPage extends StatelessWidget {
  const AccessoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    const List<Map<String, dynamic>> items = [
      {'name': 'Charging Cables', 'price': 400},
      {'name': 'Mobile Chargers', 'price': 1200},
      {'name': 'Earphones & Handsfree', 'price': 700},
      {'name': 'Mobile Covers', 'price': 500},
      {'name': 'Screen Protectors', 'price': 300},
      {'name': 'Power Banks', 'price': 2500},
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Mobile Accessories',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),

        ...items.map(
          (item) => Card(
            child: ListTile(
              leading: const Icon(
                Icons.shopping_bag,
                color: Colors.blue,
              ),
              title: Text(item['name'].toString()),
              subtitle: Text('Rs. ${item['price']}'),
            ),
          ),
        ),
      ],
    );
  }
}

// CUSTOMER SUPPORT

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.support_agent,
              size: 85,
              color: Colors.blue,
            ),
            SizedBox(height: 20),

            Text(
              'Customer Support',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 15),

            Text(
              'For repair booking and accessories information, contact us.',
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 20),

            SelectableText(
              'WhatsApp: 03370335444',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 10),

            Text('Location: Quetta, Balochistan'),
          ],
        ),
      ),
    );
  }
}
