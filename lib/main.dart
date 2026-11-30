import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() => runApp(const PersonnelApp());

const bg = Color(0xFFFFF8F0);
const ink = Color(0xFF38291F);
const muted = Color(0xFF725B49);
const brown = Color(0xFF8B5E3C);
const bronze = Color(0xFFB8875C);
const border = Color(0xFFE6D5C3);
const soft = Color(0xFFF5EBDD);
const green = Color(0xFF52846A);
const red = Color(0xFFB66D62);

class PersonnelApp extends StatelessWidget {
  const PersonnelApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'DateTime | پرسنل',
    debugShowCheckedModeBanner: false,
    locale: const Locale('fa', 'IR'),
    supportedLocales: const [Locale('fa', 'IR'), Locale('en', 'US')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: brown), scaffoldBackgroundColor: bg),
    builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child ?? const SizedBox()),
    home: const StaffShell(),
  );
}

class DemoRequest {
  DemoRequest(this.name, this.service, this.time);
  final String name, service, time;
}
class DemoData {
  final requests = <DemoRequest>[
    DemoRequest('مریم احمدی', 'ترمیم ناخن', 'امروز • ۱۵:۳۰'),
    DemoRequest('سارا محمدی', 'کاشت ناخن', 'فردا • ۱۰:۰۰'),
    DemoRequest('نیلوفر رضایی', 'مانیکور', 'فردا • ۱۲:۳۰'),
  ];
  final leaveHistory = <String>[];
  final appointments = <int, List<String>>{
    1: ['۱۰:۰۰ • سارا — ترمیم', '۱۲:۳۰ • نیلوفر — مانیکور'],
    3: ['۱۱:۰۰ • مریم — کاشت', '۱۶:۰۰ • الناز — ژلیش'],
    5: ['۰۹:۳۰ • آیدا — ترمیم'], 8: ['۱۴:۰۰ • سارا — کاشت'],
    10: ['۱۰:۰۰ • مریم — مانیکور', '۱۳:۰۰ • نازنین — ژلیش'],
    13: ['۱۲:۰۰ • آیدا — ترمیم'], 16: ['۱۵:۰۰ • نیلوفر — کاشت'],
    19: ['۱۱:۳۰ • سارا — مانیکور'], 22: ['۱۰:۳۰ • مریم — ژلیش'],
    25: ['۱۴:۳۰ • آیدا — ترمیم'],
  };
}

class StaffShell extends StatefulWidget {
  const StaffShell({super.key});
  @override
  State<StaffShell> createState() => _StaffShellState();
}
class _StaffShellState extends State<StaffShell> {
  int tab = 0;
  final data = DemoData();
  @override
  Widget build(BuildContext context) {
    final views = [
      HomeView(data: data, onCalendar: () => setState(() => tab = 1)),
      CalendarView(data: data),
      const WalletView(),
      ToolsView(data: data, refresh: () => setState(() {})),
    ];
    return Scaffold(
      body: SafeArea(child: views[tab]),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(color: bg, border: Border(top: BorderSide(color: border))),
        child: NavigationBar(
          height: 72, backgroundColor: bg, indicatorColor: const Color(0xFFEAD8C4),
          selectedIndex: tab, onDestinationSelected: (index) => setState(() => tab = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'خانه'),
            NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'تقویم'),
            NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet), label: 'کیف پول'),
            NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view), label: 'ابزارها'),
          ],
        ),
      ),
    );
  }
}

class HomeView extends StatefulWidget {
  const HomeView({super.key, required this.data, required this.onCalendar});
  final DemoData data;
  final VoidCallback onCalendar;
  @override
  State<HomeView> createState() => _HomeViewState();
}
class _HomeViewState extends State<HomeView> {
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(18, 16, 18, 28), children: [
    const Header('سلام آرشکا 👋', 'روز خوبی برای شروع داری', Icons.notifications_none),
    const SizedBox(height: 16),
    GlassCard(tint: brown, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('خلاصه عملکرد امروز', style: TextStyle(color: Colors.white70)),
      const SizedBox(height: 12),
      const Text('۱٬۸۵۰٬۰۰۰ تومان', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white)),
      const Text('درآمد امروز', style: TextStyle(color: Colors.white70)),
      const SizedBox(height: 16),
      Row(children: [heroMetric('ساعت کاری', '۶ ساعت و ۲۰ دقیقه', Icons.schedule), const SizedBox(width: 8), heroMetric('نوبت انجام‌شده', '۴ نوبت', Icons.task_alt)]),
    ])),
    const SizedBox(height: 18),
    Row(children: [const Expanded(child: SectionTitle('درخواست‌های مشتری')), Text(widget.data.requests.length.toString() + ' منتظر', style: const TextStyle(color: bronze, fontWeight: FontWeight.bold))]),
    const SizedBox(height: 8),
    if (widget.data.requests.isEmpty) const EmptyCard('درخواست جدیدی وجود ندارد'),
    ...widget.data.requests.map((req) => Dismissible(
      key: ValueKey(req.name + req.time),
      background: const SwipeBackground(accept: true),
      secondaryBackground: const SwipeBackground(accept: false),
      confirmDismiss: (direction) async {
        setState(() => widget.data.requests.remove(req));
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(direction == DismissDirection.startToEnd ? 'درخواست پذیرفته شد' : 'درخواست رد شد')));
        return true;
      },
      child: GlassCard(child: Column(children: [
        Row(children: [
          const CircleAvatar(backgroundColor: soft, child: Icon(Icons.person_outline, color: brown)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(req.name, style: const TextStyle(fontWeight: FontWeight.bold)), Text(req.service, style: const TextStyle(color: muted, fontSize: 12))])),
          const Icon(Icons.drag_handle, color: bronze),
        ]),
        const SizedBox(height: 10),
        Row(children: [const Icon(Icons.access_time, size: 15, color: muted), const SizedBox(width: 6), Text(req.time, style: const TextStyle(fontSize: 12)), const Spacer(), const Text('← رد  |  قبول →', style: TextStyle(fontSize: 11, color: muted))]),
      ])),
    )),
    const SizedBox(height: 18),
    Row(children: [const Expanded(child: SectionTitle('برنامه امروز')), TextButton(onPressed: widget.onCalendar, child: const Text('تقویم کامل'))]),
    GlassCard(child: Column(children: const [AgendaItem('۰۹:۰۰', 'فاطمه کریمی', 'کاشت و طراحی', true), Divider(color: border), AgendaItem('۱۱:۳۰', 'الناز صادقی', 'ترمیم ناخن', true), Divider(color: border), AgendaItem('۱۴:۰۰', 'آیدا موسوی', 'ژلیش', false)])),
    const SizedBox(height: 10),
    Row(children: [smallStat('نوبت‌های هفته', '۲۱', Icons.calendar_today), const SizedBox(width: 10), smallStat('امتیاز', '۴٫۹', Icons.star_outline)]),
  ]);
}

class CalendarView extends StatefulWidget {
  const CalendarView({super.key, required this.data});
  final DemoData data;
  @override
  State<CalendarView> createState() => _CalendarViewState();
}
class _CalendarViewState extends State<CalendarView> {
  int selectedDay = 10;
  @override
  Widget build(BuildContext context) {
    final dateCells = <Widget>[];
    for (var day = 1; day <= 30; day++) {
      final marked = widget.data.appointments.containsKey(day);
      dateCells.add(InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => selectedDay = day),
        child: Container(
          decoration: BoxDecoration(color: selectedDay == day ? brown : Colors.transparent, borderRadius: BorderRadius.circular(12)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(day.toString().toFa(), style: TextStyle(color: selectedDay == day ? Colors.white : ink)),
            if (marked) Container(width: 4, height: 4, margin: const EdgeInsets.only(top: 3), decoration: BoxDecoration(color: selectedDay == day ? Colors.white : bronze, shape: BoxShape.circle)),
          ]),
        ),
      ));
    }
    final dayAppointments = widget.data.appointments[selectedDay] ?? <String>[];
    return ListView(padding: const EdgeInsets.all(18), children: [
      const Header('تقویم کاری', 'آذر ۱۴۰۵', Icons.calendar_month_outlined),
      const SizedBox(height: 14),
      GlassCard(child: Column(children: [
        const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('آذر ۱۴۰۵', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), Icon(Icons.chevron_left)]),
        const SizedBox(height: 12),
        Row(children: ['ش','ی','د','س','چ','پ','ج'].map((weekday) => Expanded(child: Center(child: Text(weekday, style: const TextStyle(color: muted, fontSize: 12))))).toList()),
        const SizedBox(height: 8),
        GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 7, mainAxisSpacing: 4, crossAxisSpacing: 4, children: dateCells),
      ])),
      const SizedBox(height: 14),
      SectionTitle('نوبت‌های روز ' + selectedDay.toString().toFa() + ' آذر'),
      const SizedBox(height: 8),
      for (final appointment in dayAppointments) GlassCard(child: Row(children: [const Icon(Icons.event_available, color: green), const SizedBox(width: 8), Expanded(child: Text(appointment)), IconButton(icon: const Icon(Icons.more_horiz), onPressed: () => _appointmentActions(context))])),
      if (dayAppointments.isEmpty) const EmptyCard('نوبتی برای این روز ثبت نشده است'),
    ]);
  }
  void _appointmentActions(BuildContext context) => showModalBottomSheet<void>(context: context, builder: (_) => SafeArea(child: Wrap(children: [
    ListTile(leading: const Icon(Icons.edit_calendar), title: const Text('جابجایی نوبت'), onTap: () => Navigator.pop(context)),
    ListTile(leading: const Icon(Icons.cancel_outlined, color: red), title: const Text('درخواست لغو'), onTap: () => Navigator.pop(context)),
  ])));
}

class WalletView extends StatefulWidget { const WalletView({super.key}); @override State<WalletView> createState() => _WalletViewState(); }
class _WalletViewState extends State<WalletView> {
  int filter = 0;
  final labels = ['همه', 'درآمد', 'پرداختی', 'تسویه'];
  final transactions = <List<String>>[
    ['پورسانت خدمات ناخن', 'امروز • ۱۴:۲۵', '+۸۵۰٬۰۰۰'],
    ['پرداخت حقوق', '۲۸ آبان • ۱۱:۰۰', '−۲٬۰۰۰٬۰۰۰'],
    ['پورسانت ترمیم', '۲۷ آبان • ۱۶:۴۰', '+۳۵۰٬۰۰۰'],
    ['تسویه دوره‌ای', '۲۵ آبان • ۱۲:۱۰', '+۱٬۲۰۰٬۰۰۰'],
  ];
  @override
  Widget build(BuildContext context) {
    final filtered = transactions.where((e) => filter == 0 || (filter == 1 && e[0].startsWith('پورسانت')) || (filter == 2 && e[0].startsWith('پرداخت')) || (filter == 3 && e[0].startsWith('تسویه'))).toList();
    return ListView(padding: const EdgeInsets.all(18), children: [
      const Header('کیف پول من', 'درآمد و گزارش مالی', Icons.receipt_long_outlined),
      const SizedBox(height: 14),
      GlassCard(tint: brown, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('مانده قابل پرداخت', style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 8),
        const Text('۴٬۸۵۰٬۰۰۰ تومان', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 14),
        Row(children: [heroMetric('درآمد این ماه', '۸٬۲۰۰٬۰۰۰', Icons.trending_up), const SizedBox(width: 8), heroMetric('پرداخت شده', '۳٬۳۵۰٬۰۰۰', Icons.payments_outlined)]),
      ])),
      const SizedBox(height: 14),
      Row(children: [smallStat('کل درآمد', '۸٫۲ میلیون', Icons.wallet), const SizedBox(width: 8), smallStat('تراکنش', '۱۲ مورد', Icons.swap_vert)]),
      const SizedBox(height: 16),
      const SectionTitle('تاریخچه تراکنش‌ها'),
      const SizedBox(height: 8),
      SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: List.generate(labels.length, (i) => Padding(padding: const EdgeInsets.only(left: 8), child: ChoiceChip(label: Text(labels[i]), selected: filter == i, onSelected: (_) => setState(() => filter = i)))))),
      for (final entry in filtered) GlassCard(child: Row(children: [
        CircleAvatar(backgroundColor: entry[2].startsWith('+') ? const Color(0xFFE6F0E9) : const Color(0xFFF5E3DF), child: Icon(entry[2].startsWith('+') ? Icons.arrow_downward : Icons.arrow_upward, color: entry[2].startsWith('+') ? green : red)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(entry[0], style: const TextStyle(fontWeight: FontWeight.bold)), Text(entry[1], style: const TextStyle(color: muted, fontSize: 11))])),
        Text(entry[2], style: TextStyle(color: entry[2].startsWith('+') ? green : red, fontWeight: FontWeight.bold)),
      ])),
      const SizedBox(height: 8),
      OutlinedButton.icon(onPressed: () => showDialog<void>(context: context, builder: (_) => const AlertDialog(title: Text('گزارش تسویه'), content: Text('گزارش نهایی پس از اتصال به مدیر فعال می‌شود.'))), icon: const Icon(Icons.file_download_outlined), label: const Text('گزارش و تسویه')),
    ]);
  }
}

class ToolsView extends StatelessWidget {
  const ToolsView({super.key, required this.data, required this.refresh});
  final DemoData data; final VoidCallback refresh;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Header('ابزارهای من', 'دسترسی‌های پرسنلی', Icons.grid_view_rounded),
    const SizedBox(height: 14),
    GlassCard(child: Row(children: [const CircleAvatar(radius: 27, backgroundColor: soft, child: Icon(Icons.person_outline, color: brown)), const SizedBox(width: 12), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('آرشکا', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), Text('متخصص • پرسنل', style: TextStyle(color: muted, fontSize: 12))])), const Icon(Icons.verified_user_outlined, color: green)])),
    toolTile(context, Icons.beach_access_outlined, 'درخواست مرخصی', 'ثبت مرخصی و وضعیت درخواست‌ها', () => showDialog<void>(context: context, builder: (_) => LeaveForm(data: data, refresh: refresh))),
    toolTile(context, Icons.people_outline, 'مشتریان من', 'فهرست مشتریان و سوابق', () => showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => const CustomerSheet())),
    toolTile(context, Icons.access_time, 'ساعت کاری', 'شیفت‌ها و برنامه هفتگی', () => showDialog<void>(context: context, builder: (_) => const AlertDialog(title: Text('ساعت کاری'), content: Text('شنبه تا چهارشنبه • ۹:۰۰ تا ۱۸:۰۰\nپنجشنبه • ۹:۰۰ تا ۱۴:۰۰')))),
    toolTile(context, Icons.wallet_outlined, 'کیف پول و گزارش', 'درآمد، پرداخت، پورسانت و تسویه', () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const WalletDetailPage()))),
    toolTile(context, Icons.help_outline, 'راهنما و پشتیبانی', 'ارتباط با مدیر مجموعه', () => showDialog<void>(context: context, builder: (_) => const AlertDialog(title: Text('پشتیبانی'), content: Text('برای درخواست پشتیبانی با مدیر مجموعه در ارتباط باشید.')))),
    const SizedBox(height: 12),
    if (data.leaveHistory.isNotEmpty) const SectionTitle('درخواست‌های مرخصی من'),
    for (final leave in data.leaveHistory) GlassCard(child: ListTile(leading: const Icon(Icons.pending_actions, color: bronze), title: Text(leave), subtitle: const Text('وضعیت: در انتظار تأیید مدیر', style: TextStyle(color: muted, fontSize: 11)))),
    const Text('نسخه نمایشی فاز اول • بدون اتصال سرور', textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 11)),
  ]);
}
Widget toolTile(BuildContext context, IconData icon, String title, String subtitle, VoidCallback action) => GlassCard(child: ListTile(contentPadding: EdgeInsets.zero, leading: Container(width: 44, height: 44, decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: brown)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(subtitle, style: const TextStyle(color: muted, fontSize: 11)), trailing: const Icon(Icons.chevron_left), onTap: action));

class WalletDetailPage extends StatelessWidget { const WalletDetailPage({super.key}); @override Widget build(BuildContext context) => const Scaffold(backgroundColor: bg, body: SafeArea(child: WalletView())); }

class LeaveForm extends StatefulWidget {
  const LeaveForm({super.key, required this.data, required this.refresh});
  final DemoData data; final VoidCallback refresh;
  @override State<LeaveForm> createState() => _LeaveFormState();
}
class _LeaveFormState extends State<LeaveForm> {
  final start = TextEditingController(text: '۱۴۰۵/۰۹/۱۰');
  final end = TextEditingController(text: '۱۴۰۵/۰۹/۱۰');
  final from = TextEditingController(text: '۱۴:۰۰');
  final to = TextEditingController(text: '۱۸:۰۰');
  final note = TextEditingController();
  @override void dispose() { start.dispose(); end.dispose(); from.dispose(); to.dispose(); note.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => AlertDialog(title: const Text('درخواست مرخصی'), content: SizedBox(width: 430, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
    TextField(controller: start, decoration: const InputDecoration(labelText: 'از تاریخ (شمسی)')),
    TextField(controller: end, decoration: const InputDecoration(labelText: 'تا تاریخ (شمسی)')),
    Row(children: [Expanded(child: TextField(controller: from, decoration: const InputDecoration(labelText: 'از ساعت'))), const SizedBox(width: 8), Expanded(child: TextField(controller: to, decoration: const InputDecoration(labelText: 'تا ساعت')))]),
    TextField(controller: note, decoration: const InputDecoration(labelText: 'توضیحات'), maxLines: 2),
    const SizedBox(height: 8), const Text('درخواست برای تأیید مدیر ارسال خواهد شد.', style: TextStyle(color: muted, fontSize: 12)),
  ]))), actions: [
    TextButton(onPressed: () => Navigator.pop(context), child: const Text('انصراف')),
    FilledButton(onPressed: () { widget.data.leaveHistory.add(start.text + ' تا ' + end.text + ' • ' + from.text + ' تا ' + to.text + ' • ' + note.text + ' • در انتظار تأیید'); widget.refresh(); Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('درخواست ثبت شد (نمایشی)'))); }, child: const Text('ثبت درخواست')),
  ]);
}
class CustomerSheet extends StatelessWidget {
  const CustomerSheet({super.key});
  @override Widget build(BuildContext context) => SafeArea(child: Padding(padding: const EdgeInsets.all(16), child: Column(mainAxisSize: MainAxisSize.min, children: [
    const SectionTitle('مشتریان من'),
    for (final customer in ['مریم احمدی • ۱۲ مراجعه', 'سارا محمدی • ۸ مراجعه', 'نیلوفر رضایی • ۶ مراجعه', 'آیدا موسوی • ۵ مراجعه']) ListTile(leading: const CircleAvatar(backgroundColor: soft, child: Icon(Icons.person, color: brown)), title: Text(customer), subtitle: const Text('آخرین مراجعه: این هفته')),
  ])));
}

class Header extends StatelessWidget {
  const Header(this.title, this.subtitle, this.icon, {super.key});
  final String title, subtitle; final IconData icon;
  @override Widget build(BuildContext context) => Row(children: [
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 21)), Text(subtitle, style: const TextStyle(color: muted, fontSize: 12))])),
    IconButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اعلان‌ها در فاز بعد فعال می‌شوند'))), icon: Icon(icon, color: brown)),
  ]);
}
class SectionTitle extends StatelessWidget { const SectionTitle(this.text, {super.key}); final String text; @override Widget build(BuildContext context) => Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: ink)); }
class GlassCard extends StatelessWidget {
  const GlassCard({super.key, required this.child, this.tint}); final Widget child; final Color? tint;
  @override Widget build(BuildContext context) => Container(margin: const EdgeInsets.only(bottom: 10), decoration: BoxDecoration(color: tint ?? Colors.white.withOpacity(.78), border: Border.all(color: tint == null ? border : Colors.white.withOpacity(.18)), borderRadius: BorderRadius.circular(20), boxShadow: tint == null ? [BoxShadow(color: brown.withOpacity(.04), blurRadius: 18, offset: const Offset(0, 6))] : []), child: ClipRRect(borderRadius: BorderRadius.circular(20), child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12), child: Padding(padding: const EdgeInsets.all(15), child: child))));
}
class EmptyCard extends StatelessWidget { const EmptyCard(this.label, {super.key}); final String label; @override Widget build(BuildContext context) => GlassCard(child: Center(child: Text(label, style: const TextStyle(color: muted)))); }
class AgendaItem extends StatelessWidget {
  const AgendaItem(this.time, this.customer, this.service, this.done, {super.key});
  final String time, customer, service; final bool done;
  @override Widget build(BuildContext context) => Row(children: [
    Container(width: 54, padding: const EdgeInsets.symmetric(vertical: 8), decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(12)), child: Text(time, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
    const SizedBox(width: 10),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(customer, style: const TextStyle(fontWeight: FontWeight.bold)), Text(service, style: const TextStyle(color: muted, fontSize: 11))])),
    Icon(done ? Icons.check_circle : Icons.schedule, color: done ? green : bronze, size: 18),
  ]);
}
Widget heroMetric(String label, String value, IconData icon) => Expanded(child: Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: Colors.white.withOpacity(.14), borderRadius: BorderRadius.circular(14)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: Colors.white70, size: 18), const SizedBox(height: 6), Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)), Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11))])));
Widget smallStat(String title, String value, IconData icon) => Expanded(child: GlassCard(child: Row(children: [Icon(icon, color: bronze), const SizedBox(width: 8), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)), Text(title, style: const TextStyle(color: muted, fontSize: 11))]))])));
class SwipeBackground extends StatelessWidget { const SwipeBackground({super.key, required this.accept}); final bool accept; @override Widget build(BuildContext context) => Container(alignment: accept ? Alignment.centerRight : Alignment.centerLeft, padding: const EdgeInsets.symmetric(horizontal: 22), decoration: BoxDecoration(color: accept ? green : red, borderRadius: BorderRadius.circular(20)), child: Icon(accept ? Icons.check_circle : Icons.close, color: Colors.white, size: 28)); }
extension PersianDigits on String { String toFa() => replaceAll('0','۰').replaceAll('1','۱').replaceAll('2','۲').replaceAll('3','۳').replaceAll('4','۴').replaceAll('5','۵').replaceAll('6','۶').replaceAll('7','۷').replaceAll('8','۸').replaceAll('9','۹'); }
