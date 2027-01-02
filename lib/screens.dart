import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const ink = Color(0xFF542846);
const pink = Color(0xFFC65B8B);
const pale = Color(0xFFFCE8F0);

bool get hasSupabase => Supabase.instance.isInitialized;

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final phone = TextEditingController();

  bool usePhone = false;
  bool busy = false;
  String message = '';

  Future<void> submit({required bool signup}) async {
    if (usePhone) {
      setState(() {
        message = 'تسجيل الموبايل قيد التجهيز. استخدمي البريد الإلكتروني حاليًا.';
      });
      return;
    }

    final emailValue = email.text.trim();
    final passwordValue = password.text;

    if (emailValue.isEmpty || passwordValue.isEmpty) {
      setState(() {
        message = 'من فضلك أدخلي البريد الإلكتروني وكلمة المرور.';
      });
      return;
    }

    if (passwordValue.length < 6) {
      setState(() {
        message = 'كلمة المرور يجب ألا تقل عن 6 أحرف.';
      });
      return;
    }

    if (!hasSupabase) {
      setState(() {
        message = 'الاتصال بقاعدة البيانات غير جاهز. راجعي إعدادات التطبيق.';
      });
      return;
    }

    setState(() {
      busy = true;
      message = '';
    });

    try {
      if (signup) {
        final response = await Supabase.instance.client.auth.signUp(
          email: emailValue,
          password: passwordValue,
        );

        if (!mounted) return;

        if (response.session == null) {
          setState(() {
            message =
                'تم إنشاء الحساب. راجعي بريدك الإلكتروني واضغطي رابط التأكيد.';
          });
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const MainShell(),
            ),
          );
        }
      } else {
        await Supabase.instance.client.auth.signInWithPassword(
          email: emailValue,
          password: passwordValue,
        );

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const MainShell(),
          ),
        );
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        message = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        message = 'حدث خطأ أثناء الاتصال. تأكدي من الإنترنت وحاولي مرة أخرى.';
      });
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    phone.dispose();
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.favorite, color: pink, size: 58),
                const SizedBox(height: 8),
                const Text(
                  'Mama Care',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: ink,
                  ),
                ),
                const Text(
                  'ماما كير • رعاية الأم والمرأة في كل مرحلة',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: false,
                      label: Text('البريد الإلكتروني'),
                      icon: Icon(Icons.email_outlined),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text('رقم الموبايل'),
                      icon: Icon(Icons.phone_android),
                    ),
                  ],
                  selected: {usePhone},
                  onSelectionChanged: (v) {
                    setState(() {
                      usePhone = v.first;
                      message = '';
                    });
                  },
                ),
                const SizedBox(height: 18),
                if (usePhone)
                  TextField(
                    controller: phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'رقم الموبايل مع مفتاح الدولة',
                      border: OutlineInputBorder(),
                    ),
                  ),
                if (!usePhone)
                  TextField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'البريد الإلكتروني',
                      border: OutlineInputBorder(),
                    ),
                  ),
                const SizedBox(height: 12),
                TextField(
                  controller: password,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'كلمة المرور',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: busy ? null : () => submit(signup: false),
                  style: FilledButton.styleFrom(
                    backgroundColor: pink,
                    padding: const EdgeInsets.all(16),
                  ),
                  child: busy
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('تسجيل الدخول'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: busy ? null : () => submit(signup: true),
                  child: const Text('إنشاء حساب جديد'),
                ),
                if (message.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: pale,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                const Text(
                  'المعلومات داخل التطبيق للتوعية ولا تغني عن تقييم الطبيب أو خدمات الطوارئ.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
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

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  final pages = const [
    HomeScreen(),
    PregnancyScreen(),
    LibraryScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        body: pages[index],
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (v) => setState(() => index = v),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.child_friendly_outlined),
              label: 'رحلة الحمل',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              label: 'الموسوعة',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'حسابي',
            ),
          ],
        ),
      );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Mama Care ♥')),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF7C7D9), Color(0xFFEAD7F0)],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Text(
                'أهلاً بكِ في Mama Care\nمساحة آمنة لمتابعة صحتك ورحلتك نحو الأمومة.',
                style: TextStyle(fontSize: 20, color: ink),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'ابدئي من هنا',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: ink,
              ),
            ),
            const FeatureTile(
              icon: Icons.calendar_month,
              title: 'حساب موعد الولادة',
              subtitle: 'احسبي الموعد المتوقع',
            ),
            const FeatureTile(
              icon: Icons.pregnant_woman,
              title: 'تطور الحمل',
              subtitle: 'أسبوعاً بأسبوع',
            ),
            const FeatureTile(
              icon: Icons.health_and_safety,
              title: 'صحة المرأة',
              subtitle: 'معلومات موثوقة',
            ),
            const FeatureTile(
              icon: Icons.medical_information,
              title: 'المواعيد والمتابعة',
              subtitle: 'سجلي ملاحظاتك',
            ),
          ],
        ),
      );
}

class FeatureTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const FeatureTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: Icon(icon, color: pink),
          title: Text(title),
          subtitle: Text(subtitle),
        ),
      );
}

class PregnancyScreen extends StatefulWidget {
  const PregnancyScreen({super.key});

  @override
  State<PregnancyScreen> createState() => _PregnancyScreenState();
}

class _PregnancyScreenState extends State<PregnancyScreen> {
  DateTime? lmp;
  DateTime? due;

  Future<void> chooseDate() async {
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDate: DateTime.now().subtract(
        const Duration(days: 60),
      ),
    );

    if (d != null) {
      setState(() {
        lmp = d;
        due = d.add(const Duration(days: 280));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final days = lmp == null ? 0 : DateTime.now().difference(lmp!).inDays;
    final week = (days ~/ 7).clamp(0, 42);
    final day = days < 0 ? 0 : days % 7;

    return Scaffold(
      appBar: AppBar(title: const Text('رحلة الحمل')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const Icon(
                    Icons.pregnant_woman,
                    color: pink,
                    size: 48,
                  ),
                  const Text('تابعي حملك خطوة بخطوة'),
                  FilledButton(
                    onPressed: chooseDate,
                    child: const Text(
                      'أدخلي تاريخ أول يوم من آخر دورة',
                    ),
                  ),
                  if (lmp != null) ...[
                    Text('عمر الحمل: $week أسبوع و$day يوم'),
                    Text(
                      'موعد الولادة المتوقع: ${due!.day}/${due!.month}/${due!.year}',
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  static const topics = [
    'أعراض الحمل الشائعة',
    'علامات الخطر أثناء الحمل',
    'التغذية أثناء الحمل',
    'الولادة والقيصرية',
    'الدورة الشهرية',
    'تكيس المبايض والخصوبة',
    'ما بعد الولادة والرضاعة',
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('الموسوعة الطبية')),
        body: ListView(
          children: topics
              .map(
                (topic) => ListTile(
                  leading: const Icon(Icons.favorite, color: pink),
                  title: Text(topic),
                ),
              )
              .toList(),
        ),
      );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('حسابي')),
        body: ListView(
          children: const [
            ListTile(
              leading: Icon(Icons.person),
              title: Text('ملفك الشخصي'),
            ),
            ListTile(
              leading: Icon(Icons.notifications_outlined),
              title: Text('التنبيهات'),
            ),
            ListTile(
              leading: Icon(Icons.privacy_tip_outlined),
              title: Text('الخصوصية وحماية البيانات'),
            ),
            ListTile(
              leading: Icon(Icons.support_agent),
              title: Text('الدعم والمساعدة'),
            ),
          ],
        ),
      );
}

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('لوحة إدارة Mama Care')),
        body: const Center(
          child: Text('لوحة إدارة Mama Care'),
        ),
      );
}
