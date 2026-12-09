
import 'package:flutter/material.dart';

void main() {
  runApp(const MobileCareApp());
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
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool urdu = false;
  int page = 0;

  String get home => urdu ? 'ہوم' : 'Home';
  String get repair => urdu ? 'موبائل مرمت' : 'Repair';
  String get shop => urdu ? 'لوازمات' : 'Accessories';
  String get support => urdu ? 'رابطہ' : 'Support';

  @override
  Widget build(BuildContext context) {
    final pages = [
      homePage(),
      const BookingPage(),
      const AccessoriesPage(),
      const SupportPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(urdu
            ? 'بلوچستان کسٹمر سروس'
            : 'Balochistan Customer Service'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: () => setState(() => urdu = !urdu),
            child: Text(
              urdu ? 'English' : 'اردو',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: pages[page],
      bottomNavigationBar: NavigationBar(
        selectedIndex: page,
        onDestinationSelected: (i) => setState(() => page = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home),
            label: home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.build),
            label: repair,
          ),
          NavigationDestination(
            icon: const Icon(Icons.shopping_bag),
            label: shop,
          ),
          NavigationDestination(
            icon: const Icon(Icons.support_agent),
            label: support,
          ),
        ],
      ),
    );
  }

  Widget homePage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Icon(Icons.phone_android, size: 85, color: Colors.blue),
        const SizedBox(height: 15),
        Text(
          urdu ? 'خوش آمدید!' : 'Welcome!',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          urdu
              ? 'موبائل مرمت اور بہترین لوازمات، کوئٹہ میں'
              : 'Mobile repairing and quality accessories in Quetta.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 17),
        ),
        const SizedBox(height: 30),
        serviceCard(
          Icons.build,
          urdu ? 'موبائل مرمت بک کریں' : 'Book Mobile Repair',
          () => setState(() => page = 1),
        ),
        serviceCard(
          Icons.shopping_bag,
          urdu ? 'موبائل لوازمات' : 'Mobile Accessories',
          () => setState(() => page = 2),
        ),
        serviceCard(
          Icons.chat,
          urdu ? 'کسٹمر سپورٹ' : 'Customer Support',
          () => setState(() => page = 3),
        ),
        const SizedBox(height: 20),
        const Center(
          child: Text(
            'Quetta, Balochistan\nWhatsApp: 03370335444',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget serviceCard(IconData icon, String title, VoidCallback action) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Colors.blue, size: 32),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: action,
      ),
    );
  }
}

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
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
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
          onPressed: () {
            if (name.text.trim().isEmpty ||
                phone.text.trim().isEmpty ||
                issue.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please fill required fields'),
                ),
              );
              return;
            }

            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Booking Details'),
                content: Text(
                  'Name: ${name.text}\n'
                  'Phone: ${phone.text}\n'
                  'Model: ${model.text}\n'
                  'Problem: ${issue.text}\n\n'
                  'Please contact our shop on 03370335444.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
          },
          child: const Text('Submit Repair Request'),
        ),
      ],
    );
  }
}

class AccessoriesPage extends StatelessWidget {
  const AccessoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      ['Charging Cables', Icons.cable],
      ['Mobile Chargers', Icons.electrical_services],
      ['Earphones & Handsfree', Icons.headphones],
      ['Mobile Covers', Icons.phone_android],
      ['Screen Protectors', Icons.phonelink],
      ['Power Banks', Icons.battery_charging_full],
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Mobile Accessories',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        ...items.map(
          (item) => Card(
            child: ListTile(
              leading: Icon(item[1] as IconData, color: Colors.blue),
              title: Text(item[0] as String),
              subtitle: const Text('Contact shop for price and availability'),
            ),
          ),
        ),
      ],
    );
  }
}

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.support_agent, size: 85, color: Colors.blue),
            const SizedBox(height: 20),
            const Text(
              'Customer Support',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            const Text(
              'For repair booking and accessories information, contact us.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            const SelectableText(
              'WhatsApp: 03370335444',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text('Location: Quetta, Balochistan'),
          ],
        ),
      ),
    );
  }
}
