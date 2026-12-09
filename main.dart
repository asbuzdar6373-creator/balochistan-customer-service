import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const BalochistanCustomerService());

class BalochistanCustomerService extends StatefulWidget {
  const BalochistanCustomerService({super.key});
  @override
  State<BalochistanCustomerService> createState() => _AppState();
}

class _AppState extends State<BalochistanCustomerService> {
  bool urdu = false;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Balochistan Customer Service',
    theme: ThemeData(colorSchemeSeed: const Color(0xFF075E54), useMaterial3: true),
    home: HomePage(urdu: urdu, onLanguage: () => setState(() => urdu = !urdu)),
  );
}

class HomePage extends StatelessWidget {
  final bool urdu;
  final VoidCallback onLanguage;
  const HomePage({super.key, required this.urdu, required this.onLanguage});

  String t(String en, String ur) => urdu ? ur : en;

  Future<void> whatsapp(BuildContext context, {String message = 'Assalam-o-Alaikum, I need mobile repair service.'}) async {
    final uri = Uri.parse('https://wa.me/923370335444?text=${Uri.encodeComponent(message)}');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open WhatsApp.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = [
      (Icons.build_circle_outlined, t('Mobile Repair', 'موبائل ریپئرنگ'), t('Book a repair', 'مرمت بک کروائیں')),
      (Icons.headphones_outlined, t('Accessories', 'موبائل ایکسیسریز'), t('Ask about products', 'اشیاء کے بارے میں پوچھیں')),
      (Icons.delivery_dining, t('Home Pickup & Delivery', 'گھر سے پک اپ اور ڈیلیوری'), t('Arrange a pickup', 'پک اپ کا انتظام کریں')),
      (Icons.chat_bubble_outline, t('Customer Support', 'کسٹمر سپورٹ'), t('Chat with our shop', 'ہماری دکان سے رابطہ کریں')),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Balochistan Customer Service', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        actions: [TextButton(onPressed: onLanguage, child: Text(urdu ? 'English' : 'اردو'))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(colors: [Color(0xFF064E3B), Color(0xFF0F766E)]),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.smartphone, color: Colors.white, size: 42),
              const SizedBox(height: 12),
              Text(t('Welcome to Balochistan Customer Service', 'بلوچستان کسٹمر سروس میں خوش آمدید'),
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(t('Mobile repairing, accessories and friendly customer support in Quetta.',
                'کوئٹہ میں موبائل مرمت، ایکسیسریز اور بہترین کسٹمر سپورٹ۔'),
                style: const TextStyle(color: Colors.white70, height: 1.4)),
              const SizedBox(height: 18),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF064E3B)),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookingPage(urdu: urdu))),
                icon: const Icon(Icons.calendar_month),
                label: Text(t('Book a Repair', 'مرمت بک کروائیں')),
              ),
            ]),
          ),
          const SizedBox(height: 22),
          Text(t('Our Services', 'ہماری سہولیات'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...services.map((s) => Card(
            elevation: 0,
            child: ListTile(
              leading: CircleAvatar(backgroundColor: const Color(0xFFE0F2F1), child: Icon(s.$1, color: const Color(0xFF075E54))),
              title: Text(s.$2, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(s.$3),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => whatsapp(context, message: '${s.$2}: ${s.$3}'),
            ),
          )),
          const SizedBox(height: 12),
          Card(
            color: const Color(0xFFE8F5E9),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('Contact our shop', 'ہماری دکان سے رابطہ کریں'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 8),
                const Text('Quetta, Balochistan'),
                const Text('WhatsApp: 0337 0335444'),
                const SizedBox(height: 12),
                SizedBox(width: double.infinity, child: FilledButton.icon(
                  onPressed: () => whatsapp(context),
                  icon: const Icon(Icons.chat),
                  label: Text(t('Chat on WhatsApp', 'واٹس ایپ پر رابطہ کریں')),
                )),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Center(child: Text(t('Your trusted mobile service shop', 'آپ کی قابلِ اعتماد موبائل سروس شاپ'),
            style: Theme.of(context).textTheme.bodySmall)),
        ],
      ),
    );
  }
}

class BookingPage extends StatefulWidget {
  final bool urdu;
  const BookingPage({super.key, required this.urdu});
  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final model = TextEditingController();
  final issue = TextEditingController();
  bool delivery = false;

  String t(String en, String ur) => widget.urdu ? ur : en;

  Future<void> submit() async {
    final message = [
      'New Repair Booking',
      'Name: ${name.text}',
      'Customer phone: ${phone.text}',
      'Mobile model: ${model.text}',
      'Issue: ${issue.text}',
      'Service: ${delivery ? "Home pickup/delivery" : "Visit shop"}',
    ].join('\n');
    final uri = Uri.parse('https://wa.me/923370335444?text=${Uri.encodeComponent(message)}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  void dispose() { name.dispose(); phone.dispose(); model.dispose(); issue.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(t('Repair Booking', 'مرمت کی بکنگ'))),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      Text(t('Enter your details', 'اپنی معلومات درج کریں'), style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 16),
      TextField(controller: name, decoration: InputDecoration(labelText: t('Your name', 'آپ کا نام'), border: const OutlineInputBorder())),
      const SizedBox(height: 12),
      TextField(controller: phone, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: t('Phone number', 'فون نمبر'), border: const OutlineInputBorder())),
      const SizedBox(height: 12),
      TextField(controller: model, decoration: InputDecoration(labelText: t('Mobile model', 'موبائل کا ماڈل'), border: const OutlineInputBorder())),
      const SizedBox(height: 12),
      TextField(controller: issue, maxLines: 4, decoration: InputDecoration(labelText: t('Describe the problem', 'موبائل کا مسئلہ بتائیں'), border: const OutlineInputBorder())),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: delivery,
        onChanged: (v) => setState(() => delivery = v),
        title: Text(t('I need home pickup/delivery', 'مجھے گھر سے پک اپ/ڈیلیوری چاہیے')),
      ),
      const SizedBox(height: 16),
      FilledButton.icon(onPressed: submit, icon: const Icon(Icons.send), label: Text(t('Send booking on WhatsApp', 'واٹس ایپ پر بکنگ بھیجیں'))),
      const SizedBox(height: 10),
      Text(t('Your booking details will be sent to the shop through WhatsApp.',
        'آپ کی بکنگ کی معلومات واٹس ایپ کے ذریعے دکان کو بھیجی جائیں گی۔'),
        style: Theme.of(context).textTheme.bodySmall),
    ]),
  );
}
