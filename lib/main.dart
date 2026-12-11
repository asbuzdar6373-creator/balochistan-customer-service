
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase Error: $e');
  }

  runApp(const BalochistanApp());
}

const Color bgColor = Color(0xFF0B1120);
const Color cardColor = Color(0xFF172337);
const Color primaryColor = Color(0xFF16C7A0);
const Color textColor = Colors.white;
const Color mutedColor = Color(0xFF9BAAC0);

class Product {
  final String name;
  final String category;
  final double price;
  final String image;

  Product(this.name, this.category, this.price, this.image);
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
];

final List<Product> products = [
  Product('Fast Charger', 'Chargers', 1200, '🔌'),
  Product('Original Charger', 'Chargers', 1800, '⚡'),
  Product('Type-C Charger', 'Chargers', 1500, '🔋'),
  Product('Wired Handsfree', 'Handsfree', 500, '🎧'),
  Product('Bluetooth Handsfree', 'Handsfree', 2500, '🎵'),
  Product('Gaming Handsfree', 'Handsfree', 1800, '🎮'),
  Product('Type-C Cable', 'USB Cables', 350, '🔌'),
  Product('iPhone Cable', 'USB Cables', 700, '📱'),
  Product('Fast Charging Cable', 'USB Cables', 600, '⚡'),
  Product('Silicone Cover', 'Mobile Covers', 400, '📱'),
  Product('Premium Cover', 'Mobile Covers', 800, '📲'),
  Product('Tempered Glass', 'Screen Protectors', 300, '🛡️'),
  Product('Privacy Glass', 'Screen Protectors', 600, '🛡️'),
  Product('Power Bank 10000mAh', 'Power Banks', 3500, '🔋'),
  Product('Power Bank 20000mAh', 'Power Banks', 5500, '🔋'),
  Product('Bluetooth Speaker', 'Bluetooth Speakers', 2200, '🔊'),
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
      home: const MainScreen(),
    );
  }
}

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

  Future<void> placeOrder(String name, String phone, String address) async {
    final orderItems = cart.entries.map((entry) {
      return {
        'product': entry.key.name,
        'category': entry.key.category,
        'price': entry.key.price,
        'quantity': entry.value,
      };
    }).toList();

    try {
      await FirebaseFirestore.instance.collection('orders').add({
        'customerName': name,
        'phone': phone,
        'address': address,
        'items': orderItems,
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
        const SnackBar(content: Text('Order submitted successfully!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        onCategoryTap: (category) {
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
          );
        },
        onRepairTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RepairPage()),
          );
        },
        onUcTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const UCPage()),
          );
        },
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
              builder: (_) => CheckoutPage(
                onSubmit: placeOrder,
              ),
            ),
          );
        },
      ),
      const OrdersPage(),
      const SupportPage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: selectedTab,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: cardColor,
        indicatorColor: primaryColor.withValues(alpha: 0.2),
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          setState(() => selectedTab = index);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: primaryColor),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            label: 'Cart',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Orders',
          ),
          const NavigationDestination(
            icon: Icon(Icons.support_agent),
            label: 'Support',
          ),
        ],
      ),
    );
  }
}

// HOME SCREEN

class HomePage extends StatelessWidget {
  final Function(String) onCategoryTap;
  final VoidCallback onRepairTap;
  final VoidCallback onUcTap;

  const HomePage({
    super.key,
    required this.onCategoryTap,
    required this.onRepairTap,
    required this.onUcTap,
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
                  const Row(
                    children: [
                      Icon(Icons.phone_android,
                          color: primaryColor, size: 34),
                      SizedBox(width: 10),
                      Expanded(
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
                      Icon(Icons.location_on, color: primaryColor),
                      Text('Quetta'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF087F70), Color(0xFF172337)],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome!',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text('Mobile Repairing & Accessories'),
                        SizedBox(height: 8),
                        Text(
                          'Quality Service at Your Doorstep',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'categories',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: 18),
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () => onCategoryTap(categories[index]),
                          child: Center(
                            child: Text(
                              categories[index],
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
                  const SizedBox(height: 22),
                  const Text(
                    'Our Services',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ServiceCard(
                          icon: Icons.build_circle_outlined,
                          title: 'Mobile Repair',
                          onTap: onRepairTap,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ServiceCard(
                          icon: Icons.miscellaneous_services,
                          title: 'UC Service',
                          onTap: onUcTap,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'Shop Accessories',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final category = categories[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(15),
                    onTap: () => onCategoryTap(category),
                    child: Container(
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white10,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            categoryIcon(category),
                            size: 36,
                            color: primaryColor,
                          ),
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: Text(
                              category,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount: categories.length,
              ),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.25,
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

IconData categoryIcon(String category) {
  switch (category) {
    case 'Chargers':
      return Icons.electrical_services;
    case 'Handsfree':
      return Icons.headphones;
    case 'USB Cables':
      return Icons.cable;
    case 'Mobile Covers':
      return Icons.phone_android;
    case 'Screen Protectors':
      return Icons.security;
    case 'Power Banks':
      return Icons.battery_charging_full;
    case 'Bluetooth Speakers':
      return Icons.speaker;
    default:
      return Icons.devices_other;
  }
}

class ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const ServiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(icon, color: primaryColor, size: 35),
            const SizedBox(height: 10),
            Text(title, textAlign: TextAlign.center),
          ],
        ),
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
    final items =
        products.where((p) => p.category == category).toList();

    return Scaffold(
      appBar: AppBar(title: Text(category)),
      body: items.isEmpty
          ? const Center(child: Text('No products available'))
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
          Container(
            height: 65,
            width: 65,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              product.image,
              style: const TextStyle(fontSize: 32),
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
      appBar: AppBar(title: const Text('My Cart')),
      body: cart.isEmpty
          ? const Center(child: Text('Your cart is empty'))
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
                          const Text('Total Amount'),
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
                          child: const Text('Proceed to Checkout'),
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
  final Function(String, String, String) onSubmit;

  const CheckoutPage({super.key, required this.onSubmit});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Customer Information',
              style: TextStyle(fontSize: 20)),
          const SizedBox(height: 20),
          TextField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Full Name'),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone Number'),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: address,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Delivery Address'),
          ),
          const SizedBox(height: 25),
          ElevatedButton(
            onPressed: () {
              if (name.text.trim().isEmpty ||
                  phone.text.trim().isEmpty ||
                  address.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please complete all fields'),
                  ),
                );
                return;
              }
              widget.onSubmit(
                name.text.trim(),
                phone.text.trim(),
                address.text.trim(),
              );
              Navigator.pop(context);
            },
            child: const Padding(
              padding: EdgeInsets.all(14),
              child: Text('Place Order'),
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

  Future<void> submitRepair() async {
    if (name.text.isEmpty ||
        phone.text.isEmpty ||
        model.text.isEmpty ||
        issue.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('repair_bookings').add({
        'name': name.text.trim(),
        'phone': phone.text.trim(),
        'mobileModel': model.text.trim(),
        'issue': issue.text.trim(),
        'serviceType': serviceType,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Repair booking submitted!')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booking failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mobile Repair Booking')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Customer Name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone Number'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: model,
            decoration: const InputDecoration(labelText: 'Mobile Model'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: issue,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Describe Mobile Problem',
            ),
          ),
          const SizedBox(height: 15),
          const Text('Service Type'),
          DropdownButton<String>(
            value: serviceType,
            isExpanded: true,
            items: const [
              DropdownMenuItem(value: 'At Shop', child: Text('At Shop')),
              DropdownMenuItem(
                value: 'Home Delivery',
                child: Text('Home Delivery'),
              ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => serviceType = value);
            },
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: submitRepair,
            child: const Text('Submit Repair Booking'),
          ),
        ],
      ),
    );
  }
}

// UC SERVICE

class UCPage extends StatefulWidget {
  const UCPage({super.key});

  @override
  State<UCPage> createState() => _UCPageState();
}

class _UCPageState extends State<UCPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final details = TextEditingController();

  Future<void> submit() async {
    if (name.text.isEmpty ||
        phone.text.isEmpty ||
        details.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('uc_requests').add({
        'name': name.text.trim(),
        'phone': phone.text.trim(),
        'details': details.text.trim(),
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request submitted successfully')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Request failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('UC Service')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: phone,
            decoration: const InputDecoration(labelText: 'Phone Number'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: details,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Enter Your Request',
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: submit,
            child: const Text('Submit Request'),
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
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .orderBy('createdAt', descending: true)
            .limit(50)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load orders'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No orders found'));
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
    final uri = Uri.parse(
      'https://wa.me/92337035444',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Customer Support')),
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
              const Text(
                'How can we help you?',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Contact our support team for assistance.',
                textAlign: TextAlign.center,
                style: TextStyle(color: mutedColor),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: openWhatsApp,
                  icon: const Icon(Icons.chat),
                  label: const Text('Chat on WhatsApp'),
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
