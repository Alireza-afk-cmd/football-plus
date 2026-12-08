import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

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
  final pages = const [HomePage(), MatchesPage(), ResultsPage(), NewsPage(), PostersPage(), AdminPage()];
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
        NavigationDestination(icon: Icon(Icons.admin_panel_settings_outlined), label: 'مدیریت'),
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

class MatchesPage extends StatefulWidget {
  const MatchesPage({super.key});

  @override
  State<MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends State<MatchesPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late Future<Map<String, List<dynamic>>> _fixturesFuture;

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  DateTime get _tehranToday =>
      DateTime.now().toUtc().add(const Duration(hours: 3, minutes: 30));

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fixturesFuture = _loadFixtures();
  }

  Future<Map<String, List<dynamic>>> _loadFixtures() async {
    final today = DateTime(_tehranToday.year, _tehranToday.month, _tehranToday.day);
    final tomorrow = today.add(const Duration(days: 1));

    Future<List<dynamic>> loadDay(DateTime day) async {
      final date = _dateKey(day);
      final uri = Uri.base.resolve('data/fixtures/$date.json');
      final response = await http.get(uri).timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw Exception('فایل مسابقات $date پیدا نشد (${response.statusCode})');
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map || decoded['results'] is! List) {
        throw const FormatException('ساختار فایل مسابقات معتبر نیست.');
      }
      const allowedCompetitionCodes = {
        'PL', 'PD', 'SA', 'BL1', 'FL1', 'CL', 'WC'
      };
      return List<dynamic>.from(decoded['results'] as List).where((item) {
        final code = item['league']?['code']?.toString() ?? '';
        return code.isEmpty || allowedCompetitionCodes.contains(code);
      }).toList();
    }

    final values = await Future.wait([loadDay(today), loadDay(tomorrow)]);
    return {'today': values[0], 'tomorrow': values[1]};
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _kickoffTime(dynamic fixture) {
    final raw = fixture['fixture']?['date']?.toString();
    if (raw == null) return '--:--';
    try {
      final time = DateTime.parse(raw).toUtc().add(const Duration(hours: 3, minutes: 30));
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '--:--';
    }
  }

  String _scoreOrStatus(dynamic fixture) {
    final status = fixture['fixture']?['status']?['short']?.toString() ?? '';
    final home = fixture['goals']?['home'];
    final away = fixture['goals']?['away'];
    const finished = {'FT', 'AET', 'PEN'};
    const live = {'1H', 'HT', '2H', 'ET', 'BT', 'P', 'LIVE'};
    if (finished.contains(status) || live.contains(status)) {
      return '${home ?? 0} - ${away ?? 0}';
    }
    if (status == 'PST') return 'تعویق';
    if (status == 'CANC') return 'لغو';
    if (status == 'ABD') return 'متوقف';
    if (status == 'SUSP') return 'معلق';
    if (status == 'AWD') return 'نتیجه اعلام‌شده';
    return _kickoffTime(fixture);
  }

  // نام‌های رایج تیم‌ها و لیگ‌ها به فارسی نمایش داده می‌شوند.
  String _persianTeamName(String name) {
    const names = <String, String>{
      'real madrid': 'رئال مادرید',
      'barcelona': 'بارسلونا',
      'atletico madrid': 'اتلتیکو مادرید',
      'manchester city': 'منچسترسیتی',
      'manchester united': 'منچستریونایتد',
      'liverpool': 'لیورپول',
      'arsenal': 'آرسنال',
      'chelsea': 'چلسی',
      'tottenham': 'تاتنهام',
      'tottenham hotspur': 'تاتنهام',
      'newcastle': 'نیوکاسل',
      'newcastle united': 'نیوکاسل',
      'paris saint germain': 'پاری‌سن‌ژرمن',
      'paris saint-germain': 'پاری‌سن‌ژرمن',
      'bayern munich': 'بایرن مونیخ',
      'borussia dortmund': 'بوروسیا دورتموند',
      'bayer leverkusen': 'بایر لورکوزن',
      'inter': 'اینتر',
      'inter milan': 'اینتر',
      'ac milan': 'آث میلان',
      'juventus': 'یوونتوس',
      'napoli': 'ناپولی',
      'roma': 'رم',
      'lazio': 'لاتزیو',
      'ajax': 'آژاکس',
      'benfica': 'بنفیکا',
      'porto': 'پورتو',
      'sporting cp': 'اسپورتینگ',
      'celtic': 'سلتیک',
      'rangers': 'رنجرز',
      'persepolis': 'پرسپولیس',
      'esteghlal': 'استقلال',
      'sepahan': 'سپاهان',
      'tractor': 'تراکتور',
      'teraktor': 'تراکتور',
      'foolad': 'فولاد',
      'zob ahan': 'ذوب‌آهن',
      'gol gohar': 'گل‌گهر',
      'malavan': 'ملوان',
      'al hilal': 'الهلال',
      'al-nassr': 'النصر',
      'al nassr': 'النصر',
      'al ahli': 'الاهلی',
      'al ittihad': 'الاتحاد',
    };
    return names[name.trim().toLowerCase()] ?? name;
  }

  String _persianLeagueName(String name) {
    const leagues = <String, String>{
      'premier league': 'لیگ برتر انگلیس',
      'la liga': 'لالیگا',
      'serie a': 'سری آ ایتالیا',
      'bundesliga': 'بوندسلیگا',
      'ligue 1': 'لوشامپیونه فرانسه',
      'uefa champions league': 'لیگ قهرمانان اروپا',
      'afc champions league': 'لیگ قهرمانان آسیا',
      'persian gulf pro league': 'لیگ برتر ایران',
      'iran pro league': 'لیگ برتر ایران',
      'fifa world cup': 'جام جهانی',
    };
    return leagues[name.trim().toLowerCase()] ?? name;
  }

  Widget _teamDisplay(dynamic team, String fallbackName) {
    final rawName = team?['name']?.toString() ?? fallbackName;
    final logoUrl = team?['logo']?.toString() ?? '';
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (logoUrl.isNotEmpty)
            Image.network(
              logoUrl,
              width: 42,
              height: 42,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const SizedBox(
                width: 42,
                height: 42,
                child: Icon(Icons.shield_outlined, color: muted, size: 34),
              ),
            )
          else
            const SizedBox(
              width: 42,
              height: 42,
              child: Icon(Icons.shield_outlined, color: muted, size: 34),
            ),
          const SizedBox(height: 7),
          Text(
            _persianTeamName(rawName),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _matchCard(dynamic item) {
    final league = _persianLeagueName(
      item['league']?['name']?.toString() ?? 'لیگ نامشخص',
    );
    final homeTeam = item['teams']?['home'];
    final awayTeam = item['teams']?['away'];
    final status = item['fixture']?['status']?['short']?.toString() ?? '';
    final isPlayed = {'FT', 'AET', 'PEN', 'AWD', '1H', 'HT', '2H', 'ET', 'BT', 'P', 'LIVE'}.contains(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events_outlined, color: gold, size: 16),
              const SizedBox(width: 7),
              Expanded(child: Text(league, style: const TextStyle(color: muted, fontSize: 12))),
              Text(isPlayed ? _scoreOrStatus(item) : _kickoffTime(item),
                  style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
            ],
          ),
          const Divider(color: Colors.white12, height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _teamDisplay(homeTeam, 'تیم میزبان'),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Text('VS', style: TextStyle(color: muted, fontWeight: FontWeight.w900)),
              ),
              _teamDisplay(awayTeam, 'تیم مهمان'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _emptyState(String title, String detail) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: panel,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.sports_soccer, color: gold, size: 42),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                detail,
                textAlign: TextAlign.center,
                style: const TextStyle(color: muted, height: 1.6),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _matchList(List<dynamic> fixtures) {
    if (fixtures.isEmpty) {
      return _emptyState(
        'مسابقه‌ای برای این روز پیدا نشد',
        'ممکن است در این روز مسابقه‌ای برگزار نشود یا دریافت اطلاعات هنوز انجام نشده باشد.',
      );
    }
    return RefreshIndicator(
      onRefresh: () async {
        setState(() => _fixturesFuture = _loadFixtures());
        await _fixturesFuture;
      },
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        itemCount: fixtures.length,
        itemBuilder: (context, index) => _matchCard(fixtures[index]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const BrandHeader(subtitle: 'مسابقات امروز و روزهای آینده'),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('برنامه بازی‌ها',
                  style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
              const SizedBox(height: 14),
              Container(
                decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(14)),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: gold.withOpacity(.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  labelColor: gold,
                  unselectedLabelColor: muted,
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: 'امروز'),
                    Tab(text: 'فردا'),
                    Tab(text: 'همه بازی‌ها'),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<Map<String, List<dynamic>>>(
            future: _fixturesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: gold));
              }
              if (snapshot.hasError) {
                return _emptyState(
                  'دریافت مسابقات ناموفق بود',
                  'اتصال اینترنت را بررسی کن و دوباره صفحه را بازخوانی کن. جزئیات: ${snapshot.error}',
                );
              }
              final data = snapshot.data!;
              return TabBarView(
                controller: _tabController,
                children: [
                  _matchList(data['today'] ?? []),
                  _matchList(data['tomorrow'] ?? []),
                  _matchList([...(data['today'] ?? []), ...(data['tomorrow'] ?? [])]),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class ResultsPage extends StatefulWidget {
  const ResultsPage({super.key});

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  late Future<List<Map<String, dynamic>>> _resultsFuture;

  DateTime get _tehranToday =>
      DateTime.now().toUtc().add(const Duration(hours: 3, minutes: 30));

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  @override
  void initState() {
    super.initState();
    _resultsFuture = _loadResults();
  }

  Future<List<Map<String, dynamic>>> _loadResults() async {
    final today = DateTime(
      _tehranToday.year,
      _tehranToday.month,
      _tehranToday.day,
    );

    Future<List<Map<String, dynamic>>> loadDay(DateTime day) async {
      final date = _dateKey(day);
      try {
        final uri = Uri.base.resolve('data/fixtures/$date.json');
        final response =
            await http.get(uri).timeout(const Duration(seconds: 20));
        if (response.statusCode != 200) return [];

        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is! Map || decoded['results'] is! List) return [];

        const finishedStatuses = {'FT', 'AET', 'PEN'};
        final fixtures = decoded['results'] as List;
        return fixtures
            .where((item) {
              final status =
                  item['fixture']?['status']?['short']?.toString() ?? '';
              return finishedStatuses.contains(status);
            })
            .map<Map<String, dynamic>>((item) => {
                  'date': date,
                  'fixture': Map<String, dynamic>.from(item as Map),
                })
            .toList();
      } catch (_) {
        // اگر فایل یک روز هنوز منتشر نشده باشد، نتایج روزهای دیگر نمایش داده می‌شوند.
        return [];
      }
    }

    final days = List.generate(
      7,
      (index) => today.subtract(Duration(days: index + 1)),
    );
    final dailyResults = await Future.wait(days.map(loadDay));
    return dailyResults.expand((items) => items).toList();
  }

  String _persianTeamName(String name) {
    const names = <String, String>{
      'real madrid': 'رئال مادرید',
      'barcelona': 'بارسلونا',
      'atletico madrid': 'اتلتیکو مادرید',
      'manchester city': 'منچسترسیتی',
      'manchester united': 'منچستریونایتد',
      'liverpool': 'لیورپول',
      'arsenal': 'آرسنال',
      'chelsea': 'چلسی',
      'tottenham': 'تاتنهام',
      'tottenham hotspur': 'تاتنهام',
      'newcastle': 'نیوکاسل',
      'newcastle united': 'نیوکاسل',
      'paris saint germain': 'پاری‌سن‌ژرمن',
      'paris saint-germain': 'پاری‌سن‌ژرمن',
      'bayern munich': 'بایرن مونیخ',
      'borussia dortmund': 'بوروسیا دورتموند',
      'bayer leverkusen': 'بایر لورکوزن',
      'inter': 'اینتر',
      'inter milan': 'اینتر',
      'ac milan': 'آث میلان',
      'juventus': 'یوونتوس',
      'napoli': 'ناپولی',
      'roma': 'رم',
      'lazio': 'لاتزیو',
      'ajax': 'آژاکس',
      'benfica': 'بنفیکا',
      'porto': 'پورتو',
      'sporting cp': 'اسپورتینگ',
      'celtic': 'سلتیک',
      'rangers': 'رنجرز',
      'persepolis': 'پرسپولیس',
      'esteghlal': 'استقلال',
      'sepahan': 'سپاهان',
      'tractor': 'تراکتور',
      'teraktor': 'تراکتور',
      'foolad': 'فولاد',
      'zob ahan': 'ذوب‌آهن',
      'gol gohar': 'گل‌گهر',
      'malavan': 'ملوان',
      'al hilal': 'الهلال',
      'al-nassr': 'النصر',
      'al nassr': 'النصر',
      'al ahli': 'الاهلی',
      'al ittihad': 'الاتحاد',
    };
    return names[name.trim().toLowerCase()] ?? name;
  }

  String _persianLeagueName(String name) {
    const leagues = <String, String>{
      'premier league': 'لیگ برتر انگلیس',
      'la liga': 'لالیگا',
      'serie a': 'سری آ ایتالیا',
      'bundesliga': 'بوندسلیگا',
      'ligue 1': 'لوشامپیونه فرانسه',
      'uefa champions league': 'لیگ قهرمانان اروپا',
      'afc champions league': 'لیگ قهرمانان آسیا',
      'persian gulf pro league': 'لیگ برتر ایران',
      'iran pro league': 'لیگ برتر ایران',
      'fifa world cup': 'جام جهانی',
    };
    return leagues[name.trim().toLowerCase()] ?? name;
  }

  Widget _resultTeam(dynamic team, String fallback) {
    final name = _persianTeamName(team?['name']?.toString() ?? fallback);
    final logo = team?['logo']?.toString() ?? '';
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (logo.isNotEmpty)
            Image.network(
              logo,
              width: 40,
              height: 40,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.shield_outlined,
                color: muted,
                size: 34,
              ),
            )
          else
            const Icon(Icons.shield_outlined, color: muted, size: 34),
          const SizedBox(height: 7),
          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _resultCard(Map<String, dynamic> entry) {
    final item = entry['fixture'] as Map<String, dynamic>;
    final league = _persianLeagueName(
      item['league']?['name']?.toString() ?? 'لیگ نامشخص',
    );
    final home = item['teams']?['home'];
    final away = item['teams']?['away'];
    final homeGoals = item['goals']?['home'] ?? 0;
    final awayGoals = item['goals']?['away'] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events_outlined, color: gold, size: 16),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  league,
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
              ),
              Text(
                entry['date'].toString(),
                style: const TextStyle(color: muted, fontSize: 11),
              ),
            ],
          ),
          const Divider(color: Colors.white12, height: 22),
          Row(
            children: [
              _resultTeam(home, 'تیم میزبان'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '$homeGoals - $awayGoals',
                  style: const TextStyle(
                    color: gold,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              _resultTeam(away, 'تیم مهمان'),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'پایان مسابقه',
            style: TextStyle(color: muted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _emptyResults(String title, String detail) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: panel,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.emoji_events_outlined, color: gold, size: 42),
                const SizedBox(height: 14),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  detail,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: muted, height: 1.6),
                ),
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const BrandHeader(subtitle: 'نتایج نهایی مسابقات روزهای گذشته'),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'نتایج مسابقات',
                  style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
                ),
              ),
              IconButton(
                tooltip: 'بروزرسانی نتایج',
                onPressed: () {
                  setState(() => _resultsFuture = _loadResults());
                },
                icon: const Icon(Icons.refresh, color: gold),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _resultsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: gold),
                );
              }
              if (snapshot.hasError) {
                return _emptyResults(
                  'دریافت نتایج ناموفق بود',
                  'لطفاً اتصال اینترنت را بررسی کن و دوباره تلاش کن.',
                );
              }
              final results = snapshot.data ?? [];
              if (results.isEmpty) {
                return _emptyResults(
                  'نتیجه‌ای برای نمایش پیدا نشد',
                  'نتایج مسابقات تمام‌شده در ۷ روز گذشته، پس از دریافت اطلاعات از منبع ورزشی اینجا نمایش داده می‌شوند.',
                );
              }
              return RefreshIndicator(
                onRefresh: () async {
                  setState(() => _resultsFuture = _loadResults());
                  await _resultsFuture;
                },
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: results.length,
                  itemBuilder: (context, index) => _resultCard(results[index]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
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


// پنل مدیریت آزمایشی: اطلاعات فعلاً فقط در حافظه همین برنامه نگهداری می‌شوند.
class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final List<String> matches = [];
  final List<String> pendingNews = [];

  final TextEditingController homeController = TextEditingController();
  final TextEditingController awayController = TextEditingController();
  final TextEditingController timeController = TextEditingController();
  final TextEditingController newsController = TextEditingController();

  @override
  void dispose() {
    homeController.dispose();
    awayController.dispose();
    timeController.dispose();
    newsController.dispose();
    super.dispose();
  }

  void addMatch() {
    final home = homeController.text.trim();
    final away = awayController.text.trim();
    final time = timeController.text.trim();

    if (home.isEmpty || away.isEmpty || time.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('نام هر دو تیم و ساعت بازی را وارد کن.')),
      );
      return;
    }

    setState(() {
      matches.add('$home  -  $away  |  $time');
      homeController.clear();
      awayController.clear();
      timeController.clear();
    });
  }

  void addNews() {
    final news = newsController.text.trim();
    if (news.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('متن خبر را وارد کن.')),
      );
      return;
    }

    setState(() {
      pendingNews.add(news);
      newsController.clear();
    });
  }

  void approveNews(int index) {
    setState(() {
      pendingNews.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('خبر در این نمونه تأیید شد.')),
    );
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const BrandHeader(subtitle: 'مدیریت محتوای فوتبال پلاس'),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: gold.withOpacity(.09),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: gold.withOpacity(.35)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: gold),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'این پنل فعلاً نمونه اولیه است. اطلاعات فقط روی همین اجرای برنامه باقی می‌مانند و هنوز به سایت یا دستگاه‌های دیگر ارسال نمی‌شوند. ورود امن مدیر و پایگاه داده در مرحله بعد اضافه می‌شود.',
                    style: TextStyle(color: Color(0xFFE9DDAF), height: 1.6),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const SectionTitle('ثبت مسابقه'),
          const SizedBox(height: 12),
          _adminField(homeController, 'تیم میزبان'),
          const SizedBox(height: 9),
          _adminField(awayController, 'تیم مهمان'),
          const SizedBox(height: 9),
          _adminField(timeController, 'ساعت بازی؛ مثال ۲۰:۳۰'),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: addMatch,
            icon: const Icon(Icons.add),
            label: const Text('ثبت مسابقه'),
          ),
          const SizedBox(height: 12),
          if (matches.isEmpty)
            const Text('هنوز مسابقه‌ای در این نمونه ثبت نشده است.',
                style: TextStyle(color: muted))
          else
            ...matches.asMap().entries.map(
                  (entry) => Card(
                    color: panel,
                    child: ListTile(
                      title: Text(entry.value),
                      trailing: IconButton(
                        tooltip: 'حذف',
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        onPressed: () => setState(() => matches.removeAt(entry.key)),
                      ),
                    ),
                  ),
                ),
          const SizedBox(height: 24),
          const SectionTitle('ارسال خبر برای تأیید مدیر'),
          const SizedBox(height: 12),
          _adminField(newsController, 'متن خبر', maxLines: 3),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: addNews,
            icon: const Icon(Icons.send_outlined),
            label: const Text('ارسال به صف بررسی'),
          ),
          const SizedBox(height: 12),
          if (pendingNews.isEmpty)
            const Text('خبر در انتظار تأیید وجود ندارد.',
                style: TextStyle(color: muted))
          else
            ...pendingNews.asMap().entries.map(
                  (entry) => Card(
                    color: panel,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(entry.value),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              FilledButton.tonal(
                                onPressed: () => approveNews(entry.key),
                                child: const Text('تأیید'),
                              ),
                              const SizedBox(width: 8),
                              TextButton(
                                onPressed: () => setState(
                                  () => pendingNews.removeAt(entry.key),
                                ),
                                child: const Text('رد و حذف'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ],
      );
}

Widget _adminField(
  TextEditingController controller,
  String label, {
  int maxLines = 1,
}) =>
    TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: panel,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
