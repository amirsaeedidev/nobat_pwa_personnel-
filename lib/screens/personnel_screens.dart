// ignore_for_file: deprecated_member_use
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import '../data/personnel_models.dart';
import '../providers/personnel_providers.dart';
import '../theme/personnel_theme.dart';
import '../utils/jalali_date.dart';

typedef AppIconData = List<List<dynamic>>;

/// Single icon renderer for the personnel app.
/// Uses Hugeicons Stroke Rounded and inherits IconTheme color by default.
class AppIcon extends StatelessWidget {
 AppIcon(this.icon,{super.key,this.color,this.size=24,this.strokeWidth=2});
 final AppIconData icon;
 final Color? color;
 final double size;
 final double strokeWidth;
 @override
 Widget build(BuildContext context)=>HugeIcon(
  icon:icon,
  color:color,
  size:size,
  strokeWidth:strokeWidth,
 );
}

Color get bg=>PersonnelTheme.background; Color get ink=>PersonnelTheme.textPrimary; Color get muted=>PersonnelTheme.textSecondary; Color get brown=>PersonnelTheme.primary; Color get bronze=>PersonnelTheme.primaryBright; Color get line=>PersonnelTheme.border; Color get green=>PersonnelTheme.success; Color get red=>PersonnelTheme.danger;
String digits(String s)=>s.replaceAll('0','۰').replaceAll('1','۱').replaceAll('2','۲').replaceAll('3','۳').replaceAll('4','۴').replaceAll('5','۵').replaceAll('6','۶').replaceAll('7','۷').replaceAll('8','۸').replaceAll('9','۹');
String money(int v)=>digits(v.abs().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'),(m)=>','))+' تومان';
String dateText(DateTime d){final j=JalaliDate.fromGregorian(d);return digits(j.year.toString())+'/'+digits(j.month.toString().padLeft(2,'0'))+'/'+digits(j.day.toString().padLeft(2,'0'));}
String monthName(DateTime d)=>digits(JalaliDate.fromGregorian(d).monthLabel);

class PersonnelShell extends StatefulWidget {
 const PersonnelShell({super.key});
 @override State<PersonnelShell> createState() => _PersonnelShellState();
}
class _PersonnelShellState extends State<PersonnelShell> {
 int tab=0;
 late final List<Widget> views=[
  DashboardScreen(onCalendar:()=>select(1),onWallet:()=>openWallet()),
  CalendarScreen(),
  WalletScreen(),
  ToolsScreen(),
 ];
 void select(int value)=>setState(()=>tab=value);
 void openWallet(){Navigator.of(context).push(MaterialPageRoute(builder:(_)=>WalletScreen()));}
 @override Widget build(BuildContext context)=>Scaffold(
  backgroundColor:bg,
  body:SafeArea(bottom:false,child:Column(children:[
   PersonnelTopBar(
    onNotifications:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>NotificationsScreen())),
    onTheme:()=>context.read<PaletteProvider>().next(),
   ),
   Expanded(child:IndexedStack(index:tab,children:views)),
  ])),
  bottomNavigationBar:PersonnelBottomBar(selectedIndex:tab,onSelected:select,onQuickAction:_showQuickAccess),
 );
 void _showQuickAccess(){
  showModalBottomSheet<void>(
   context:context,backgroundColor:PersonnelTheme.surface,
   builder:(sheetContext)=>SafeArea(child:Padding(
    padding:EdgeInsets.fromLTRB(18,8,18,22),
    child:Column(mainAxisSize:MainAxisSize.min,children:[
     Text('دسترسی سریع',style:TextStyle(color:ink,fontSize:17,fontWeight:FontWeight.w800)),
     SizedBox(height:12),
     _QuickAccessTile('تقویم کاری',HugeIcons.strokeRoundedCalendar01,(){Navigator.pop(sheetContext);select(1);}),
     _QuickAccessTile('کیف پول من',HugeIcons.strokeRoundedWallet01,(){Navigator.pop(sheetContext);openWallet();}),
     _QuickAccessTile('درخواست مرخصی',HugeIcons.strokeRoundedBeach,(){Navigator.pop(sheetContext);Navigator.push(context,MaterialPageRoute(builder:(_)=>LeaveScreen()));}),
    ]),
   )),
  );
 }
}

class PersonnelTopBar extends StatelessWidget {
 PersonnelTopBar({super.key,required this.onNotifications,required this.onTheme});
 final VoidCallback onNotifications,onTheme;
 @override Widget build(BuildContext context)=>Padding(
  padding:EdgeInsets.fromLTRB(18,14,18,16),
  child:Row(children:[
   Container(width:48,height:48,decoration:BoxDecoration(shape:BoxShape.circle,gradient:PersonnelTheme.gradient,border:Border.all(color:PersonnelTheme.borderStrong,width:1.2),boxShadow:[BoxShadow(color:PersonnelTheme.glow.withValues(alpha:.28),blurRadius:16)]),child:Icon(Icons.person,color:Colors.white,size:27)),
   SizedBox(width:12),
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text('سلام، آرشکا عزیز',style:TextStyle(color:PersonnelTheme.textPrimary,fontSize:19,fontWeight:FontWeight.w900)),
    SizedBox(height:2),
    Text('به دیتاتایم خوش آمدید',style:TextStyle(color:PersonnelTheme.primaryBright,fontSize:12,fontWeight:FontWeight.w600)),
   ])),
   _GlassAction(icon:HugeIcons.strokeRoundedNotification01,onTap:onNotifications,dot:true),
   SizedBox(width:9),
   _GlassAction(onTap:onTheme,themeIcon:true),
  ]),
 );
}

class _GlassAction extends StatelessWidget {
 _GlassAction({this.icon, required this.onTap, this.dot = false, this.themeIcon = false});
 final AppIconData? icon;
 final VoidCallback onTap;
 final bool dot, themeIcon;
 @override
 Widget build(BuildContext context) => InkWell(
  borderRadius: BorderRadius.circular(30),
  onTap: onTap,
  child: Container(
   width: 44, height: 44,
   decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .035), border: Border.all(color: PersonnelTheme.borderStrong)),
   child: Stack(alignment: Alignment.center, children: [
    themeIcon ? Icon(Icons.palette_outlined,color:PersonnelTheme.textSecondary,size:21) : AppIcon(icon!, color: PersonnelTheme.textSecondary, size: 21),
    if (dot) Positioned(right: 7, top: 7, child: CircleAvatar(radius: 3.5, backgroundColor: PersonnelTheme.primaryBright)),
   ]),
  ),
 );
}

class PersonnelBottomBar extends StatelessWidget {
 PersonnelBottomBar({super.key, required this.selectedIndex, required this.onSelected, required this.onQuickAction});
 final int selectedIndex;
 final ValueChanged<int> onSelected;
 final VoidCallback onQuickAction;

 @override
 Widget build(BuildContext context) => SafeArea(
  top: false,
  child: Padding(
   padding: EdgeInsets.fromLTRB(14, 4, 14, 12),
   child: ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: BackdropFilter(
     filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
     child: Container(
      height: 76,
      decoration: BoxDecoration(
       color: PersonnelTheme.surface.withValues(alpha: .88),
       borderRadius: BorderRadius.circular(28),
       border: Border.all(color: PersonnelTheme.borderStrong.withValues(alpha: .8)),
       boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .24), blurRadius: 22, offset: Offset(0, 8))],
      ),
      child: Row(children: [
       Expanded(child: _NavItem(icon: HugeIcons.strokeRoundedGridView, label: 'بیشتر', selected: selectedIndex == 3, onTap: () => onSelected(3))),
       Expanded(child: _NavItem(icon: HugeIcons.strokeRoundedCalendar01, label: 'تقویم', selected: selectedIndex == 1, onTap: () => onSelected(1))),
       SizedBox(width: 66, child: Center(child: InkWell(
        onTap: onQuickAction,
        borderRadius: BorderRadius.circular(40),
        child: Container(
         width: 60, height: 60,
         decoration: BoxDecoration(shape: BoxShape.circle, gradient: PersonnelTheme.gradient, border: Border.all(color: PersonnelTheme.glow, width: 2), boxShadow: [BoxShadow(color: PersonnelTheme.primary.withValues(alpha: .48), blurRadius: 18, spreadRadius: 1)]),
         child: AppIcon(HugeIcons.strokeRoundedAdd01, color: Colors.white, size: 34),
        ),
       ))),
       Expanded(child: _NavItem(icon: HugeIcons.strokeRoundedWallet01, label: 'کیف پول', selected: selectedIndex == 2, onTap: () => onSelected(2))),
       Expanded(child: _NavItem(icon: HugeIcons.strokeRoundedHome01, label: 'پیشخوان', selected: selectedIndex == 0, onTap: () => onSelected(0))),
      ]),
     ),
    ),
   ),
  ),
 );
}

class _NavItem extends StatelessWidget {
 _NavItem({required this.icon, required this.label, required this.selected, required this.onTap});
 final AppIconData icon;
 final String label;
 final bool selected;
 final VoidCallback onTap;
 @override
 Widget build(BuildContext context) => InkWell(
  onTap: onTap,
  child: Padding(
   padding: EdgeInsets.symmetric(vertical: 7),
   child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Container(
     width: 36, height: 34,
     decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(15),
      gradient: selected ? PersonnelTheme.gradient : null,
     ),
     child: Center(child: AppIcon(icon, color: selected ? Colors.white : PersonnelTheme.textMuted, size: 21)),
    ),
    SizedBox(height: 2),
    Text(label, maxLines: 1, style: TextStyle(fontSize: 10, fontWeight: selected ? FontWeight.w800 : FontWeight.w500, color: selected ? PersonnelTheme.primaryBright : PersonnelTheme.textMuted)),
   ]),
  ),
 );
}

class _QuickAccessTile extends StatelessWidget {
 _QuickAccessTile(this.title, this.icon, this.onTap);
 final String title;
 final AppIconData icon;
 final VoidCallback onTap;
 @override
 Widget build(BuildContext context) => ListTile(
  onTap: onTap,
  leading: AppIcon(icon, color: PersonnelTheme.primaryBright),
  title: Text(title, style: TextStyle(color: PersonnelTheme.textPrimary)),
  trailing: AppIcon(HugeIcons.strokeRoundedArrowLeft01, color: PersonnelTheme.textMuted),
 );
}

class DashboardScreen extends StatelessWidget {
 DashboardScreen({super.key,this.onCalendar,this.onWallet});
 final VoidCallback? onCalendar,onWallet;
 @override Widget build(BuildContext context)=>Consumer2<DashboardProvider,NoticeProvider>(builder:(context,p,n,_) {
  final today=p.today;
  final receipts=p.repo.transactions.where((t)=>t.kind=='income').length;
  return ListView(padding:EdgeInsets.fromLTRB(16,4,16,24),children:[
   _DailySummaryCard(income:money(p.income),appointments:digits(today.length.toString()),receipts:digits(receipts.toString()),onAppointments:onCalendar??(){},onReceipts:onWallet??(){}),
   SizedBox(height:20),
   _SectionTitle('رزروهای امروز',onTap:onCalendar),
   SizedBox(height:10),
   InkWell(borderRadius:BorderRadius.circular(22),onTap:onCalendar,child:CardBox(child:Row(children:[
    Container(width:76,height:76,decoration:BoxDecoration(shape:BoxShape.circle,gradient:PersonnelTheme.gradient,border:Border.all(color:PersonnelTheme.glow,width:1.5),boxShadow:[BoxShadow(color:PersonnelTheme.glow.withValues(alpha:.24),blurRadius:15)]),child:Icon(Icons.person,color:Colors.white,size:42)),
    SizedBox(width:14),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Text('نوبت‌های امروز',style:TextStyle(color:ink,fontSize:17,fontWeight:FontWeight.w900)),
     SizedBox(height:4),
     Text('مشاهده جزئیات رزروها',style:TextStyle(color:PersonnelTheme.primaryBright,fontSize:13)),
    ])),
    Icon(Icons.chevron_left,color:PersonnelTheme.primaryBright,size:30),
   ]))),
   SizedBox(height:22),
   _SectionTitle('برنامه امروز',trailing:digits(today.length.toString())+' نوبت'),
   SizedBox(height:10),
   if(today.isEmpty)Empty('برای امروز نوبتی ثبت نشده است'),
   ...today.map((booking)=>_TodayAppointmentTile(booking:booking)),
   SizedBox(height:8),
   Row(children:[
    Expanded(child:InkWell(onTap:onWallet,child:StatCard('کیف پول و درآمد','مشاهده جزئیات',HugeIcons.strokeRoundedWallet01))),
    SizedBox(width:9),
    Expanded(child:InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>NotificationsScreen())),child:StatCard('اعلان‌ها',digits(n.unread.toString())+' خوانده‌نشده',HugeIcons.strokeRoundedNotification01))),
   ]),
  ]);
 });
}

class _DailySummaryCard extends StatelessWidget {
 const _DailySummaryCard({required this.income,required this.appointments,required this.receipts,required this.onAppointments,required this.onReceipts});
 final String income,appointments,receipts;final VoidCallback onAppointments,onReceipts;
 @override Widget build(BuildContext context)=>CardBox(child:Column(children:[
  Row(children:[Expanded(child:Text('آمار امروز',style:TextStyle(color:PersonnelTheme.textPrimary,fontSize:20,fontWeight:FontWeight.w900))),Icon(Icons.bar_chart_rounded,color:PersonnelTheme.primaryBright,size:30)]),
  SizedBox(height:12),
  TweenAnimationBuilder<double>(tween:Tween(begin:0,end:1),duration:Duration(milliseconds:850),curve:Curves.easeOutCubic,builder:(context,v,_)=>Text(income,textAlign:TextAlign.center,style:TextStyle(color:PersonnelTheme.textPrimary,fontSize:32,fontWeight:FontWeight.w900,letterSpacing:1))),
  SizedBox(height:16),
  Row(children:[
   Expanded(child:_SummaryMetric(icon:HugeIcons.strokeRoundedReceipt,label:'رسید دریافت',value:receipts,onTap:onReceipts)),
   SizedBox(width:10),
   Expanded(child:_SummaryMetric(icon:HugeIcons.strokeRoundedCalendar01,label:'نوبت امروز',value:appointments,onTap:onAppointments)),
  ]),
 ]));
}

class _SummaryMetric extends StatelessWidget {
 const _SummaryMetric({required this.icon,required this.label,required this.value,required this.onTap});
 final AppIconData icon;final String label,value;final VoidCallback onTap;
 @override Widget build(BuildContext context)=>InkWell(onTap:onTap,borderRadius:BorderRadius.circular(18),child:Container(
  padding:EdgeInsets.symmetric(horizontal:10,vertical:12),
  decoration:BoxDecoration(color:PersonnelTheme.surfaceAlt.withValues(alpha:.8),borderRadius:BorderRadius.circular(18),border:Border.all(color:PersonnelTheme.border)),
  child:Row(children:[
   Container(width:42,height:42,decoration:BoxDecoration(gradient:PersonnelTheme.gradient,borderRadius:BorderRadius.circular(13),boxShadow:[BoxShadow(color:PersonnelTheme.glow.withValues(alpha:.25),blurRadius:10)]),child:AppIcon(icon,color:Colors.white,size:23)),
   SizedBox(width:9),
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    TweenAnimationBuilder<double>(tween:Tween(begin:0,end:double.tryParse(value.replaceAll('٬','').replaceAll(',',''))??0),duration:Duration(milliseconds:700),builder:(context,v,_)=>Text(digits(v.round().toString()),style:TextStyle(color:PersonnelTheme.textPrimary,fontSize:21,fontWeight:FontWeight.w900))),
    Text(label,style:TextStyle(color:PersonnelTheme.textSecondary,fontSize:11),maxLines:1,overflow:TextOverflow.ellipsis),
   ])),
  ]),
 ));
}

class _SectionTitle extends StatelessWidget {
 const _SectionTitle(this.title,{this.trailing,this.onTap});
 final String title;final String? trailing;final VoidCallback? onTap;
 @override Widget build(BuildContext context)=>Row(children:[
  Container(width:4,height:26,decoration:BoxDecoration(color:PersonnelTheme.primaryBright,borderRadius:BorderRadius.circular(4),boxShadow:[BoxShadow(color:PersonnelTheme.glow.withValues(alpha:.45),blurRadius:8)])),
  SizedBox(width:9),
  Expanded(child:Text(title,style:TextStyle(color:PersonnelTheme.textPrimary,fontSize:19,fontWeight:FontWeight.w900))),
  if(trailing!=null)Text(trailing!,style:TextStyle(color:PersonnelTheme.primaryBright,fontSize:12)),
  if(onTap!=null)IconButton(onPressed:onTap,icon:Icon(Icons.chevron_left,color:PersonnelTheme.primaryBright)),
 ]);
}

class _TodayAppointmentTile extends StatelessWidget {
 const _TodayAppointmentTile({required this.booking});
 final Booking booking;
 @override Widget build(BuildContext context)=>CardBox(child:Row(children:[
  Container(width:58,height:58,decoration:BoxDecoration(shape:BoxShape.circle,gradient:PersonnelTheme.gradient,border:Border.all(color:PersonnelTheme.glow,width:1.5)),child:Icon(Icons.person,color:Colors.white,size:31)),
  SizedBox(width:11),
  Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Text(booking.customer,style:TextStyle(color:PersonnelTheme.textPrimary,fontSize:15,fontWeight:FontWeight.w900)),
   SizedBox(height:4),
   Row(children:[Icon(Icons.content_cut,color:PersonnelTheme.primaryBright,size:16),SizedBox(width:5),Expanded(child:Text(booking.service,style:TextStyle(color:PersonnelTheme.textSecondary,fontSize:12),maxLines:1,overflow:TextOverflow.ellipsis))]),
  ])),
  Container(width:1,height:48,color:PersonnelTheme.border),
  SizedBox(width:10),
  Column(children:[
   Text(booking.time,style:TextStyle(color:PersonnelTheme.textPrimary,fontSize:17,fontWeight:FontWeight.w900)),
   SizedBox(height:5),
   OutlinedButton(onPressed:()=>showBookingMenu(context,context.read<CalendarProvider>(),booking),style:OutlinedButton.styleFrom(foregroundColor:PersonnelTheme.primaryBright,side:BorderSide(color:PersonnelTheme.primaryBright,width:1.2),padding:EdgeInsets.symmetric(horizontal:14,vertical:4),minimumSize:Size(0,32),shape:StadiumBorder()),child:Text('لغو',style:TextStyle(fontSize:12,fontWeight:FontWeight.w800))),
  ]),
 ]));
}

class CalendarScreen extends StatefulWidget { CalendarScreen({super.key}); @override State<CalendarScreen> createState()=>_CalendarScreenState(); }
class _CalendarScreenState extends State<CalendarScreen> { BookingStatus? filter; @override Widget build(BuildContext context)=>Consumer<CalendarProvider>(builder:(context,p,_) { final jm=JalaliDate.fromGregorian(p.month); final first=JalaliDate(jm.year,jm.month,1).toGregorian(); final offset=(first.weekday+1)%7; final today=JalaliDate.fromGregorian(DateTime.now()); final selected=JalaliDate.fromGregorian(p.selected); final start=first.subtract(Duration(days:offset)); final days=List.generate(42,(i)=>start.add(Duration(days:i))); final filtered=p.dayBookings.where((b)=>filter==null||b.status==filter).toList(); final slots=List.generate(19,(i)=>TimeOfDay(hour:9+i~/2,minute:i.isEven?0:30)).where((t)=>t.hour<18||(t.hour==18&&t.minute==0)).toList(); final booked=p.dayBookings.map((b)=>timeKeyFromString(b.time)).toSet(); final free=slots.where((t)=>!booked.contains(timeKey(t))).length; return ListView(padding:EdgeInsets.all(16),children:[ Header('تقویم کاری','برنامه شخصی و نوبت‌های من'), CardBox(child:Column(children:[ Row(children:[IconButton(onPressed:()=>p.moveMonth(-1),icon:AppIcon(HugeIcons.strokeRoundedChevronRight)),Expanded(child:Column(children:[Text(jm.monthLabel,style:TextStyle(fontSize:19,fontWeight:FontWeight.w900)),Text('تقویم شمسی',style:TextStyle(color:muted,fontSize:11))])),IconButton(onPressed:()=>p.moveMonth(1),icon:AppIcon(HugeIcons.strokeRoundedChevronLeft))]), SizedBox(height:12), Row(children:JalaliDate.weekDays.map((w)=>Expanded(child:Center(child:Text(w.substring(0,1),style:TextStyle(color:muted,fontSize:11))))).toList()), SizedBox(height:8), GridView.builder(shrinkWrap:true,physics:NeverScrollableScrollPhysics(),gridDelegate:SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:7,mainAxisSpacing:5,crossAxisSpacing:4),itemCount:42,itemBuilder:(context,i){final d=days[i];final j=JalaliDate.fromGregorian(d);final inMonth=j.year==jm.year&&j.month==jm.month;final chosen=d.year==p.selected.year&&d.month==p.selected.month&&d.day==p.selected.day;final isToday=j.year==today.year&&j.month==today.month&&j.day==today.day;final has=p.onDate(d).isNotEmpty;return AnimatedContainer(duration:Duration(milliseconds:220),decoration:BoxDecoration(gradient:chosen?PersonnelTheme.gradient:null,color:chosen?null:(isToday?PersonnelTheme.primary.withValues(alpha:.15):Colors.white.withValues(alpha:.02)),borderRadius:BorderRadius.circular(12),border:Border.all(color:chosen?PersonnelTheme.glow:isToday?PersonnelTheme.primaryBright:PersonnelTheme.border)),child:InkWell(borderRadius:BorderRadius.circular(12),onTap:()=>p.choose(d),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(digits(j.day.toString()),style:TextStyle(color:chosen?Colors.white:inMonth?ink:muted.withValues(alpha:.35),fontWeight:chosen||isToday?FontWeight.w900:FontWeight.normal)),SizedBox(height:3),Container(width:has?12:4,height:3,decoration:BoxDecoration(color:has?(chosen?Colors.white:PersonnelTheme.primaryBright):Colors.transparent,borderRadius:BorderRadius.circular(4)))])));}), Row(children:[Text('• امروز',style:TextStyle(color:PersonnelTheme.glow,fontSize:11)),Spacer(),TextButton(onPressed:()=>p.choose(DateTime.now()),child:Text('رفتن به امروز'))])])), SizedBox(height:8), CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('برنامه روز '+selected.label,style:TextStyle(fontSize:17,fontWeight:FontWeight.w900)),SizedBox(height:10),Row(children:[Expanded(child:_AnimatedCalendarStat(title:'ساعت آزاد',value:free,color:PersonnelTheme.success)),SizedBox(width:8),Expanded(child:_AnimatedCalendarStat(title:'نوبت رزروشده',value:p.dayBookings.length,color:PersonnelTheme.warning))]),SizedBox(height:12),Wrap(spacing:6,runSpacing:6,children:slots.map((t){final busy=booked.contains(timeKey(t));final c=busy?PersonnelTheme.danger:PersonnelTheme.success;return Container(width:62,padding:EdgeInsets.symmetric(vertical:8),decoration:BoxDecoration(color:c.withValues(alpha:.1),borderRadius:BorderRadius.circular(10)),child:Column(children:[Text(digits(timeKey(t)),style:TextStyle(color:c,fontWeight:FontWeight.bold,fontSize:11)),Text(busy?'رزرو':'آزاد',style:TextStyle(color:c,fontSize:9))]));}).toList())])), Heading('نوبت‌های روز',right:digits(filtered.length.toString())+' مورد'),Wrap(spacing:6,children:[ChoiceChip(label:Text('همه'),selected:filter==null,onSelected:(_)=>setState(()=>filter=null)),...BookingStatus.values.map((st)=>ChoiceChip(label:Text(statusLabel(st)),selected:filter==st,onSelected:(_)=>setState(()=>filter=st)))]),if(filtered.isEmpty)Empty('برای این تاریخ نوبتی ثبت نشده است'),...filtered.map((b)=>BookingCard(b,action:()=>showBookingMenu(context,p,b),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>BookingDetailScreen(booking:b,provider:p))))) ]); }); }
class _AnimatedCalendarStat extends StatelessWidget { _AnimatedCalendarStat({required this.title,required this.value,required this.color}); final String title;final int value;final Color color; @override Widget build(BuildContext context)=>Container(padding:EdgeInsets.all(12),decoration:BoxDecoration(color:color.withValues(alpha:.1),borderRadius:BorderRadius.circular(14),border:Border.all(color:color.withValues(alpha:.25))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[TweenAnimationBuilder<double>(tween:Tween(begin:0,end:value.toDouble()),duration:Duration(milliseconds:650),curve:Curves.easeOutCubic,builder:(context,v,_)=>Text(digits(v.round().toString()),style:TextStyle(color:color,fontSize:20,fontWeight:FontWeight.w900))),Text(title,style:TextStyle(color:muted,fontSize:10))])); }
String statusLabel(BookingStatus s)=>switch(s){BookingStatus.pending=>'در انتظار',BookingStatus.confirmed=>'تأییدشده',BookingStatus.completed=>'انجام‌شده',BookingStatus.cancelled=>'لغوشده'};
String toEnglishDigits(String value)=>value.replaceAll('۰','0').replaceAll('۱','1').replaceAll('۲','2').replaceAll('۳','3').replaceAll('۴','4').replaceAll('۵','5').replaceAll('۶','6').replaceAll('۷','7').replaceAll('۸','8').replaceAll('۹','9');
String timeKey(TimeOfDay t)=>t.hour.toString().padLeft(2,'0')+':'+t.minute.toString().padLeft(2,'0');
String timeKeyFromString(String value){final parts=toEnglishDigits(value).split(':');if(parts.length<2)return value;return parts[0].padLeft(2,'0')+':'+parts[1].padLeft(2,'0');}
String requestStatusLabel(BookingRequestStatus s)=>switch(s){BookingRequestStatus.pending=>'در انتظار تأیید مدیر',BookingRequestStatus.approved=>'تأیید شده',BookingRequestStatus.rejected=>'رد شده'};
class BookingDetailScreen extends StatelessWidget{
 BookingDetailScreen({super.key,required this.booking,required this.provider});
 final Booking booking;final CalendarProvider provider;
 @override Widget build(BuildContext context)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:Text('جزئیات نوبت')),body:ListView(padding:EdgeInsets.all(16),children:[
  CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Row(children:[Expanded(child:Text(booking.customer,style:TextStyle(fontSize:19,fontWeight:FontWeight.bold))),StateTag(statusLabel(booking.status),booking.status==BookingStatus.pending?bronze:booking.status==BookingStatus.completed?green:booking.status==BookingStatus.cancelled?red:brown)]),
   SizedBox(height:12),ListTile(contentPadding:EdgeInsets.zero,leading:AppIcon(HugeIcons.strokeRoundedFlower01,color:bronze),title:Text('خدمت'),subtitle:Text(booking.service)),
   ListTile(contentPadding:EdgeInsets.zero,leading:AppIcon(HugeIcons.strokeRoundedCalendar01,color:bronze),title:Text('تاریخ'),subtitle:Text(dateText(booking.date))),
   ListTile(contentPadding:EdgeInsets.zero,leading:AppIcon(HugeIcons.strokeRoundedClock01,color:bronze),title:Text('ساعت'),subtitle:Text(booking.time)),
   ListTile(contentPadding:EdgeInsets.zero,leading:AppIcon(HugeIcons.strokeRoundedMoney01,color:bronze),title:Text('مبلغ'),subtitle:Text(money(booking.price))),
   if(booking.note.isNotEmpty)ListTile(contentPadding:EdgeInsets.zero,leading:AppIcon(HugeIcons.strokeRoundedNote,color:bronze),title:Text('یادداشت'),subtitle:Text(booking.note))
  ])),
  if(booking.requestType!=null)CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Heading('درخواست پرسنل'),
   StateTag(booking.requestStatus==BookingRequestStatus.pending?'در انتظار تأیید مدیر':booking.requestStatus==BookingRequestStatus.approved?'تأیید مدیر':'رد درخواست',booking.requestStatus==BookingRequestStatus.pending?bronze:booking.requestStatus==BookingRequestStatus.approved?green:red),
   SizedBox(height:8),Text(booking.requestType==BookingRequestType.move?'درخواست تغییر زمان':'درخواست لغو نوبت',style:TextStyle(fontWeight:FontWeight.bold)),
   if(booking.requestDate!=null)Text('زمان پیشنهادی: '+dateText(booking.requestDate!)+' • '+(booking.requestTime??'')),
   if(booking.requestNote.isNotEmpty)Text('توضیحات: '+booking.requestNote)
  ])),
  SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>showBookingMenu(context,provider,booking),icon:AppIcon(HugeIcons.strokeRoundedCalendarAdd01),label:Text('درخواست تغییر یا لغو')))
 ]));
}
Future<void> showBookingMenu(BuildContext context,CalendarProvider p,Booking b) async{
 final choice=await showModalBottomSheet<String>(context:context,builder:(ctx)=>SafeArea(child:Wrap(children:[
  ListTile(leading:AppIcon(HugeIcons.strokeRoundedCalendarAdd01),title:Text('درخواست تغییر تاریخ و ساعت'),onTap:()=>Navigator.pop(ctx,'move')),
  ListTile(leading:AppIcon(HugeIcons.strokeRoundedCancel01,color:red),title:Text('درخواست لغو نوبت'),onTap:()=>Navigator.pop(ctx,'cancel'))
 ])));
 if(choice=='move'&&context.mounted){
  DateTime selectedDate=b.date;TimeOfDay selectedTime=TimeOfDay(hour:int.tryParse(toEnglishDigits(b.time).split(':').first)??9,minute:int.tryParse(toEnglishDigits(b.time).split(':').last)??0);
  final date=await showDatePicker(context:context,initialDate:selectedDate,firstDate:DateTime.now().subtract(Duration(days:1)),lastDate:DateTime.now().add(Duration(days:365)));
  if(date==null||!context.mounted)return;
  final time=await showTimePicker(context:context,initialTime:selectedTime);
  if(time==null||!context.mounted)return;
  final noteController=TextEditingController();
  final note=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(title:Text('توضیحات درخواست تغییر'),content:TextField(controller:noteController,maxLines:3,decoration:InputDecoration(hintText:'دلیل یا توضیح (اختیاری)')),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:Text('انصراف')),FilledButton(onPressed:()=>Navigator.pop(ctx,noteController.text),child:Text('ثبت درخواست'))]));
  noteController.dispose();if(note==null)return;
  p.requestMove(b,date,time.format(context),note);
  if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('درخواست تغییر برای مدیر ارسال شد (نمونه)')));
 }else if(choice=='cancel'&&context.mounted){
  final controller=TextEditingController();
  final note=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(title:Text('درخواست لغو نوبت'),content:TextField(controller:controller,maxLines:3,decoration:InputDecoration(hintText:'دلیل لغو را بنویسید')),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:Text('بازگشت')),FilledButton(onPressed:()=>Navigator.pop(ctx,controller.text),child:Text('ارسال'))]));
  controller.dispose();if(note==null||note.trim().isEmpty)return;
  p.requestCancel(b,note.trim());
  if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('درخواست لغو برای مدیر ارسال شد (نمونه)')));
 }
}
class WalletScreen extends StatefulWidget{WalletScreen({super.key});@override State<WalletScreen> createState()=>_WalletScreenState();}
class _WalletScreenState extends State<WalletScreen>{
 @override Widget build(BuildContext context)=>Consumer<WalletProvider>(builder:(context,p,_)=>ListView(padding:EdgeInsets.all(16),children:[
 Header('کیف پول من','درآمد، کسورات و درخواست تسویه'),
 HeroCard('مانده قابل تسویه',money(p.balance),'جمع خالص تراکنش‌های Mock',[('درآمد خالص',money(p.netIncome),HugeIcons.strokeRoundedTrendingUp),('تسویه‌ها',digits(p.settlements.length.toString()),HugeIcons.strokeRoundedReceipt)]),
 SizedBox(height:10),
 GridView.count(shrinkWrap:true,physics:NeverScrollableScrollPhysics(),crossAxisCount:2,childAspectRatio:1.9,crossAxisSpacing:8,mainAxisSpacing:8,children:[
 StatCard('درآمد ناخالص',money(p.gross),HugeIcons.strokeRoundedMoney01),
 StatCard('پورسانت',money(p.commission),HugeIcons.strokeRoundedPercent),
 StatCard('کسورات',money(p.deductions),HugeIcons.strokeRoundedMinusSignCircle),
 StatCard('دریافتی خالص',money(p.netIncome),HugeIcons.strokeRoundedWallet01)
 ]),
 SizedBox(height:12),
 CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Heading('نمودار درآمد',right:p.period==0?'هفتگی':'ماهانه'),
 SegmentedButton<int>(segments:[ButtonSegment(value:0,label:Text('هفتگی')),ButtonSegment(value:1,label:Text('ماهانه'))],selected:{p.period},onSelectionChanged:(v)=>p.setPeriod(v.first)),
 SizedBox(height:10),
 SizedBox(height:220,child:IncomeChart(monthly:p.period==1))
 ])),
 SizedBox(height:12),
 CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Heading('درخواست تسویه'),
 Text('موجودی قابل درخواست: '+money(p.balance),style:TextStyle(color:muted)),
 SizedBox(height:8),
 SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>showSettlementRequest(context,p),icon:AppIcon(HugeIcons.strokeRoundedInvoice),label:Text('ثبت درخواست تسویه')))
 ])),
 SizedBox(height:12),
 Heading('تراکنش‌ها'),
 Wrap(spacing:5,children:['همه','واریزی','برداشت'].asMap().entries.map((e)=>ChoiceChip(label:Text(e.value),selected:p.filter==e.key,onSelected:(_)=>p.setFilter(e.key))).toList()),
 ...p.transactions.map((e)=>CardBox(child:ListTile(leading:CircleAvatar(backgroundColor:e.net>=0?green.withValues(alpha:.12):red.withValues(alpha:.12),child:AppIcon(e.net>=0?HugeIcons.strokeRoundedArrowDown01:HugeIcons.strokeRoundedArrowUp01,color:e.net>=0?green:red)),title:Text(e.title),subtitle:Text(e.date+' • '+e.kind),trailing:Text((e.net>=0?'+':'−')+money(e.net),style:TextStyle(color:e.net>=0?green:red,fontWeight:FontWeight.bold)),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>TransactionDetailScreen(entry:e)))))),
 SizedBox(height:12),
 Heading('تسویه‌ها',right:digits(p.settlements.length.toString())+' مورد'),
 ...p.settlements.map((e)=>CardBox(child:ListTile(title:Text('تسویه '+money(e.amount)),subtitle:Text(e.date+' • '+settlementLabel(e.status)),trailing:StateTag(settlementLabel(e.status),settlementColor(e.status)),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SettlementDetailScreen(entry:e)))))),
 ]));
}
Future<void> showWalletDateRange(BuildContext context,WalletProvider p)async{
 final picked=await showDateRangePicker(context:context,firstDate:DateTime(1400),lastDate:DateTime(1500),initialDateRange:p.from!=null&&p.to!=null?DateTimeRange(start:p.from!,end:p.to!):null);
 if(picked!=null)p.setDateRange(picked.start,picked.end);
}
class IncomeChart extends StatelessWidget{
 IncomeChart({super.key,required this.monthly});final bool monthly;
 @override Widget build(BuildContext context){
 final values=monthly?[1.1,2.1,1.4,2.7,1.8,3.2,2.4,3.7,2.8,3.1,2.5,4.0]:[.4,.8,1.2,.7,1.6,1.1,2.0];
 return Column(children:[
 SizedExpandedChart(values:values,labels:monthly?['ف','ا','خ','ت','م','ش','م','آ','آ','د','ب','ا']:['ش','ی','د','س','چ','پ','ج']),
 Text(monthly?'نمای درآمد ۱۲ ماه نمونه':'درآمد روزانه هفته',style:TextStyle(fontSize:11,color:muted))
 ]);
 }
}
class SizedExpandedChart extends StatelessWidget{
 SizedExpandedChart({super.key,required this.values,required this.labels});final List<double> values;final List<String> labels;
 @override Widget build(BuildContext context)=>SizedBox(height:180,child:Row(crossAxisAlignment:CrossAxisAlignment.end,children:List.generate(values.length,(i)=>Expanded(child:Padding(padding:EdgeInsets.symmetric(horizontal:3),child:Column(mainAxisAlignment:MainAxisAlignment.end,children:[Text(values[i].toStringAsFixed(1),style:TextStyle(fontSize:9,color:muted)),Container(height:values[i]*42,decoration:BoxDecoration(color:bronze,borderRadius:BorderRadius.circular(5))),SizedBox(height:5),Text(labels[i],style:TextStyle(fontSize:10))]))))));
}
class TransactionDetailScreen extends StatelessWidget {
 TransactionDetailScreen({super.key,required this.entry});
 final WalletTransaction entry;

 @override
 Widget build(BuildContext context)=>Scaffold(
  backgroundColor:bg,
  appBar:AppBar(title:Text('جزئیات تراکنش')),
  body:ListView(
   padding:EdgeInsets.all(16),
   children:[
    CardBox(
     child:Column(
      crossAxisAlignment:CrossAxisAlignment.start,
      children:[
       Heading(entry.title,right:entry.kind),
       SizedBox(height:12),
       detailRow('تاریخ',entry.date),
       detailRow('درآمد ناخالص',money(entry.gross)),
       detailRow('پورسانت',money(entry.commission)),
       detailRow('کسورات',money(entry.deductions)),
       detailRow('دریافتی خالص',(entry.net>=0?'+':'−')+money(entry.net)),
       if(entry.note.isNotEmpty)detailRow('توضیحات',entry.note),
      ],
     ),
    ),
   ],
  ),
 );
}
Widget detailRow(String title,String value)=>Padding(padding:EdgeInsets.symmetric(vertical:8),child:Row(children:[Expanded(child:Text(title,style:TextStyle(color:muted))),Text(value,style:TextStyle(fontWeight:FontWeight.w700))]));
String settlementLabel(SettlementStatus s)=>switch(s){SettlementStatus.pending=>'در انتظار بررسی',SettlementStatus.approved=>'تأیید شده',SettlementStatus.paid=>'پرداخت شده',SettlementStatus.rejected=>'رد شده'};
Color settlementColor(SettlementStatus s)=>s==SettlementStatus.paid?green:s==SettlementStatus.rejected?red:bronze;
class SettlementDetailScreen extends StatelessWidget {
 SettlementDetailScreen({super.key,required this.entry});
 final SettlementRequest entry;

 @override
 Widget build(BuildContext context)=>Scaffold(
  backgroundColor:bg,
  appBar:AppBar(title:Text('جزئیات تسویه')),
  body:ListView(
   padding:EdgeInsets.all(16),
   children:[
    CardBox(
     child:Column(
      crossAxisAlignment:CrossAxisAlignment.start,
      children:[
       Heading('درخواست تسویه'),
       StateTag(settlementLabel(entry.status),settlementColor(entry.status)),
       SizedBox(height:12),
       detailRow('مبلغ درخواست',money(entry.amount)),
       detailRow('تاریخ ثبت',entry.date),
       detailRow('وضعیت',settlementLabel(entry.status)),
       detailRow('توضیحات',entry.note),
       if(entry.managerNote.isNotEmpty)detailRow('پیام مدیر',entry.managerNote),
      ],
     ),
    ),
   ],
  ),
 );
}
Future<void> showSettlementRequest(BuildContext context,WalletProvider p)async{
 final amountController=TextEditingController();final noteController=TextEditingController();
 final result=await showDialog<(int,String)>(context:context,builder:(ctx)=>AlertDialog(title:Text('درخواست تسویه'),content:Column(mainAxisSize:MainAxisSize.min,children:[Text('موجودی قابل درخواست: '+money(p.balance)),TextField(controller:amountController,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:'مبلغ تسویه (تومان)')),TextField(controller:noteController,maxLines:2,decoration:InputDecoration(labelText:'توضیحات'))]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:Text('انصراف')),FilledButton(onPressed:(){final a=int.tryParse(amountController.text.replaceAll(',',''));if(a!=null&&a>0&&a<=p.balance)Navigator.pop(ctx,(a,noteController.text));},child:Text('ثبت'))]));
 amountController.dispose();noteController.dispose();if(result==null)return;
 p.requestSettlement(result.$1,result.$2);if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('درخواست تسویه ثبت شد (Mock)')));
}
class ToolsScreen extends StatelessWidget{
 ToolsScreen({super.key});
 @override Widget build(BuildContext context)=>ListView(padding:EdgeInsets.all(16),children:[
  Header('آرشکا','پروفایل پرسنل'),
  CardBox(child:Padding(padding:EdgeInsets.all(14),child:Row(children:[
   CircleAvatar(radius:27,backgroundColor:PersonnelTheme.surfaceHigh,child:AppIcon(HugeIcons.strokeRoundedUser,color:PersonnelTheme.primaryBright,size:27)),
   SizedBox(width:12),
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text('آرشکا',style:TextStyle(fontWeight:FontWeight.bold,fontSize:17)),
    Text('پرسنل',style:TextStyle(color:muted,fontSize:12)),
   ])),
   StateTag('فعال',PersonnelTheme.success),
  ]))),
  SizedBox(height:10),
  ToolLink(HugeIcons.strokeRoundedInbox,'تاریخچه نوبت مشتریان','همه نوبت‌ها با فیلتر تأیید، رد و تکمیل‌شده',CustomerRequestsScreen()),
  ToolLink(HugeIcons.strokeRoundedBeach,'درخواست مرخصی','ثبت درخواست و سوابق',LeaveScreen()),
  ToolLink(HugeIcons.strokeRoundedUserGroup,'مشتریان من','مشتریان و سوابق مراجعه',CustomersScreen()),
  ToolLink(HugeIcons.strokeRoundedNotification01,'اعلان‌ها','پیام‌ها و اطلاعیه‌ها',NotificationsScreen()),
  ToolLink(HugeIcons.strokeRoundedClock01,'ساعت کاری','برنامه هفتگی و درخواست تغییر شیفت',HoursScreen()),
  ToolLink(HugeIcons.strokeRoundedWallet01,'کیف پول و گزارش','درآمد، پرداخت و تسویه',WalletScreen()),
 ]);
}

class CustomerRequestsScreen extends StatefulWidget {
 CustomerRequestsScreen({super.key});
 @override
 State<CustomerRequestsScreen> createState()=>_CustomerRequestsScreenState();
}

class _CustomerRequestsScreenState extends State<CustomerRequestsScreen> {
 int filter=0;

 @override
 Widget build(BuildContext context)=>Consumer<DashboardProvider>(
  builder:(context,provider,_) {
   final items=provider.repo.bookings.where((booking) {
    if(filter==0)return true;
    if(filter==1)return booking.status==BookingStatus.pending;
    if(filter==2)return booking.status==BookingStatus.confirmed;
    if(filter==3)return booking.status==BookingStatus.cancelled;
    return booking.status==BookingStatus.completed;
   }).toList();

   return Scaffold(
    backgroundColor:bg,
    appBar:AppBar(
     title:Text('تاریخچه نوبت مشتریان'),
     actions:[Padding(padding:EdgeInsets.all(12),child:Center(child:Text(digits(provider.requests.toString()+' جدید'))))],
    ),
    body:Column(children:[
     Padding(
      padding:EdgeInsets.symmetric(horizontal:12,vertical:8),
      child:SingleChildScrollView(scrollDirection:Axis.horizontal,child:SegmentedButton<int>(
       segments:[
        ButtonSegment(value:0,label:Text('همه')),
        ButtonSegment(value:1,label:Text('در انتظار')),
        ButtonSegment(value:2,label:Text('تأیید شد')),
        ButtonSegment(value:3,label:Text('رد شد')),
        ButtonSegment(value:4,label:Text('تکمیل شد')),
       ],
       selected:{filter},
       onSelectionChanged:(values)=>setState(()=>filter=values.first),
      )),
     ),
     Expanded(
      child:items.isEmpty
       ? Center(child:Empty('درخواستی در این بخش نیست'))
       : ListView.builder(
          padding:EdgeInsets.all(12),
          itemCount:items.length,
          itemBuilder:(context,index) {
           final booking=items[index];
           return Padding(
            padding:EdgeInsets.only(bottom:10),
            child:Dismissible(
             key:ValueKey('req-${booking.id}'),
             direction:filter==1?DismissDirection.horizontal:DismissDirection.none,
             background:SwipeBg(true),
             secondaryBackground:SwipeBg(false),
             confirmDismiss:(direction) async {
              if(filter!=1)return false;
              final accepted=direction==DismissDirection.startToEnd;
              final confirmed=await showDialog<bool>(
               context:context,
               builder:(dialogContext)=>AlertDialog(
                title:Text(accepted?'پذیرش درخواست؟':'رد درخواست؟'),
                content:Text('درخواست ${booking.customer} • ${booking.service}'),
                actions:[
                 TextButton(onPressed:()=>Navigator.pop(dialogContext,false),child:Text('بازگشت')),
                 FilledButton(onPressed:()=>Navigator.pop(dialogContext,true),child:Text(accepted?'قبول':'رد')),
                ],
               ),
              );
              if(confirmed==true) {
               provider.respond(booking.id,accepted);
               if(context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                 SnackBar(content:Text(accepted?'درخواست پذیرفته شد':'درخواست رد شد')),
                );
               }
              }
              return false;
             },
             child:RequestDetailCard(
              booking:booking,
              onTap:()=>Navigator.push(
               context,
               MaterialPageRoute(builder:(_)=>CustomerRequestDetailScreen(booking:booking)),
              ),
             ),
            ),
           );
          },
         ),
     ),
    ]),
   );
  },
 );
}

class RequestDetailCard extends StatelessWidget {
 RequestDetailCard({super.key,required this.booking,required this.onTap});
 final Booking booking;
 final VoidCallback onTap;

 @override
 Widget build(BuildContext context)=>CardBox(
  child:InkWell(
   onTap:onTap,
   child:Row(children:[
    CircleAvatar(
     backgroundColor:PersonnelTheme.surfaceHigh,
     child:AppIcon(HugeIcons.strokeRoundedUser,color:brown),
    ),
    SizedBox(width:10),
    Expanded(
     child:Column(
      crossAxisAlignment:CrossAxisAlignment.start,
      children:[
       Text(booking.customer,style:TextStyle(fontWeight:FontWeight.bold)),
       Text(booking.service,style:TextStyle(color:muted)),
       Text('${dateText(booking.date)} • ${booking.time}',style:TextStyle(fontSize:12)),
       Text(money(booking.price),style:TextStyle(fontWeight:FontWeight.bold,color:brown)),
      ],
     ),
    ),
    AppIcon(HugeIcons.strokeRoundedChevronLeft),
   ]),
  ),
 );
}

class CustomerRequestDetailScreen extends StatelessWidget {
 CustomerRequestDetailScreen({super.key,required this.booking});
 final Booking booking;

 @override
 Widget build(BuildContext context)=>Consumer<DashboardProvider>(
  builder:(context,provider,_)=>Scaffold(
   backgroundColor:bg,
   appBar:AppBar(title:Text('جزئیات درخواست')),
   body:ListView(
    padding:EdgeInsets.all(16),
    children:[
     CardBox(
      child:Column(
       crossAxisAlignment:CrossAxisAlignment.start,
       children:[
        Center(
         child:CircleAvatar(
          radius:36,
          backgroundColor:Color(0xFFF5EBDD),
          child:AppIcon(HugeIcons.strokeRoundedUser,color:brown,size:32),
         ),
        ),
        SizedBox(height:10),
        Center(child:Heading(booking.customer)),
        SizedBox(height:14),
        _requestInfo('خدمت',booking.service),
        _requestInfo('تاریخ',dateText(booking.date)),
        _requestInfo('ساعت',booking.time),
        _requestInfo('مبلغ',money(booking.price)),
        _requestInfo('وضعیت',booking.status==BookingStatus.pending?'جدید':booking.status==BookingStatus.confirmed?'پذیرفته شده':'رد شده'),
        if(booking.note.isNotEmpty)_requestInfo('توضیحات',booking.note),
       ],
      ),
     ),
     if(booking.status==BookingStatus.pending)
      Row(children:[
       Expanded(
        child:OutlinedButton.icon(
         onPressed:(){provider.respond(booking.id,false);Navigator.pop(context);},
         icon:AppIcon(HugeIcons.strokeRoundedCancel01),
         label:Text('رد درخواست'),
        ),
       ),
       SizedBox(width:10),
       Expanded(
        child:FilledButton.icon(
         onPressed:(){provider.respond(booking.id,true);Navigator.pop(context);},
         icon:AppIcon(HugeIcons.strokeRoundedCheck),
         label:Text('قبول درخواست'),
        ),
       ),
      ]),
    ],
   ),
  ),
 );
}

Widget _requestInfo(String label,String value)=>Padding(
 padding:EdgeInsets.symmetric(vertical:6),
 child:Row(children:[
  SizedBox(width:90,child:Text(label,style:TextStyle(color:muted))),
  Expanded(child:Text(value,style:TextStyle(fontWeight:FontWeight.w600))),
 ]),
);

class PersonnelProfileScreen extends StatefulWidget {
 PersonnelProfileScreen({super.key});
 @override
 State<PersonnelProfileScreen> createState()=>_PersonnelProfileScreenState();
}

class _PersonnelProfileScreenState extends State<PersonnelProfileScreen> {
 final name=TextEditingController(text:'آرشکا');
 final role=TextEditingController(text:'متخصص ناخن');
 final phone=TextEditingController(text:'۰۹۱۲۳۴۵۶۷۸۹');
 final bio=TextEditingController(text:'ارائه خدمات تخصصی زیبایی و مراقبت ناخن');
 bool active=true;

 @override
 void dispose(){
  name.dispose();
  role.dispose();
  phone.dispose();
  bio.dispose();
  super.dispose();
 }

 @override
 Widget build(BuildContext context)=>Scaffold(
  backgroundColor:bg,
  appBar:AppBar(
   title:Text('پروفایل پرسنل'),
   actions:[
    TextButton(
     onPressed:()=>setState(()=>active=!active),
     child:Text(active?'فعال':'غیرفعال'),
    ),
   ],
  ),
  body:ListView(
   padding:EdgeInsets.all(16),
   children:[
    CardBox(
     child:Column(
      children:[
       CircleAvatar(
        radius:48,
        backgroundColor:Color(0xFFF5EBDD),
        child:AppIcon(HugeIcons.strokeRoundedUser,color:brown,size:48),
       ),
       SizedBox(height:8),
       Text(name.text,style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
       Text(role.text,style:TextStyle(color:muted)),
       SizedBox(height:8),
       StateTag(active?'پروفایل فعال':'پروفایل غیرفعال',active?green:red),
      ],
     ),
    ),
    CardBox(
     child:Column(
      children:[
       TextField(
        controller:name,
        decoration:InputDecoration(labelText:'نام و نام خانوادگی'),
        onChanged:(_)=>setState((){}),
       ),
       TextField(
        controller:role,
        decoration:InputDecoration(labelText:'عنوان شغلی / تخصص'),
        onChanged:(_)=>setState((){}),
       ),
       TextField(
        controller:phone,
        keyboardType:TextInputType.phone,
        decoration:InputDecoration(labelText:'شماره تماس'),
       ),
       TextField(
        controller:bio,
        maxLines:3,
        decoration:InputDecoration(labelText:'معرفی کوتاه'),
       ),
       SizedBox(height:12),
       SizedBox(
        width:double.infinity,
        child:FilledButton(
         onPressed:()=>ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content:Text('پروفایل ذخیره شد (Mock)')),
         ),
         child:Text('ذخیره تغییرات'),
        ),
       ),
      ],
     ),
    ),
   ],
  ),
 );
}

class PersonnelSettingsScreen extends StatefulWidget {
 PersonnelSettingsScreen({super.key});
 @override
 State<PersonnelSettingsScreen> createState()=>_PersonnelSettingsScreenState();
}

class _PersonnelSettingsScreenState extends State<PersonnelSettingsScreen> {
 bool notifications=true;
 bool bookingAlerts=true;
 bool leaveAlerts=true;
 bool dark=false;
 bool swipe=true;
 bool calendarReminders=true;
 String dateStyle='شمسی';

 @override
 Widget build(BuildContext context)=>Scaffold(
  backgroundColor:bg,
  appBar:AppBar(title:Text('تنظیمات')),
  body:ListView(
   padding:EdgeInsets.all(16),
   children:[
    Heading('تنظیمات شخصی'),
    CardBox(
     child:Column(
      children:[
       SwitchListTile(
        value:notifications,
        onChanged:(value)=>setState(()=>notifications=value),
        title:Text('فعال‌سازی اعلان‌ها'),
       ),
       SwitchListTile(
        value:bookingAlerts,
        onChanged:(value)=>setState(()=>bookingAlerts=value),
        title:Text('اعلان درخواست نوبت'),
       ),
       SwitchListTile(
        value:leaveAlerts,
        onChanged:(value)=>setState(()=>leaveAlerts=value),
        title:Text('اعلان وضعیت مرخصی'),
       ),
       SwitchListTile(
        value:calendarReminders,
        onChanged:(value)=>setState(()=>calendarReminders=value),
        title:Text('یادآوری نوبت‌ها'),
       ),
      ],
     ),
    ),
    SizedBox(height:10),
    Heading('تنظیمات برنامه'),
    CardBox(
     child:Column(
      children:[
       SwitchListTile(
        value:dark,
        onChanged:(value)=>setState(()=>dark=value),
        title:Text('حالت تیره (نمایشی)'),
       ),
       SwitchListTile(
        value:swipe,
        onChanged:(value)=>setState(()=>swipe=value),
        title:Text('فعال‌سازی Swipe درخواست‌ها'),
       ),
       ListTile(
        title:Text('تقویم و تاریخ'),
        subtitle:Text('نمایش تاریخ: $dateStyle'),
        trailing:DropdownButton<String>(
         value:dateStyle,
         items:['شمسی','میلادی'].map((value)=>DropdownMenuItem(
          value:value,
          child:Text(value),
         )).toList(),
         onChanged:(value){
          if(value!=null)setState(()=>dateStyle=value);
         },
        ),
       ),
       ListTile(
        title:Text('نسخه برنامه'),
        subtitle:Text('Personnel PWA • UI Prototype'),
       ),
       SizedBox(height:8),
       SizedBox(
        width:double.infinity,
        child:OutlinedButton.icon(
         onPressed:()=>showAboutDialog(
          context:context,
          applicationName:'Personnel PWA',
          applicationVersion:'1.0.0',
          applicationLegalese:'نسخه آزمایشی پرسنل',
         ),
         icon:AppIcon(HugeIcons.strokeRoundedInformationCircle),
         label:Text('درباره برنامه'),
        ),
       ),
      ],
     ),
    ),
    SizedBox(height:8),
    Text(
     'تنظیمات در این نسخه فقط در همین نشست اعمال می‌شوند.',
     textAlign:TextAlign.center,
     style:TextStyle(color:muted,fontSize:11),
    ),
   ],
  ),
 );
}

class LeaveScreen extends StatefulWidget {
 LeaveScreen({super.key});
 @override
 State<LeaveScreen> createState()=>_LeaveScreenState();
}

class _LeaveScreenState extends State<LeaveScreen> {
 DateTime from=DateTime.now().add(Duration(days:1));
 DateTime to=DateTime.now().add(Duration(days:1));
 String type='روزانه',start='09:00',end='17:00';
 final note=TextEditingController();

 @override
 void dispose(){note.dispose();super.dispose();}

 Future<void> pickDate(bool isStart) async {
  final picked=await showDatePicker(
   context:context,
   initialDate:isStart?from:to,
   firstDate:DateTime.now().subtract(Duration(days:1)),
   lastDate:DateTime.now().add(Duration(days:365)),
  );
  if(picked!=null) {
   setState(() {
    if(isStart) {
     from=picked;
     if(to.isBefore(from))to=from;
    } else {
     to=picked.isBefore(from)?from:picked;
    }
   });
  }
 }

 Future<String?> pickTime(String initial) async {
  final parts=initial.split(':');
  final picked=await showTimePicker(
   context:context,
   initialTime:TimeOfDay(
    hour:int.tryParse(parts[0])??9,
    minute:int.tryParse(parts[1])??0,
   ),
  );
  if(picked==null)return null;
  return '${picked.hour.toString().padLeft(2,'0')}:${picked.minute.toString().padLeft(2,'0')}';
 }

 String timeFa(String value)=>digits(value);

 @override
 Widget build(BuildContext context)=>Consumer<LeaveProvider>(
  builder:(context,provider,_)=>ListView(
   padding:EdgeInsets.all(16),
   children:[
    Header('درخواست مرخصی','ثبت درخواست و پیگیری وضعیت'),
    CardBox(
     child:Column(children:[
      DropdownButtonFormField<String>(
       initialValue:type,
       decoration:InputDecoration(labelText:'نوع مرخصی'),
       items:['ساعتی','روزانه','استعلاجی','بدون حقوق'].map((value)=>DropdownMenuItem(value:value,child:Text(value))).toList(),
       onChanged:(value)=>setState(()=>type=value??type),
      ),
      SizedBox(height:8),
      Row(children:[
       Expanded(child:DatePick('از تاریخ',from,()=>pickDate(true))),
       SizedBox(width:8),
       Expanded(child:DatePick('تا تاریخ',to,()=>pickDate(false))),
      ]),
      if(type=='ساعتی')
       Padding(
        padding:EdgeInsets.only(top:10),
        child:Row(children:[
         Expanded(
          child:OutlinedButton(
           onPressed:() async {
            final picked=await pickTime(start);
            if(picked!=null)setState(()=>start=picked);
           },
           child:Column(
            crossAxisAlignment:CrossAxisAlignment.start,
            children:[
             Text('ساعت شروع',style:TextStyle(fontSize:11,color:muted)),
             Text(timeFa(start),style:TextStyle(fontWeight:FontWeight.bold)),
            ],
           ),
          ),
         ),
         SizedBox(width:8),
         Expanded(
          child:OutlinedButton(
           onPressed:() async {
            final picked=await pickTime(end);
            if(picked!=null)setState(()=>end=picked);
           },
           child:Column(
            crossAxisAlignment:CrossAxisAlignment.start,
            children:[
             Text('ساعت پایان',style:TextStyle(fontSize:11,color:muted)),
             Text(timeFa(end),style:TextStyle(fontWeight:FontWeight.bold)),
            ],
           ),
          ),
         ),
        ]),
       ),
      TextField(controller:note,maxLines:3,decoration:InputDecoration(labelText:'دلیل و توضیحات')),
      SizedBox(height:10),
      SizedBox(
       width:double.infinity,
       child:FilledButton(
        onPressed:provider.busy?null:() async {
         if(type=='ساعتی'&&end.compareTo(start)<=0) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('ساعت پایان باید بعد از ساعت شروع باشد')));
          return;
         }
         await provider.add(
          from,to,type,note.text,
          startTime:type=='ساعتی'?start:'',
          endTime:type=='ساعتی'?end:'',
         );
         note.clear();
         if(context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('درخواست ثبت شد (آزمایشی)')));
         }
        },
        child:Text(provider.busy?'در حال ثبت…':'ثبت درخواست'),
       ),
      ),
     ]),
    ),
    SizedBox(height:12),
    Heading('سوابق درخواست'),
    SegmentedButton<int>(
     segments:[
      ButtonSegment(value:0,label:Text('همه')),
      ButtonSegment(value:3,label:Text('در انتظار')),
      ButtonSegment(value:1,label:Text('تأیید')),
      ButtonSegment(value:2,label:Text('رد شده')),
     ],
     selected:{provider.filter},
     onSelectionChanged:(values)=>provider.setFilter(values.first),
    ),
    SizedBox(height:8),
    ...provider.list.map((leave)=>CardBox(
     child:InkWell(
      onTap:()=>showLeaveDetail(context,leave,provider),
      child:Column(
       crossAxisAlignment:CrossAxisAlignment.start,
       children:[
        Row(children:[
         Expanded(child:Text(leave.type,style:TextStyle(fontWeight:FontWeight.bold))),
         StateTag(
          leave.status==LeaveStatus.pending?'در انتظار':
          leave.status==LeaveStatus.approved?'تأیید شده':
          leave.status==LeaveStatus.rejected?'رد شده':'لغو شده',
          leave.status==LeaveStatus.pending?bronze:
          leave.status==LeaveStatus.approved?green:
          leave.status==LeaveStatus.rejected?red:muted,
         ),
        ]),
        Text('${dateText(leave.from)} تا ${dateText(leave.to)}'),
        if(leave.type=='ساعتی')Text('${digits(leave.startTime)} تا ${digits(leave.endTime)}',style:TextStyle(color:brown)),
        if(leave.note.isNotEmpty)Text(leave.note,maxLines:1,overflow:TextOverflow.ellipsis),
        if(leave.status==LeaveStatus.pending)
         Align(
          alignment:Alignment.centerLeft,
          child:TextButton.icon(
           onPressed:() async {
            final confirmed=await showDialog<bool>(
             context:context,
             builder:(dialogContext)=>AlertDialog(
              title:Text('لغو درخواست مرخصی؟'),
              content:Text('این درخواست هنوز در انتظار بررسی است.'),
              actions:[
               TextButton(onPressed:()=>Navigator.pop(dialogContext,false),child:Text('بازگشت')),
               FilledButton(onPressed:()=>Navigator.pop(dialogContext,true),child:Text('لغو درخواست')),
              ],
             ),
            );
            if(confirmed==true)provider.cancel(leave);
           },
           icon:AppIcon(HugeIcons.strokeRoundedCancelCircle),
           label:Text('لغو درخواست'),
          ),
         ),
       ],
      ),
     ),
    )),
   ],
  ),
 );

 void showLeaveDetail(BuildContext context,LeaveRequest leave,LeaveProvider provider) {
  showModalBottomSheet<void>(
   context:context,
   isScrollControlled:true,
   builder:(_)=>SafeArea(
    child:Padding(
     padding:EdgeInsets.all(20),
     child:Column(
      mainAxisSize:MainAxisSize.min,
      crossAxisAlignment:CrossAxisAlignment.start,
      children:[
       Heading('جزئیات درخواست مرخصی'),
       _requestInfo('نوع',leave.type),
       _requestInfo('تاریخ',dateText(leave.from)+(leave.to==leave.from?'':' تا '+dateText(leave.to))),
       if(leave.type=='ساعتی')_requestInfo('ساعت',digits(leave.startTime)+' تا '+digits(leave.endTime)),
       _requestInfo('وضعیت',leave.status==LeaveStatus.pending?'در انتظار بررسی':leave.status==LeaveStatus.approved?'تأیید شده':leave.status==LeaveStatus.rejected?'رد شده':'لغو شده'),
       _requestInfo('توضیحات',leave.note.isEmpty?'—':leave.note),
       if(leave.status==LeaveStatus.rejected)_requestInfo('دلیل رد مدیر',leave.rejectionReason.isEmpty?'دلیلی ثبت نشده':leave.rejectionReason),
       if(leave.status==LeaveStatus.pending)
        SizedBox(
         width:double.infinity,
         child:OutlinedButton.icon(
          onPressed:(){provider.cancel(leave);Navigator.pop(context);},
          icon:AppIcon(HugeIcons.strokeRoundedCancelCircle),
          label:Text('لغو درخواست'),
         ),
        ),
      ],
     ),
    ),
   ),
  );
 }
}

class CustomersScreen extends StatelessWidget {
 CustomersScreen({super.key});
 @override
 Widget build(BuildContext context) {
  return Scaffold(
   backgroundColor:bg,
   appBar:AppBar(title:Text('مشتریان من')),
   body:Consumer<CustomerProvider>(builder:(context,p,_) {
    return ListView(padding:EdgeInsets.all(16),children:[
     TextField(onChanged:p.query,decoration:InputDecoration(prefixIcon:AppIcon(HugeIcons.strokeRoundedSearch01),hintText:'جستجوی نام یا شماره')),
     SizedBox(height:8),
     SegmentedButton<int>(
      segments:[ButtonSegment(value:0,label:Text('همه')),ButtonSegment(value:1,label:Text('وفادار')),ButtonSegment(value:2,label:Text('جدید'))],
      selected:{p.segment},onSelectionChanged:(v)=>p.setSegment(v.first)),
     Row(children:[
      Text('مرتب‌سازی'),SizedBox(width:8),
      Expanded(child:DropdownButton<int>(
       isExpanded:true,value:p.sort,
       items:[DropdownMenuItem(value:0,child:Text('پیش‌فرض')),DropdownMenuItem(value:1,child:Text('کمترین مراجعه')),DropdownMenuItem(value:2,child:Text('نام نزولی')),DropdownMenuItem(value:3,child:Text('نام صعودی'))],
       onChanged:(v){if(v!=null)p.setSort(v);}
      ))
     ]),
     Heading('لیست مشتریان',right:digits(p.list.length.toString())+' نفر'),
     if(p.list.isEmpty)Empty('مشتری یافت نشد'),
     ...p.list.map((c)=>CardBox(child:ListTile(
      leading:CircleAvatar(backgroundColor:Color(0xFFF5EBDD),child:AppIcon(HugeIcons.strokeRoundedUser,color:brown)),
      title:Text(c.name),
      subtitle:Text(c.phone+'\n'+digits(c.visits.toString())+' مراجعه • آخرین مراجعه '+c.lastVisit),
      isThreeLine:true,
      trailing:StateTag(c.isLoyal?'وفادار':c.isNew?'جدید':'فعال',c.isLoyal?green:c.isNew?bronze:brown),
      onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>CustomerProfileScreen(customer:c)))
     )))
    ]);
   })
  );
 }
}
class CustomerProfileScreen extends StatelessWidget {
 CustomerProfileScreen({super.key,required this.customer});
 final Customer customer;
 @override
 Widget build(BuildContext context)=>Consumer<CustomerProvider>(builder:(context,p,_) {
  final bookings=p.history(customer);
  final total=bookings.fold<int>(0,(sum,b)=>sum+b.price);
  return Scaffold(
   backgroundColor:bg,
   appBar:AppBar(title:Text('پروفایل مشتری')),
   body:ListView(padding:EdgeInsets.all(16),children:[
    CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Row(children:[
      CircleAvatar(radius:28,backgroundColor:Color(0xFFF5EBDD),child:AppIcon(HugeIcons.strokeRoundedUser,color:brown,size:26)),
      SizedBox(width:12),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       Text(customer.name,style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
       StateTag(customer.isLoyal?'مشتری وفادار':customer.isNew?'مشتری جدید':'فعال',customer.isLoyal?green:bronze)
      ]))
     ]),
     ListTile(title:Text('شماره تماس'),subtitle:Text(customer.phone),trailing:IconButton(icon:AppIcon(HugeIcons.strokeRoundedCopy,color:brown),onPressed:()=>Clipboard.setData(ClipboardData(text:customer.phone)))),
     if(customer.email.isNotEmpty)ListTile(title:Text('ایمیل'),subtitle:Text(customer.email)),
     ListTile(title:Text('عضویت از'),subtitle:Text(customer.joined)),
     ListTile(title:Text('امتیاز وفاداری'),subtitle:Text(digits(customer.points.toString())+' امتیاز')),
     if(customer.address.isNotEmpty)ListTile(title:Text('آدرس'),subtitle:Text(customer.address)),
     if(customer.note.isNotEmpty)ListTile(title:Text('یادداشت'),subtitle:Text(customer.note)),
     SizedBox(width:double.infinity,child:FilledButton.icon(
      onPressed:()=>launchUrl(Uri.parse('tel:'+customer.phone.replaceAll('۰','0').replaceAll('۱','1').replaceAll('۲','2').replaceAll('۳','3').replaceAll('۴','4').replaceAll('۵','5').replaceAll('۶','6').replaceAll('۷','7').replaceAll('۸','8').replaceAll('۹','9'))),
      icon:AppIcon(HugeIcons.strokeRoundedCall),label:Text('تماس با مشتری')
     ))
    ])),
    Row(children:[
     Expanded(child:StatCard('مراجعه',digits(customer.visits.toString())+' بار',HugeIcons.strokeRoundedRepeat)),
     Expanded(child:StatCard('مجموع مبلغ',money(total),HugeIcons.strokeRoundedMoney01))
    ]),
    Heading('تاریخچه نوبت‌ها',right:digits(bookings.length.toString())+' نوبت'),
    if(bookings.isEmpty)Empty('تاریخچه‌ای موجود نیست'),
    ...bookings.map((b)=>CardBox(child:ListTile(
     title:Text(b.service),subtitle:Text(dateText(b.date)+' • '+b.time+' • '+statusLabel(b.status)),
     trailing:Text(money(b.price),style:TextStyle(fontWeight:FontWeight.bold,color:brown))
    ))),
    Heading('تاریخچه خدمات و مبالغ'),
    ...bookings.map((b)=>CardBox(child:ListTile(
     leading:AppIcon(HugeIcons.strokeRoundedReceipt,color:bronze),title:Text(b.service),subtitle:Text(dateText(b.date)),trailing:Text(money(b.price))
    )))
   ])
  );
 });
}
class NotificationsScreen extends StatelessWidget {
 NotificationsScreen({super.key});
 @override Widget build(BuildContext context)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:Text('اعلان‌ها'),actions:[IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>NotificationSettingsScreen())),icon:AppIcon(HugeIcons.strokeRoundedSettings01)),TextButton(onPressed:()=>context.read<NoticeProvider>().readAll(),child:Text('خواندن همه'))]),body:Consumer<NoticeProvider>(builder:(context,p,_)=>ListView(padding:EdgeInsets.all(16),children:[
 Wrap(spacing:6,runSpacing:6,children:[FilterChip(label:Text('همه'),selected:p.filter==null,onSelected:(_)=>p.setFilter(null)),FilterChip(label:Text('نوبت'),selected:p.filter==NoticeCategory.booking,onSelected:(_)=>p.setFilter(NoticeCategory.booking)),FilterChip(label:Text('مرخصی'),selected:p.filter==NoticeCategory.leave,onSelected:(_)=>p.setFilter(NoticeCategory.leave)),FilterChip(label:Text('تسویه'),selected:p.filter==NoticeCategory.settlement,onSelected:(_)=>p.setFilter(NoticeCategory.settlement)),FilterChip(label:Text('مدیر'),selected:p.filter==NoticeCategory.manager,onSelected:(_)=>p.setFilter(NoticeCategory.manager))]),
 SwitchListTile(value:p.unreadOnly,onChanged:p.setUnreadOnly,title:Text('فقط خوانده‌نشده‌ها'),contentPadding:EdgeInsets.zero),
 if(p.list.isEmpty)Empty('اعلانی برای این فیلتر نیست'),
 ...p.list.map((n)=>CardBox(child:ListTile(leading:AppIcon(_noticeIcon(n.category),color:n.read?muted:bronze),title:Text(n.title,style:TextStyle(fontWeight:n.read?FontWeight.normal:FontWeight.bold)),subtitle:Text(n.body+' • '+n.date),trailing:n.read?AppIcon(HugeIcons.strokeRoundedCheck,color:muted):AppIcon(HugeIcons.strokeRoundedCircle,color:bronze,size:9),onTap:(){p.read(n);Navigator.push(context,MaterialPageRoute(builder:(_)=>NoticeDetailScreen(notice:n)));})))
 ])));
}
AppIconData _noticeIcon(NoticeCategory c)=>switch(c){NoticeCategory.booking=>HugeIcons.strokeRoundedCalendar01,NoticeCategory.leave=>HugeIcons.strokeRoundedCalendarRemove01,NoticeCategory.settlement=>HugeIcons.strokeRoundedWallet01,NoticeCategory.manager=>HugeIcons.strokeRoundedUserShield01,NoticeCategory.general=>HugeIcons.strokeRoundedNotification01};
class NoticeDetailScreen extends StatelessWidget {
 NoticeDetailScreen({super.key,required this.notice});final Notice notice;
 @override Widget build(BuildContext context)=>Scaffold(
 backgroundColor:bg,
 appBar:AppBar(title:Text('جزئیات اعلان')),
 body:ListView(padding:EdgeInsets.all(16),children:[
 CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 AppIcon(_noticeIcon(notice.category),color:bronze,size:32),
 Text(notice.title,style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
 Text(notice.date,style:TextStyle(color:muted)),
 Divider(),
 Text(notice.details.isEmpty?notice.body:notice.details,style:TextStyle(height:1.8)),
 StateTag('خوانده شده',green)
 ]))
 ])
 );
}
class NotificationSettingsScreen extends StatefulWidget {
 NotificationSettingsScreen({super.key});
 @override
 State<NotificationSettingsScreen> createState()=>_NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
 bool all=true,booking=true,leave=true,settlement=true,manager=true,reminder=true;

 @override
 Widget build(BuildContext context)=>Scaffold(
  backgroundColor:bg,
  appBar:AppBar(title:Text('تنظیمات اعلان‌ها')),
  body:ListView(
   padding:EdgeInsets.all(16),
   children:[
    CardBox(
     child:Column(
      children:[
       SwitchListTile(value:all,onChanged:(value)=>setState(()=>all=value),title:Text('فعال‌سازی اعلان‌ها')),
       SwitchListTile(value:booking&&all,onChanged:all?(value)=>setState(()=>booking=value):null,title:Text('نوبت‌ها')),
       SwitchListTile(value:leave&&all,onChanged:all?(value)=>setState(()=>leave=value):null,title:Text('مرخصی‌ها')),
       SwitchListTile(value:settlement&&all,onChanged:all?(value)=>setState(()=>settlement=value):null,title:Text('تسویه‌ها')),
       SwitchListTile(value:manager&&all,onChanged:all?(value)=>setState(()=>manager=value):null,title:Text('پیام‌های مدیر')),
       SwitchListTile(value:reminder&&all,onChanged:all?(value)=>setState(()=>reminder=value):null,title:Text('یادآوری‌ها')),
      ],
     ),
    ),
    Text(
     'تنظیمات نمایشی هستند و در نسخه فعلی ذخیره نمی‌شوند.',
     textAlign:TextAlign.center,
     style:TextStyle(color:muted,fontSize:12),
    ),
   ],
  ),
 );
}
class HoursScreen extends StatelessWidget{
 HoursScreen({super.key});
 @override Widget build(BuildContext context)=>Consumer<ShiftProvider>(builder:(context,p,_)=>Scaffold(
  backgroundColor:bg,
  appBar:AppBar(title:Text('برنامه شیفت من'),actions:[IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ShiftRequestsScreen())),icon:AppIcon(HugeIcons.strokeRoundedHistory))]),
  body:ListView(padding:EdgeInsets.all(16),children:[
   Header('برنامه هفتگی','شیفت‌ها، تعطیلات و درخواست تغییر'),
   CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text('خلاصه هفته',style:TextStyle(fontWeight:FontWeight.bold)),
    SizedBox(height:8),
    Row(children:[Expanded(child:StatCard('روز کاری',digits(p.shifts.where((s)=>!s.isHoliday).length.toString()),HugeIcons.strokeRoundedWork)),Expanded(child:StatCard('روز تعطیل',digits(p.shifts.where((s)=>s.isHoliday).length.toString()),HugeIcons.strokeRoundedBeach))])
   ])),
   ...p.shifts.map((s)=>CardBox(child:ListTile(
    leading:CircleAvatar(backgroundColor:s.isHoliday?red.withValues(alpha:.1):Color(0xFFF5EBDD),child:AppIcon(s.isHoliday?HugeIcons.strokeRoundedBeach:HugeIcons.strokeRoundedClock01,color:s.isHoliday?red:brown)),
    title:Text(s.dayName,style:TextStyle(fontWeight:FontWeight.bold)),
    subtitle:Text(s.isHoliday?'تعطیل'+(s.note.isNotEmpty?' • '+s.note:''):'${digits(s.start)} تا ${digits(s.end)}'),
    trailing:AppIcon(HugeIcons.strokeRoundedChevronLeft),
    onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ShiftDetailScreen(weekday:s.weekday)))
   ))),
   Heading('درخواست‌های تغییر شیفت',right:digits(p.requests.where((r)=>r.status==ShiftRequestStatus.pending).length.toString()+' در انتظار')),
   if(p.requests.isEmpty)Empty('درخواست تغییر برنامه‌ای ثبت نشده است'),
   ...p.requests.take(3).map((r)=>CardBox(child:ListTile(title:Text(r.dayName),subtitle:Text('${digits(r.requestedStart)} تا ${digits(r.requestedEnd)} • ${r.reason}'),trailing:StateTag('در انتظار',bronze))))
  ])
 ));
}
class ShiftDetailScreen extends StatefulWidget{ShiftDetailScreen({super.key,required this.weekday});final int weekday;@override State<ShiftDetailScreen> createState()=>_ShiftDetailScreenState();}
class _ShiftDetailScreenState extends State<ShiftDetailScreen>{
 final startCtrl=TextEditingController(),endCtrl=TextEditingController(),noteCtrl=TextEditingController();
 @override void initState(){super.initState();final s=context.read<ShiftProvider>().shiftFor(widget.weekday);startCtrl.text=s.start;endCtrl.text=s.end;noteCtrl.text=s.note;}
 @override void dispose(){startCtrl.dispose();endCtrl.dispose();noteCtrl.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Consumer<ShiftProvider>(builder:(context,p,_) {
  final s=p.shiftFor(widget.weekday);
  return Scaffold(backgroundColor:bg,appBar:AppBar(title:Text('جزئیات شیفت • '+s.dayName)),body:ListView(padding:EdgeInsets.all(16),children:[
   CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(s.dayName,style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
    SizedBox(height:10),
    SwitchListTile(value:s.isHoliday,onChanged:(v)=>p.updateShift(s.weekday,holiday:v),title:Text('این روز تعطیل است'),contentPadding:EdgeInsets.zero),
    if(!s.isHoliday)Row(children:[Expanded(child:TextField(controller:startCtrl,keyboardType:TextInputType.datetime,decoration:InputDecoration(labelText:'شروع • HH:mm'))),SizedBox(width:8),Expanded(child:TextField(controller:endCtrl,keyboardType:TextInputType.datetime,decoration:InputDecoration(labelText:'پایان • HH:mm')))]),
    TextField(controller:noteCtrl,decoration:InputDecoration(labelText:'توضیحات / یادداشت روز')),
    SizedBox(height:10),
    FilledButton.icon(onPressed:()=>_save(p,s),icon:AppIcon(HugeIcons.strokeRoundedSave),label:Text('ذخیره برنامه روز'))
   ])),
   if(!s.isHoliday)CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('درخواست تغییر شیفت',style:TextStyle(fontWeight:FontWeight.bold)),SizedBox(height:8),Text('درخواست تغییر ساعت ثبت می‌شود و نیاز به تأیید مدیر دارد.'),OutlinedButton.icon(onPressed:()=>_request(context,p,s),icon:AppIcon(HugeIcons.strokeRoundedCalendarAdd01),label:Text('درخواست تغییر برنامه'))]))
  ]));
 });
 void _save(ShiftProvider p,WorkShift s){
  final a=startCtrl.text.trim(),b=endCtrl.text.trim();
  if(!RegExp(r'^([01]?[0-9]|2[0-3]):[0-5][0-9]$').hasMatch(a)||!RegExp(r'^([01]?[0-9]|2[0-3]):[0-5][0-9]$').hasMatch(b)||b.compareTo(a)<=0){
   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('ساعت شروع و پایان معتبر وارد کنید. پایان باید بعد از شروع باشد.')));return;
  }
  p.updateShift(s.weekday,start:a,end:b,note:noteCtrl.text);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('برنامه روز ذخیره شد')));
 }
 Future<void> _request(BuildContext context,ShiftProvider p,WorkShift s) async {
  final start = TextEditingController(text: s.start);
  final end = TextEditingController(text: s.end);
  final reason = TextEditingController();
  await showDialog<void>(
   context: context,
   builder: (dialogContext) => AlertDialog(
    title: Text('درخواست تغییر • '+s.dayName),
    content: Column(
     mainAxisSize: MainAxisSize.min,
     children: [
      TextField(controller:start,decoration:InputDecoration(labelText:'ساعت شروع جدید')),
      TextField(controller:end,decoration:InputDecoration(labelText:'ساعت پایان جدید')),
      TextField(controller:reason,decoration:InputDecoration(labelText:'دلیل درخواست')),
     ],
    ),
    actions: [
     TextButton(onPressed:()=>Navigator.pop(dialogContext),child:Text('انصراف')),
     FilledButton(
      onPressed:(){
       final validTime=RegExp(r'^([01]?[0-9]|2[0-3]):[0-5][0-9]$');
       if(!validTime.hasMatch(start.text.trim())||
          !validTime.hasMatch(end.text.trim())||
          end.text.trim().compareTo(start.text.trim())<=0||
          reason.text.trim().isEmpty){
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('ساعت‌ها و دلیل درخواست را به‌درستی وارد کنید.')));
        return;
       }
       p.requestChange(s.weekday,start.text.trim(),end.text.trim(),reason.text.trim());
       Navigator.pop(dialogContext);
       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('درخواست تغییر شیفت ثبت شد')));
      },
      child:Text('ثبت درخواست'),
     ),
    ],
   ),
  );
  start.dispose();
  end.dispose();
  reason.dispose();
 }

}
class ShiftRequestsScreen extends StatelessWidget {
 ShiftRequestsScreen({super.key});

 @override
 Widget build(BuildContext context)=>Consumer<ShiftProvider>(
  builder:(context,provider,_)=>Scaffold(
   backgroundColor:bg,
   appBar:AppBar(title:Text('درخواست‌های تغییر شیفت')),
   body:ListView(
    padding:EdgeInsets.all(16),
    children:[
     if(provider.requests.isEmpty)Empty('درخواستی ثبت نشده است'),
     ...provider.requests.map((request)=>CardBox(
      child:Column(
       crossAxisAlignment:CrossAxisAlignment.start,
       children:[
        Text(request.dayName,style:TextStyle(fontWeight:FontWeight.bold)),
        Text('${digits(request.requestedStart)} تا ${digits(request.requestedEnd)}'),
        Text(request.reason,style:TextStyle(color:muted)),
        StateTag(
         request.status==ShiftRequestStatus.pending?'در انتظار':
         request.status==ShiftRequestStatus.approved?'تأیید شده':'رد شده',
         request.status==ShiftRequestStatus.pending?bronze:
         request.status==ShiftRequestStatus.approved?green:red,
        ),
        if(request.managerReason.isNotEmpty)Text('دلیل مدیر: '+request.managerReason),
        if(request.status==ShiftRequestStatus.pending)
         TextButton(
          onPressed:()=>provider.cancelRequest(request),
          child:Text('لغو درخواست'),
         ),
       ],
      ),
     )),
    ],
   ),
  ),
 );
}

class UiKitScreen extends StatefulWidget {
 UiKitScreen({super.key});
 @override
 State<UiKitScreen> createState()=>_UiKitScreenState();
}

class _UiKitScreenState extends State<UiKitScreen> {
 final formKey=GlobalKey<FormState>();
 final nameCtrl=TextEditingController();

 @override
 void dispose(){nameCtrl.dispose();super.dispose();}

 @override
 Widget build(BuildContext context)=>Scaffold(
  backgroundColor:bg,
  appBar:AppBar(title:Text('UI Kit و اجزای مشترک')),
  body:LayoutBuilder(
   builder:(context,box)=>ListView(
    padding:EdgeInsets.all(16),
    children:[
     Header('کامپوننت‌های مشترک','نمایش نمونه وضعیت‌ها و الگوهای یکپارچه'),
     CardBox(
      child:Column(
       crossAxisAlignment:CrossAxisAlignment.start,
       children:[
        Text('Loading / Skeleton',style:TextStyle(fontWeight:FontWeight.bold)),
        SizedBox(height:10),
        Container(height:14,width:130,decoration:BoxDecoration(color:line,borderRadius:BorderRadius.circular(20))),
        SizedBox(height:8),
        Container(height:10,decoration:BoxDecoration(color:line,borderRadius:BorderRadius.circular(20))),
        SizedBox(height:8),
        Container(height:70,decoration:BoxDecoration(color:line.withValues(alpha:.5),borderRadius:BorderRadius.circular(14))),
       ],
      ),
     ),
     Heading('Empty State'),
     Empty('موردی برای نمایش وجود ندارد'),
     CardBox(
      child:Wrap(
       spacing:8,
       runSpacing:8,
       children:[
        OutlinedButton(
         onPressed:()=>showDialog<void>(
          context:context,
          builder:(dialogContext)=>AlertDialog(
           title:Text('Dialog یکپارچه'),
           content:Text('الگوی تأیید و هشدار برای استفاده در صفحات.'),
           actions:[
            TextButton(onPressed:()=>Navigator.pop(dialogContext),child:Text('بستن')),
            FilledButton(onPressed:()=>Navigator.pop(dialogContext),child:Text('تأیید')),
           ],
          ),
         ),
         child:Text('نمایش Dialog'),
        ),
        OutlinedButton(
         onPressed:()=>showModalBottomSheet<void>(
          context:context,
          backgroundColor:bg,
          showDragHandle:true,
          builder:(sheetContext)=>Padding(
           padding:EdgeInsets.all(24),
           child:Column(
            mainAxisSize:MainAxisSize.min,
            children:[
             Text('Bottom Sheet مشترک',style:TextStyle(fontWeight:FontWeight.bold)),
             SizedBox(height:12),
             Text('الگوی انتخاب، جزئیات و اکشن‌های سریع'),
             FilledButton(onPressed:()=>Navigator.pop(sheetContext),child:Text('بستن')),
            ],
           ),
          ),
         ),
         child:Text('نمایش Bottom Sheet'),
        ),
        FilledButton(
         onPressed:()=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('عملیات با موفقیت انجام شد'))),
         child:Text('پیام موفقیت'),
        ),
        TextButton(
         onPressed:()=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('نمونه پیام خطا / Validation'))),
         child:Text('پیام خطا'),
        ),
       ],
      ),
     ),
     CardBox(
      child:Form(
       key:formKey,
       child:Column(
        crossAxisAlignment:CrossAxisAlignment.start,
        children:[
         Text('فرم و Validation',style:TextStyle(fontWeight:FontWeight.bold)),
         TextFormField(
          controller:nameCtrl,
          decoration:InputDecoration(labelText:'نام (اجباری)'),
          validator:(value)=>value==null||value.trim().isEmpty?'این فیلد الزامی است':null,
         ),
         SizedBox(height:8),
         FilledButton(onPressed:()=>formKey.currentState?.validate(),child:Text('بررسی فرم')),
        ],
       ),
      ),
     ),
     CardBox(
      child:Column(
       crossAxisAlignment:CrossAxisAlignment.start,
       children:[
        Text('Responsive Preview',style:TextStyle(fontWeight:FontWeight.bold)),
        Text(box.maxWidth<600?'حالت موبایل':'حالت تبلت / دسکتاپ'),
        Wrap(
         spacing:8,
         runSpacing:8,
         children:[
          SizedBox(width:box.maxWidth<600?box.maxWidth:150,child:StatCard('موبایل','تک ستون',HugeIcons.strokeRoundedSmartPhone01)),
          SizedBox(width:box.maxWidth<600?box.maxWidth:150,child:StatCard('تبلت','چند ستون',HugeIcons.strokeRoundedTablet01)),
          SizedBox(width:box.maxWidth<600?box.maxWidth:150,child:StatCard('دسکتاپ','عرض بیشتر',HugeIcons.strokeRoundedComputer)),
         ],
        ),
       ],
      ),
     ),
    ],
   ),
  ),
 );
}

class SupportScreen extends StatelessWidget{SupportScreen({super.key});@override Widget build(BuildContext context)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:Text('راهنما')),body:Padding(padding:EdgeInsets.all(16),child:CardBox(child:Text('• مرخصی پس از تأیید مدیر نهایی می‌شود.\n• تغییر یا لغو نوبت نیازمند تأیید مدیر است.\n• مبالغ کیف پول و تراکنش‌ها آزمایشی هستند.\n• اعلان‌ها در این نسخه نمونه محلی هستند.',style:TextStyle(height:2)))));}
class Header extends StatelessWidget{Header(this.title,this.subtitle,{this.onTap,this.badge=0});final String title,subtitle;final VoidCallback? onTap;final int badge;@override Widget build(BuildContext context)=>Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:TextStyle(fontSize:21,fontWeight:FontWeight.w900,color:ink)),Text(subtitle,style:TextStyle(fontSize:12,color:muted))])),if(onTap!=null)IconButton(onPressed:onTap,icon:Stack(children:[AppIcon(HugeIcons.strokeRoundedNotification01,color:brown),if(badge>0)Positioned(right:0,top:0,child:CircleAvatar(radius:4,backgroundColor:red))]))]);}
class Heading extends StatelessWidget{Heading(this.text,{this.right});final String text;final String? right;@override Widget build(BuildContext context)=>Row(children:[Expanded(child:Text(text,style:TextStyle(fontSize:15,fontWeight:FontWeight.bold,color:ink))),if(right!=null)Text(right!,style:TextStyle(color:bronze,fontSize:11))]);}
class CardBox extends StatelessWidget { CardBox({super.key,required this.child}); final Widget child; @override Widget build(BuildContext context)=>Container(margin:EdgeInsets.only(bottom:10),decoration:BoxDecoration(borderRadius:BorderRadius.circular(20),boxShadow:[BoxShadow(color:Colors.black.withValues(alpha:.2),blurRadius:18,offset:Offset(0,6))]),child:ClipRRect(borderRadius:BorderRadius.circular(20),child:BackdropFilter(filter:ImageFilter.blur(sigmaX:13,sigmaY:13),child:Container(decoration:BoxDecoration(color:PersonnelTheme.surface.withValues(alpha:.78),borderRadius:BorderRadius.circular(20),border:Border.all(color:PersonnelTheme.borderStrong.withValues(alpha:.48))),padding:EdgeInsets.all(14),child:child)))); }
class HeroCard extends StatelessWidget {
 HeroCard(this.title,this.amount,this.subtitle,this.metrics);
 final String title,amount,subtitle;
 final List<(String,String,AppIconData)> metrics;

 @override
 Widget build(BuildContext context)=>CardBox(
  child:Container(
   decoration:BoxDecoration(gradient:PersonnelTheme.gradient,borderRadius:BorderRadius.circular(14)),
   padding:EdgeInsets.all(14),
   child:Column(
    crossAxisAlignment:CrossAxisAlignment.start,
    children:[
     Text(title,style:TextStyle(color:Colors.white70)),
     AnimatedSwitcher(duration:Duration(milliseconds:500),transitionBuilder:(child,animation)=>FadeTransition(opacity:animation,child:ScaleTransition(scale:Tween<double>(begin:.94,end:1).animate(animation),child:child)),child:Text(amount,key:ValueKey(amount),style:TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.bold))),
     Text(subtitle,style:TextStyle(color:Colors.white70,fontSize:11)),
     SizedBox(height:12),
     Row(
      children:metrics.map((metric)=>Expanded(
       child:Container(
        margin:EdgeInsetsDirectional.only(end:6),
        padding:EdgeInsets.all(9),
        decoration:BoxDecoration(color:Colors.white.withValues(alpha:.15),borderRadius:BorderRadius.circular(12)),
        child:Column(
         crossAxisAlignment:CrossAxisAlignment.start,
         children:[
          AppIcon(metric.$3,color:Colors.white70,size:17),
          Text(metric.$2,style:TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),
          Text(metric.$1,style:TextStyle(color:Colors.white70,fontSize:10)),
         ],
        ),
       ),
      )).toList(),
     ),
    ],
   ),
  ),
 );
}
class StatCard extends StatelessWidget{StatCard(this.title,this.value,this.icon);final String title,value;final AppIconData icon;@override Widget build(BuildContext context)=>CardBox(child:Row(children:[AppIcon(icon,color:bronze),SizedBox(width:8),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[AnimatedSwitcher(duration:Duration(milliseconds:450),transitionBuilder:(child,animation)=>FadeTransition(opacity:animation,child:SlideTransition(position:Tween<Offset>(begin:Offset(0,.15),end:Offset.zero).animate(animation),child:child)),child:Text(value,key:ValueKey(value),style:TextStyle(fontWeight:FontWeight.bold))),Text(title,style:TextStyle(color:muted,fontSize:11))]))]));}
class BookingCard extends StatelessWidget{BookingCard(this.booking,{this.action,this.onTap});final Booking booking;final VoidCallback? action,onTap;@override Widget build(BuildContext context)=>CardBox(child:Column(children:[InkWell(onTap:onTap,child:Row(children:[Container(width:52,padding:EdgeInsets.symmetric(vertical:8),decoration:BoxDecoration(color:Color(0xFFF5EBDD),borderRadius:BorderRadius.circular(10)),child:Text(booking.time,textAlign:TextAlign.center)),SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(booking.customer,style:TextStyle(fontWeight:FontWeight.bold)),Text(booking.service,style:TextStyle(color:muted,fontSize:11))])),StateTag(statusLabel(booking.status),booking.status==BookingStatus.pending?bronze:booking.status==BookingStatus.completed?green:booking.status==BookingStatus.cancelled?red:brown)])),if(booking.requestType!=null)Padding(padding:EdgeInsets.only(top:8),child:Row(children:[AppIcon(HugeIcons.strokeRoundedInformationCircle,color:booking.requestStatus==BookingRequestStatus.pending?bronze:booking.requestStatus==BookingRequestStatus.approved?green:red,size:16),SizedBox(width:5),Expanded(child:Text(booking.requestType==BookingRequestType.move?'درخواست تغییر • '+requestStatusLabel(booking.requestStatus):'درخواست لغو • '+requestStatusLabel(booking.requestStatus),style:TextStyle(fontSize:11,color:muted)))])),if(action!=null)Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:action,icon:AppIcon(HugeIcons.strokeRoundedMoreHorizontal),label:Text('مدیریت نوبت')))]));}
class RequestCard extends StatelessWidget{RequestCard(this.booking,this.accept,this.reject);final Booking booking;final VoidCallback accept,reject;@override Widget build(BuildContext context)=>Dismissible(key:ValueKey(booking.id),background:SwipeBg(true),secondaryBackground:SwipeBg(false),confirmDismiss:(direction)async{if(direction==DismissDirection.startToEnd){accept();ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('درخواست پذیرفته شد')));}else{reject();ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('درخواست رد شد')));}return true;},child:CardBox(child:Row(children:[CircleAvatar(backgroundColor:Color(0xFFF5EBDD),child:AppIcon(HugeIcons.strokeRoundedUser,color:brown)),SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(booking.customer,style:TextStyle(fontWeight:FontWeight.bold)),Text(booking.service,style:TextStyle(color:muted,fontSize:11)),Text(dateText(booking.date)+' • '+booking.time,style:TextStyle(fontSize:11))])),AppIcon(HugeIcons.strokeRoundedSwipeRight01,color:bronze)])));}
class SwipeBg extends StatelessWidget{SwipeBg(this.accept);final bool accept;@override Widget build(BuildContext context)=>Container(alignment:accept?Alignment.centerRight:Alignment.centerLeft,padding:EdgeInsets.symmetric(horizontal:20),decoration:BoxDecoration(color:accept?green:red,borderRadius:BorderRadius.circular(16)),child:AppIcon(accept?HugeIcons.strokeRoundedCheckmarkCircle01:HugeIcons.strokeRoundedCancel01,color:Colors.white));}
class StateTag extends StatelessWidget{StateTag(this.label,this.color);final String label;final Color color;@override Widget build(BuildContext context)=>Container(padding:EdgeInsets.symmetric(horizontal:8,vertical:5),decoration:BoxDecoration(color:color.withValues(alpha:.12),borderRadius:BorderRadius.circular(30)),child:Text(label,style:TextStyle(color:color,fontSize:10,fontWeight:FontWeight.bold)));}
class Empty extends StatelessWidget{Empty(this.label);final String label;@override Widget build(BuildContext context)=>CardBox(child:Center(child:Text(label,style:TextStyle(color:muted))));}
class ToolLink extends StatelessWidget{ToolLink(this.icon,this.title,this.subtitle,this.page);final AppIconData icon;final String title,subtitle;final Widget page;@override Widget build(BuildContext context)=>CardBox(child:ListTile(leading:Container(width:42,height:42,decoration:BoxDecoration(color:Color(0xFFF5EBDD),borderRadius:BorderRadius.circular(12)),child:AppIcon(icon,color:brown)),title:Text(title,style:TextStyle(fontWeight:FontWeight.bold)),subtitle:Text(subtitle,style:TextStyle(fontSize:11,color:muted)),trailing:AppIcon(HugeIcons.strokeRoundedChevronLeft),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>page))));}
class DatePick extends StatelessWidget{DatePick(this.label,this.date,this.tap);final String label;final DateTime date;final VoidCallback tap;@override Widget build(BuildContext context)=>OutlinedButton(onPressed:tap,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:TextStyle(fontSize:11,color:muted)),Text(dateText(date),style:TextStyle(fontWeight:FontWeight.bold))]));}
