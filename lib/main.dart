// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'data/personnel_mock_repository.dart';
import 'providers/personnel_providers.dart';
import 'screens/personnel_screens.dart';
import 'theme/personnel_theme.dart';

void main() => runApp(const PersonnelApp());

class PersonnelApp extends StatelessWidget {
  const PersonnelApp({super.key});

  @override
  Widget build(BuildContext context) => MultiProvider(
        providers: [
          Provider<PersonnelMockRepository>(create: (_) => PersonnelMockRepository()),
          ChangeNotifierProvider(create: (c) => DashboardProvider(c.read<PersonnelMockRepository>())),
          ChangeNotifierProvider(create: (c) => CalendarProvider(c.read<PersonnelMockRepository>())),
          ChangeNotifierProvider(create: (c) => WalletProvider(c.read<PersonnelMockRepository>())),
          ChangeNotifierProvider(create: (c) => LeaveProvider(c.read<PersonnelMockRepository>())),
          ChangeNotifierProvider(create: (c) => CustomerProvider(c.read<PersonnelMockRepository>())),
          ChangeNotifierProvider(create: (c) => NoticeProvider(c.read<PersonnelMockRepository>())),
          ChangeNotifierProvider(create: (c) => ShiftProvider(c.read<PersonnelMockRepository>())),
          ChangeNotifierProvider(create: (_) => PaletteProvider()),
        ],
        child: Consumer<PaletteProvider>(builder: (context, palette, _) => MaterialApp(
          title: 'DateTime | پرسنل',
          debugShowCheckedModeBanner: false,
          locale: const Locale('fa', 'IR'),
          supportedLocales: const [Locale('fa', 'IR'), Locale('en', 'US')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: PersonnelTheme.data,
          themeAnimationDuration: const Duration(milliseconds: 420),
          builder: (context, child) => Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox(),
          ),
          home: const PersonnelShell(),
        )),
      );
}
