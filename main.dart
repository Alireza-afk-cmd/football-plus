import 'package:flutter/material.dart';

void main() => runApp(const FootballPlusApp());

const navy = Color(0xFF06152B);
const panel = Color(0xFF102844);
const gold = Color(0xFFFFC928);
const muted = Color(0xFF9DB0C7);

class FootballPlusApp extends StatelessWidget {
  const FootballPlusApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'فوتبال پلاس',
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: navy,
      colorScheme: const ColorScheme.dark(primary: gold, secondary: Color(0xFF087BCE), surface: panel),
      useMaterial3: true,
    ),
    home: const Directionality(textDirection: TextDirection.rtl, child: MainShell()),
  );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}
class _MainShellState extends State<MainShell> {
  int selected = 0;
  final pages = const [HomePage(), MatchesPage(), ResultsPage(), NewsPage(), PostersPage()];
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: pages[selected]),
    bottomNavigationBar: NavigationBar(
      backgroundColor: const Color(0xFF091D36),
      indicatorColor: gold.withOpacity(.18),
      selectedIndex: selected,
      onDestinationSelected: (i) => setState(() => selected = i),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'خانه'),
        NavigationDestination(icon: Icon(Icons.calendar_month_outlined), label: 'بازی‌ها'),
        NavigationDestination(icon: Icon(Icons.emoji_events_outlined), label: 'نتایج'),
        NavigationDestination(icon: Icon(Icons.newspaper_outlined), label: 'اخبار'),
        NavigationDestination(icon: Icon(Icons.image_outlined), label: 'پوسترها'),
      ],
    ),
  );
}

class BrandHeader extends StatelessWidget {
  final String subtitle;
  const BrandHeader({super.key, required this.subtitle});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
    decoration: const BoxDecoration(
      gradient: LinearGradient(colors: [Color(0xFF073A70), navy], begin: Alignment.topRight, end: Alignment.bottomLeft),
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
    ),
    child: Row(children: [
      Container(width: 58, height: 58, decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.sports_soccer, color: navy, size: 38)),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('فوتبال پلاس', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 3),
        Text(subtitle, style: const TextStyle(color: Color(0xFFD5E6F8), fontSize: 12)),
      ])),
      const Icon(Icons.notifications_none, color: gold, size: 28),
    ]),
  );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    final d = DateTime.now();
    return ListView(padding: EdgeInsets.zero, children: [
      const BrandHeader(subtitle: 'یک قدم جلوتر از دنیای فوتبال'),
      Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('به فوتبال پلاس خوش آمدی', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text('امروز: ${d.year}/${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}', style: const TextStyle(color: muted)),
        const SizedBox(height: 20),
        Container(width: double.infinity, padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(colors: [Color(0xFF07549A), panel]), border: Border.all(color: gold.withOpacity(.5))),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.stars_rounded, color: gold, size: 30), SizedBox(height: 10),
            Text('همه فوتبال، یک‌جا!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            SizedBox(height: 6),
            Text('برنامه مسابقات، نتایج، خبرها و پوسترهای اختصاصی فوتبال پلاس', style: TextStyle(color: Color(0xFFD6E6F6), height: 1.6)),
          ])),
        const SizedBox(height: 22), const SectionTitle('دسترسی سریع'), const SizedBox(height: 12),
        GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2,
          mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.65,
          children: const [
            QuickTile(icon: Icons.calendar_month, title: 'برنامه امروز', caption: 'مسابقات و ساعت شروع'),
            QuickTile(icon: Icons.scoreboard, title: 'نتایج دیروز', caption: 'نتایج ثبت‌شده'),
            QuickTile(icon: Icons.newspaper, title: 'آخرین خبرها', caption: 'خبرهای فوتبال'),
            QuickTile(icon: Icons.palette, title: 'پوسترهای روز', caption: 'آماده انتشار'),
          ]),
        const SizedBox(height: 18),
        const InfoNote(text: 'این نسخه اولیه است. برای نمایش برنامه و نتایج واقعی باید منبع داده ورزشی به برنامه متصل شود.'),
      ]))
    ]);
  }
}

class MatchesPage extends StatelessWidget {
  const MatchesPage({super.key});
  @override
  Widget build(BuildContext context) => const ContentPage(title: 'برنامه بازی‌ها', subtitle: 'مسابقات امروز و روزهای آینده',
    icon: Icons.calendar_month, message: 'هنوز مسابقه‌ای ثبت نشده است.',
    detail: 'پس از اتصال منبع معتبر مسابقات، نام تیم‌ها، لوگوها و ساعت بازی‌ها به وقت تهران اینجا نمایش داده می‌شود.');
}
class ResultsPage extends StatelessWidget {
  const ResultsPage({super.key});
  @override
  Widget build(BuildContext context) => const ContentPage(title: 'نتایج مسابقات', subtitle: 'نتایج نهایی و بازی‌های گذشته',
    icon: Icons.emoji_events, message: 'نتیجه‌ای برای نمایش وجود ندارد.',
    detail: 'نتایج پس از دریافت و تأیید اطلاعات از منبع ورزشی نمایش داده خواهند شد.');
}
class NewsPage extends StatelessWidget {
  const NewsPage({super.key});
  @override
  Widget build(BuildContext context) => const ContentPage(title: 'اخبار فوتبال', subtitle: 'تازه‌ترین خبرها و حواشی',
    icon: Icons.newspaper, message: 'بخش اخبار آماده اتصال است.',
    detail: 'در نسخه بعدی می‌توان خبرهای فوتبال ایران و جهان را از منابع انتخابی دریافت کرد.');
}
class PostersPage extends StatelessWidget {
  const PostersPage({super.key});
  @override
  Widget build(BuildContext context) => const ContentPage(title: 'پوسترهای فوتبال پلاس', subtitle: 'طرح‌های برنامه امروز و نتایج دیروز',
    icon: Icons.image, message: 'هنوز پوستری بارگذاری نشده است.',
    detail: 'پوسترهای روزانه با هویت بصری آبی، مشکی و طلایی در این قسمت قرار می‌گیرند.');
}

class ContentPage extends StatelessWidget {
  final String title, subtitle, message, detail;
  final IconData icon;
  const ContentPage({super.key, required this.title, required this.subtitle, required this.message, required this.detail, required this.icon});
  @override
  Widget build(BuildContext context) => ListView(padding: EdgeInsets.zero, children: [
    BrandHeader(subtitle: subtitle),
    Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)), const SizedBox(height: 20),
      Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 34),
        decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white10)),
        child: Column(children: [
          Icon(icon, size: 48, color: gold), const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 9),
          Text(detail, textAlign: TextAlign.center, style: const TextStyle(color: muted, height: 1.7)),
        ]))
    ]))
  ]);
}
class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Row(children: [
    Container(width: 4, height: 22, decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(4))),
    const SizedBox(width: 9), Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))
  ]);
}
class QuickTile extends StatelessWidget {
  final IconData icon; final String title, caption;
  const QuickTile({super.key, required this.icon, required this.title, required this.caption});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(17), border: Border.all(color: Colors.white10)),
    child: Row(children: [
      Icon(icon, color: gold, size: 27), const SizedBox(width: 9),
      Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4), Text(caption, style: const TextStyle(color: muted, fontSize: 10))
      ]))
    ]));
}
class InfoNote extends StatelessWidget {
  final String text;
  const InfoNote({super.key, required this.text});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: gold.withOpacity(.08), borderRadius: BorderRadius.circular(14), border: Border.all(color: gold.withOpacity(.3))),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Icon(Icons.info_outline, color: gold), const SizedBox(width: 10),
      Expanded(child: Text(text, style: const TextStyle(color: Color(0xFFE9DDAF), height: 1.6, fontSize: 12)))
    ]));
}
