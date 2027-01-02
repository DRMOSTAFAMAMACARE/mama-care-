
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
    if (busy) return;

    FocusScope.of(context).unfocus();

    setState(() {
      busy = true;
      message = 'تم الضغط على الزر. جاري الاتصال...';
    });

    try {
      if (!hasSupabase) {
        throw Exception('Supabase غير مهيأ داخل التطبيق. راجع إعدادات البناء.');
      }

      if (password.text.length < 6) {
        throw Exception('كلمة المرور يجب أن تكون 6 أحرف على الأقل.');
      }

      final auth = Supabase.instance.client.auth;

      if (usePhone) {
        if (phone.text.trim().isEmpty) {
          throw Exception('أدخل رقم الموبايل مع مفتاح الدولة.');
        }

        if (signup) {
          await auth.signUp(
            phone: phone.text.trim(),
            password: password.text,
          );
          if (mounted) {
            setState(() => message =
                'تم إرسال طلب إنشاء الحساب. تحقق من إعدادات التحقق.');
          }
        } else {
          await auth.signInWithPassword(
            phone: phone.text.trim(),
            password: password.text,
          );
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const MainShell()),
            );
          }
        }
      } else {
        if (email.text.trim().isEmpty) {
          throw Exception('أدخل البريد الإلكتروني.');
        }

        if (signup) {
          await auth.signUp(
            email: email.text.trim(),
            password: password.text,
          );
          if (mounted) {
            setState(() =>
                message = 'تم إرسال طلب إنشاء الحساب. تحقق من بريدك الإلكتروني.');
          }
        } else {
          await auth.signInWithPassword(
            email: email.text.trim(),
            password: password.text,
          );
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const MainShell()),
            );
          }
        }
      }
    } on AuthException catch (e) {
      if (mounted) {
        setState(() => message = 'خطأ من Supabase:\n${e.message}');
      }
    } catch (e) {
      if (mounted) {
        setState(() => message = 'تفاصيل الخطأ:\n$e');
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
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
                  style: TextStyle(color: Colors.brown),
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

                const SizedBox(height: 18),

                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: pink,
                    padding: const EdgeInsets.all(16),
                  ),
                  onPressed: busy
                      ? null
                      : () => submit(signup: false),
                  child: Text(
                    busy ? 'جاري التنفيذ...' : 'تسجيل الدخول',
                  ),
                ),

                const SizedBox(height: 10),

                OutlinedButton(
                  onPressed: busy
                      ? null
                      : () => submit(signup: true),
                  child: const Text('إنشاء حساب جديد'),
                ),

                if (message.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: pale,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SelectableText(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w500,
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
        appBar: AppBar(
          title: const Text('Mama Care ♥'),
        ),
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
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أهلاً بكِ في Mama Care',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: ink,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'مساحة آمنة لمتابعة صحتك ورحلتك نحو الأمومة.',
                    style: TextStyle(color: ink),
                  ),
                ],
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
            const SizedBox(height: 10),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: const [
                FeatureTile(
                  icon: Icons.calendar_month,
                  title: 'حساب موعد الولادة',
                  subtitle: 'احسبي الموعد المتوقع',
                ),
                FeatureTile(
                  icon: Icons.pregnant_woman,
                  title: 'تطور الحمل',
                  subtitle: 'أسبوعاً بأسبوع',
                ),
                FeatureTile(
                  icon: Icons.health_and_safety,
                  title: 'صحة المرأة',
                  subtitle: 'معلومات موثوقة',
                ),
                FeatureTile(
                  icon: Icons.medical_information,
                  title: 'المواعيد والمتابعة',
                  subtitle: 'سجلي ملاحظاتك',
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Card(
              child: ListTile(
                leading: Icon(Icons.warning_amber, color: pink),
                title: Text('متى أطلب المساعدة؟'),
                subtitle: Text(
                  'الأعراض الشديدة أو الطارئة تحتاج تقييماً طبياً عاجلاً.',
                ),
              ),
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
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: pink, size: 30),
              const SizedBox(height: 7),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: ink,
                ),
              ),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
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
    final days =
        lmp == null ? 0 : DateTime.now().difference(lmp!).inDays;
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
                  const Text(
                    'تابعي حملك خطوة بخطوة',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: chooseDate,
                    child: const Text(
                      'أدخلي تاريخ أول يوم من آخر دورة',
                    ),
                  ),
                  if (lmp != null) ...[
                    const SizedBox(height: 14),
                    Text('عمر الحمل التقريبي: $week أسبوع و$day يوم'),
                    Text(
                      'موعد الولادة المتوقع: ${due!.day}/${due!.month}/${due!.year}',
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline, color: pink),
              title: Text('تنبيه مهم'),
              subtitle: Text(
                'الحساب تقديري اعتماداً على دورة مدتها 28 يوماً. يؤكد الطبيب عمر الحمل وموعد الولادة بالسونار والتقييم السريري.',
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
    ('أعراض الحمل الشائعة', 'معلومات عامة عن الأعراض والتغيرات الطبيعية.'),
    ('علامات الخطر أثناء الحمل', 'متى يجب طلب التقييم الطبي العاجل.'),
    ('التغذية أثناء الحمل', 'مبادئ غذائية عامة خلال الحمل.'),
    ('الولادة والقيصرية', 'معلومات تساعدك على فهم خيارات الولادة.'),
    ('الدورة الشهرية', 'معلومات عن الدورة واضطراباتها.'),
    ('تكيس المبايض والخصوبة', 'معلومات تثقيفية عن الصحة الإنجابية.'),
    ('ما بعد الولادة والرضاعة', 'العناية بالأم والطفل بعد الولادة.'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('الموسوعة الطبية')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'موضوعات صحة المرأة',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: ink,
              ),
            ),
            const SizedBox(height: 8),
            ...topics.map(
              (t) => Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: pale,
                    child: Icon(Icons.favorite, color: pink),
                  ),
                  title: Text(t.$1),
                  subtitle: Text(t.$2),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text(t.$1),
                      content: Text(
                        '${t.$2}\n\nسيُضاف المحتوى الطبي المراجع من لوحة الإدارة قبل الإطلاق العام.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('إغلاق'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('حسابي')),
        body: ListView(
          children: [
            const ListTile(
              leading: CircleAvatar(child: Icon(Icons.person)),
              title: Text('ملفك الشخصي'),
              subtitle: Text('إعدادات الحساب واللغة'),
            ),
            const Divider(),
            const ListTile(
              leading: Icon(Icons.notifications_outlined),
              title: Text('التنبيهات'),
            ),
            const ListTile(
              leading: Icon(Icons.privacy_tip_outlined),
              title: Text('الخصوصية وحماية البيانات'),
            ),
            const ListTile(
              leading: Icon(Icons.support_agent),
              title: Text('الدعم والمساعدة'),
            ),
            ListTile(
              leading: const Icon(Icons.admin_panel_settings),
              title: const Text('لوحة الإدارة'),
              subtitle: const Text('للمسؤولين المصرح لهم فقط'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminScreen(),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('تسجيل الخروج'),
              onTap: () async {
                if (hasSupabase) {
                  await Supabase.instance.client.auth.signOut();
                }
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AuthScreen(),
                    ),
                    (_) => false,
                  );
                }
              },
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
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            Card(
              child: ListTile(
                leading: Icon(Icons.article, color: pink),
                title: Text('إدارة المقالات'),
                subtitle: Text(
                  'إضافة وتعديل ومراجعة المحتوى الطبي — يتطلب ربط صلاحيات المدير.',
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: Icon(Icons.people, color: pink),
                title: Text('المستخدمون'),
                subtitle: Text(
                  'إدارة حسابات المستخدمين وفق الصلاحيات.',
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: Icon(Icons.analytics, color: pink),
                title: Text('إحصائيات التطبيق'),
                subtitle: Text(
                  'عدد الحسابات والمحتوى والتفاعل.',
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                'تنبيه أمني: هذه شاشة هيكلية فقط. يجب تفعيل التحقق من دور المدير وسياسات قاعدة البيانات قبل استخدامها فعلياً.',
              ),
            ),
          ],
        ),
      );
}

