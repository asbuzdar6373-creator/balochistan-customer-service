
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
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
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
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
  int selectedIndex = 0;

  final List<Widget> screens = const [
    HomeScreen(),
    RepairScreen(),
    UCScreen(),
    ContactScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        title: const Text(
          'Balochistan Customer Service',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: screens[selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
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
            icon: Icon(Icons.gamepad),
            label: 'UC',
          ),
          NavigationDestination(
            icon: Icon(Icons.support_agent),
            label: 'Contact',
          ),
        ],
      ),
    );
  }
}

// HOME SCREEN

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.blue, Colors.indigo],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.miscellaneous_services,
                  color: Colors.white,
                  size: 65,
                ),
                SizedBox(height: 15),
                Text(
                  'Welcome!',
                  style: TextStyle(
                    fontSize: 28,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Balochistan Customer Service',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                  ),
                ),
                Text(
                  'Quetta, Balochistan',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const FeatureCard(
            icon: Icons.phone_android,
            title: 'Mobile Repair',
            subtitle: 'Book your mobile repairing service.',
          ),
          const SizedBox(height: 12),
          const FeatureCard(
            icon: Icons.gamepad,
            title: 'PUBG UC',
            subtitle: 'Submit your UC order and transaction.',
          ),
          const SizedBox(height: 12),
          const FeatureCard(
            icon: Icons.delivery_dining,
            title: 'Shop & Delivery',
            subtitle: 'Shop service and delivery available.',
          ),
        ],
      ),
    );
  }
}

class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Colors.blue, size: 35),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
      ),
    );
  }
}

// IMAGE UPLOAD WIDGET

class PicturePicker extends StatefulWidget {
  final String title;
  final ValueChanged<File?> onChanged;

  const PicturePicker({
    super.key,
    required this.title,
    required this.onChanged,
  });

  @override
  State<PicturePicker> createState() => _PicturePickerState();
}

class _PicturePickerState extends State<PicturePicker> {
  File? selectedImage;

  Future<void> pickImage() async {
    try {
      final picker = ImagePicker();

      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
        maxWidth: 1200,
      );

      if (image != null) {
        setState(() {
          selectedImage = File(image.path);
        });

        widget.onChanged(selectedImage);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Picture select nahi ho saki')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: pickImage,
          icon: const Icon(Icons.add_a_photo),
          label: const Text('Upload Picture / تصویر اپ لوڈ کریں'),
        ),
        if (selectedImage != null) ...[
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              selectedImage!,
              height: 180,
              fit: BoxFit.cover,
            ),
          ),
          TextButton.icon(
            onPressed: () {
              setState(() {
                selectedImage = null;
              });
              widget.onChanged(null);
            },
            icon: const Icon(Icons.delete, color: Colors.red),
            label: const Text('Remove Picture'),
          ),
        ],
      ],
    );
  }
}

// REPAIR SCREEN

class RepairScreen extends StatefulWidget {
  const RepairScreen({super.key});

  @override
  State<RepairScreen> createState() => _RepairScreenState();
}

class _RepairScreenState extends State<RepairScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final modelController = TextEditingController();
  final issueController = TextEditingController();

  String serviceType = 'Shop Service';
  File? repairImage;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    modelController.dispose();
    issueController.dispose();
    super.dispose();
  }

  void submitRepair() {
    if (!formKey.currentState!.validate()) return;

    final message = '''
NEW MOBILE REPAIR REQUEST

Name: ${nameController.text}
Phone: ${phoneController.text}
Mobile Model: ${modelController.text}
Problem: ${issueController.text}
Service: $serviceType

Picture selected: ${repairImage != null ? 'Yes' : 'No'}
''';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Repair details ready!'),
        action: SnackBarAction(
          label: 'WhatsApp',
          onPressed: () => openWhatsApp(message),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PageHeading(
              icon: Icons.build_circle,
              title: 'Mobile Repair',
              subtitle: 'موبائل مرمت کی درخواست',
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: nameController,
              label: 'Customer Name / نام',
              icon: Icons.person,
            ),
            AppTextField(
              controller: phoneController,
              label: 'Phone Number / فون نمبر',
              icon: Icons.phone,
              keyboardType: TextInputType.phone,
            ),
            AppTextField(
              controller: modelController,
              label: 'Mobile Model / موبائل ماڈل',
              icon: Icons.phone_android,
            ),
            AppTextField(
              controller: issueController,
              label: 'Mobile Problem / موبائل کا مسئلہ',
              icon: Icons.description,
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            const Text(
              'Select Service',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            DropdownButtonFormField<String>(
              value: serviceType,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Shop Service',
                  child: Text('Shop Service'),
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
            PicturePicker(
              title: 'Mobile Problem Picture',
              onChanged: (file) => repairImage = file,
            ),
            const SizedBox(height: 25),
            FilledButton.icon(
              onPressed: submitRepair,
              icon: const Icon(Icons.send),
              label: const Text('Submit Repair Request'),
            ),
          ],
        ),
      ),
    );
  }
}

// UC SCREEN

class UCScreen extends StatefulWidget {
  const UCScreen({super.key});

  @override
  State<UCScreen> createState() => _UCScreenState();
}

class _UCScreenState extends State<UCScreen> {
  final formKey = GlobalKey<FormState>();
  final playerIdController = TextEditingController();
  final playerNameController = TextEditingController();
  final phoneController = TextEditingController();

  String ucPackage = '60 UC';
  File? transactionImage;

  @override
  void dispose() {
    playerIdController.dispose();
    playerNameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  void submitUC() {
    if (!formKey.currentState!.validate()) return;

    final message = '''
NEW PUBG UC ORDER

Player ID: ${playerIdController.text}
Player Name: ${playerNameController.text}
Phone: ${phoneController.text}
UC Package: $ucPackage

Transaction Picture: ${transactionImage != null ? 'Selected' : 'Not selected'}
''';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('UC order details ready!'),
        action: SnackBarAction(
          label: 'WhatsApp',
          onPressed: () => openWhatsApp(message),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PageHeading(
              icon: Icons.gamepad,
              title: 'PUBG UC Order',
              subtitle: 'اپنا UC آرڈر جمع کروائیں',
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: playerIdController,
              label: 'Player ID / پلیئر آئی ڈی',
              icon: Icons.numbers,
              keyboardType: TextInputType.number,
            ),
            AppTextField(
              controller: playerNameController,
              label: 'Player Name / پلیئر نام',
              icon: Icons.person,
            ),
            AppTextField(
              controller: phoneController,
              label: 'Your Phone Number',
              icon: Icons.phone,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            const Text(
              'Select UC Package',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            DropdownButtonFormField<String>(
              value: ucPackage,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: '60 UC', child: Text('60 UC')),
                DropdownMenuItem(value: '325 UC', child: Text('325 UC')),
                DropdownMenuItem(value: '660 UC', child: Text('660 UC')),
                DropdownMenuItem(value: '1800 UC', child: Text('1800 UC')),
                DropdownMenuItem(value: '3850 UC', child: Text('3850 UC')),
                DropdownMenuItem(value: '8100 UC', child: Text('8100 UC')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => ucPackage = value);
                }
              },
            ),
            const SizedBox(height: 22),
            PicturePicker(
              title: 'Upload Transaction Picture / ادائیگی کی تصویر',
              onChanged: (file) => transactionImage = file,
            ),
            const SizedBox(height: 25),
            FilledButton.icon(
              onPressed: submitUC,
              icon: const Icon(Icons.send),
              label: const Text('Submit UC Order'),
            ),
          ],
        ),
      ),
    );
  }
}

// CONTACT SCREEN

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.support_agent,
              size: 85,
              color: Colors.blue,
            ),
            const SizedBox(height: 20),
            const Text(
              'Contact Us',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Balochistan Customer Service\nQuetta, Pakistan\n03370335444',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17),
            ),
            const SizedBox(height: 25),
            FilledButton.icon(
              onPressed: () => openWhatsApp(
                'Assalam o Alaikum, I need customer support.',
              ),
              icon: const Icon(Icons.chat),
              label: const Text('Chat on WhatsApp'),
            ),
          ],
        ),
      ),
    );
  }
}

// COMMON WIDGETS

class PageHeading extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const PageHeading({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.blue.shade800,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(icon, size: 45, color: Colors.white),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType keyboardType;
  final int maxLines;

  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }
}

// WHATSAPP FUNCTION

Future<void> openWhatsApp(String message) async {
  final uri = Uri.parse(
    'https://wa.me/923370335444?text=${Uri.encodeComponent(message)}',
  );

  try {
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!launched) {
      debugPrint('WhatsApp could not be opened');
    }
  } catch (e) {
    debugPrint('WhatsApp error: $e');
  }
}
