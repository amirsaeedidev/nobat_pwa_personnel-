import 'package:flutter/material.dart';

/// Exact four global palettes copied from nobat_pwa/lib/app/theme/app_palette.dart.
class PersonnelPalette {
 const PersonnelPalette({required this.id,required this.label,required this.isDark,required this.background,required this.backgroundAlt,required this.surface,required this.surfaceAlt,required this.surfaceHigh,required this.border,required this.borderStrong,required this.primary,required this.primaryBright,required this.primaryDeep,required this.glow,required this.success,required this.warning,required this.danger,required this.info,required this.textPrimary,required this.textSecondary,required this.textMuted,required this.gradientColors});
 final String id,label;final bool isDark;final Color background,backgroundAlt,surface,surfaceAlt,surfaceHigh,border,borderStrong,primary,primaryBright,primaryDeep,glow,success,warning,danger,info,textPrimary,textSecondary,textMuted;final List<Color> gradientColors;
 LinearGradient get gradient=>LinearGradient(begin:Alignment.centerRight,end:Alignment.centerLeft,colors:gradientColors);
 static const pastelPink=PersonnelPalette(id:'pastel_pink',label:'صورتی پاستیلی',isDark:false,background:Color(0xFFFFF7FA),backgroundAlt:Color(0xFFFFFBFD),surface:Color(0xFFFFFFFF),surfaceAlt:Color(0xFFFFEEF4),surfaceHigh:Color(0xFFF9DCE8),border:Color(0xFFF1D5E1),borderStrong:Color(0xFFE7BFD0),primary:Color(0xFFE6A1BF),primaryBright:Color(0xFFF2B9D0),primaryDeep:Color(0xFFC77D9E),glow:Color(0xFFF6C9DC),success:Color(0xFFB77E98),warning:Color(0xFFC69A75),danger:Color(0xFFD889A0),info:Color(0xFFE9B5CF),textPrimary:Color(0xFF493541),textSecondary:Color(0xFF806879),textMuted:Color(0xFFAD96A3),gradientColors:[Color(0xFFE6A1BF),Color(0xFFF2B9D0),Color(0xFFF6C9DC)]);
 static const creamBrown=PersonnelPalette(id:'cream_brown',label:'کرم و قهوه‌ای',isDark:false,background:Color(0xFFFFF8F0),backgroundAlt:Color(0xFFFFFCF8),surface:Color(0xFFFFFFFF),surfaceAlt:Color(0xFFF5EBDD),surfaceHigh:Color(0xFFEAD8C4),border:Color(0xFFE6D5C3),borderStrong:Color(0xFFCDB49C),primary:Color(0xFF8B5E3C),primaryBright:Color(0xFFB8875C),primaryDeep:Color(0xFF67432E),glow:Color(0xFFD6B18D),success:Color(0xFF8B7658),warning:Color(0xFFB8875C),danger:Color(0xFFB66D62),info:Color(0xFF9B8A78),textPrimary:Color(0xFF38291F),textSecondary:Color(0xFF725B49),textMuted:Color(0xFFA18A77),gradientColors:[Color(0xFF67432E),Color(0xFF8B5E3C),Color(0xFFB8875C)]);
 static const white=PersonnelPalette(id:'white',label:'سفید مینیمال',isDark:false,background:Color(0xFFF8FAFC),backgroundAlt:Color(0xFFFFFFFF),surface:Color(0xFFFFFFFF),surfaceAlt:Color(0xFFF1F5F9),surfaceHigh:Color(0xFFE2E8F0),border:Color(0xFFE2E8F0),borderStrong:Color(0xFFCBD5E1),primary:Color(0xFF64748B),primaryBright:Color(0xFF94A3B8),primaryDeep:Color(0xFF475569),glow:Color(0xFFCBD5E1),success:Color(0xFF668B78),warning:Color(0xFFB18A54),danger:Color(0xFFC47777),info:Color(0xFF7296B5),textPrimary:Color(0xFF1E293B),textSecondary:Color(0xFF475569),textMuted:Color(0xFF94A3B8),gradientColors:[Color(0xFF64748B),Color(0xFF94A3B8),Color(0xFFCBD5E1)]);
 static const purpleDark=PersonnelPalette(id:'purple_dark',label:'بنفش تیره',isDark:true,background:Color(0xFF171222),backgroundAlt:Color(0xFF20182F),surface:Color(0xFF261D38),surfaceAlt:Color(0xFF302442),surfaceHigh:Color(0xFF3B2C50),border:Color(0xFF453653),borderStrong:Color(0xFF665078),primary:Color(0xFF8632E6),primaryBright:Color(0xFFA45CF0),primaryDeep:Color(0xFF6824BD),glow:Color(0xFFC08BFA),success:Color(0xFF78B99A),warning:Color(0xFFE2B56D),danger:Color(0xFFE58B9A),info:Color(0xFF82AEE8),textPrimary:Color(0xFFF7F1FF),textSecondary:Color(0xFFD0C2E2),textMuted:Color(0xFFA797BA),gradientColors:[Color(0xFF6824BD),Color(0xFF8632E6),Color(0xFFA45CF0)]);
 static const all=[pastelPink,creamBrown,white,purpleDark];
}
class PersonnelTheme {
 PersonnelTheme._();
 static PersonnelPalette palette=PersonnelPalette.purpleDark;
 static void activate(int index){palette=PersonnelPalette.all[index%PersonnelPalette.all.length];}
 static Color get background=>palette.background;
 static Color get backgroundAlt=>palette.backgroundAlt;
 static Color get surface=>palette.surface;
 static Color get surfaceAlt=>palette.surfaceAlt;
 static Color get surfaceHigh=>palette.surfaceHigh;
 static Color get border=>palette.border;
 static Color get borderStrong=>palette.borderStrong;
 static Color get primary=>palette.primary;
 static Color get primaryBright=>palette.primaryBright;
 static Color get primaryDeep=>palette.primaryDeep;
 static Color get glow=>palette.glow;
 static Color get success=>palette.success;
 static Color get warning=>palette.warning;
 static Color get danger=>palette.danger;
 static Color get info=>palette.info;
 static Color get textPrimary=>palette.textPrimary;
 static Color get textSecondary=>palette.textSecondary;
 static Color get textMuted=>palette.textMuted;
 static LinearGradient get gradient=>palette.gradient;
 static ThemeData get data {
  final p=palette;
  final scheme=ColorScheme.fromSeed(seedColor:p.primary,brightness:p.isDark?Brightness.dark:Brightness.light,primary:p.primary,secondary:p.glow,surface:p.surface,error:p.danger);
  return ThemeData(useMaterial3:true,brightness:p.isDark?Brightness.dark:Brightness.light,colorScheme:scheme,scaffoldBackgroundColor:p.background,canvasColor:p.background,dividerColor:p.border,iconTheme:IconThemeData(color:p.textSecondary,size:22),appBarTheme:AppBarTheme(backgroundColor:p.backgroundAlt,foregroundColor:p.textPrimary,surfaceTintColor:Colors.transparent,elevation:0,centerTitle:true),cardTheme:CardThemeData(color:p.surface,elevation:0,margin:EdgeInsets.zero,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20),side:BorderSide(color:p.border))),inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:p.surfaceAlt,hintStyle:TextStyle(color:p.textMuted),labelStyle:TextStyle(color:p.textSecondary),border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide(color:p.border)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide(color:p.border)),focusedBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide(color:p.primaryBright,width:1.5))),chipTheme:ChipThemeData(backgroundColor:p.surfaceAlt,selectedColor:p.primary.withValues(alpha:.24),side:BorderSide(color:p.border),labelStyle:TextStyle(color:p.textSecondary),shape:const StadiumBorder()),dialogTheme:DialogThemeData(backgroundColor:p.surface,surfaceTintColor:Colors.transparent),bottomSheetTheme:BottomSheetThemeData(backgroundColor:p.surface,surfaceTintColor:Colors.transparent,showDragHandle:true),navigationBarTheme:NavigationBarThemeData(backgroundColor:p.backgroundAlt,indicatorColor:p.surfaceHigh,surfaceTintColor:Colors.transparent,labelTextStyle:WidgetStatePropertyAll(TextStyle(color:p.textSecondary,fontSize:11))));
 }
}
