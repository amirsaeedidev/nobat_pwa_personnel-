import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import '../data/personnel_models.dart';
import '../data/personnel_mock_repository.dart';
import '../providers/personnel_providers.dart';

typedef AppIconData = List<List<dynamic>>;

/// Single icon renderer for the personnel app.
/// Uses Hugeicons Stroke Rounded and inherits IconTheme color by default.
class AppIcon extends StatelessWidget {
 const AppIcon({super.key,required this.icon,this.color,this.size=24,this.strokeWidth=2});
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

const bg=Color(0xFFFFF8F0),ink=Color(0xFF38291F),muted=Color(0xFF725B49),brown=Color(0xFF8B5E3C),bronze=Color(0xFFB8875C),line=Color(0xFFE6D5C3),green=Color(0xFF52846A),red=Color(0xFFB66D62);
String digits(String s)=>s.replaceAll('0','۰').replaceAll('1','۱').replaceAll('2','۲').replaceAll('3','۳').replaceAll('4','۴').replaceAll('5','۵').replaceAll('6','۶').replaceAll('7','۷').replaceAll('8','۸').replaceAll('9','۹');
String money(int v)=>digits(v.abs().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'),(m)=>','))+' تومان';
String dateText(DateTime d)=>digits(d.year.toString())+'/'+digits(d.month.toString().padLeft(2,'0'))+'/'+digits(d.day.toString().padLeft(2,'0'));
String monthName(DateTime d)=>['','فروردین','اردیبهشت','خرداد','تیر','مرداد','شهریور','مهر','آبان','آذر','دی','بهمن','اسفند'][d.month]+' '+digits(d.year.toString());

class PersonnelShell extends StatefulWidget{const PersonnelShell({super.key});@override State<PersonnelShell> createState()=>_PersonnelShellState();}
class _PersonnelShellState extends State<PersonnelShell>{int tab=0;final views=[const DashboardScreen(),const CalendarScreen(),const WalletScreen(),const ToolsScreen()];@override Widget build(BuildContext context)=>Scaffold(body:SafeArea(child:views[tab]),bottomNavigationBar:NavigationBar(height:70,backgroundColor:bg,indicatorColor:const Color(0xFFEAD8C4),selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const [NavigationDestination(icon:AppIcon(HugeIcons.strokeRoundedHome01),selectedIcon:AppIcon(HugeIcons.strokeRoundedHome01),label:'خانه'),NavigationDestination(icon:AppIcon(HugeIcons.strokeRoundedCalendar01),selectedIcon:AppIcon(HugeIcons.strokeRoundedCalendar01),label:'تقویم'),NavigationDestination(icon:AppIcon(HugeIcons.strokeRoundedWallet01),selectedIcon:AppIcon(HugeIcons.strokeRoundedWallet01),label:'کیف پول'),NavigationDestination(icon:AppIcon(HugeIcons.strokeRoundedGridView),selectedIcon:AppIcon(HugeIcons.strokeRoundedGridView),label:'آرشکا') ]));}

class DashboardScreen extends StatelessWidget{const DashboardScreen({super.key});@override Widget build(BuildContext context)=>Consumer2<DashboardProvider,NoticeProvider>(builder:(context,p,n,_)=>ListView(padding:const EdgeInsets.all(16),children:[Header('سلام آرشکا 👋','نمای کلی کار و برنامه امروز',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const NotificationsScreen())),badge:n.unread),HeroCard('درآمد امروز',money(p.income),'درآمد ثبت‌شده در نمونه',[('نوبت امروز',digits(p.today.length.toString()),HugeIcons.strokeRoundedCalendar01),('در انتظار',digits(p.requests.toString()),HugeIcons.strokeRoundedTask01)]),const SizedBox(height:12),Heading('درخواست‌های مشتری',right:digits(p.requests.toString())+' مورد'),if(p.requests==0)const Empty('درخواست جدیدی ندارید'),...p.repo.bookings.where((b)=>b.status==BookingStatus.pending).map((b)=>RequestCard(b,()=>p.respond(b.id,true),()=>p.respond(b.id,false))),const SizedBox(height:12),Heading('برنامه امروز'),...p.today.map((b)=>BookingCard(b)),Row(children:[Expanded(child:StatCard('ساعت کاری','۶ ساعت و ۲۰ دقیقه',HugeIcons.strokeRoundedClock01)),const SizedBox(width:8),Expanded(child:StatCard('امتیاز','۴٫۹ از ۵',HugeIcons.strokeRoundedStar))]) ]));}

class CalendarScreen extends StatefulWidget {
 const CalendarScreen({super.key});
 @override State<CalendarScreen> createState()=>_CalendarScreenState();
}
class _CalendarScreenState extends State<CalendarScreen>{
 BookingStatus? filter;
 @override Widget build(BuildContext context)=>Consumer<CalendarProvider>(builder:(context,p,_) {
  final filtered=p.dayBookings.where((b)=>filter==null||b.status==filter).toList();
  final first=DateTime(p.month.year,p.month.month,1);
  final offset=(first.weekday+1)%7;
  final days=['ش','ی','د','س','چ','پ','ج'];
  final slots=List.generate(19, (i)=>TimeOfDay(hour:9+i~/2,minute:i.isEven?0:30)).where((t)=>t.hour<18||(t.hour==18&&t.minute==0)).toList();
  final bookedTimes=p.dayBookings.map((b)=>timeKeyFromString(b.time)).toSet();
  return ListView(padding:const EdgeInsets.all(16),children:[
   Header('تقویم کاری','انتخاب روز، وضعیت و جزئیات نوبت'),
   CardBox(child:Column(children:[
    Row(children:[IconButton(onPressed:()=>p.moveMonth(-1),icon:const AppIcon(HugeIcons.strokeRoundedChevronRight)),Expanded(child:Center(child:Text(monthName(p.month),style:const TextStyle(fontWeight:FontWeight.bold)))),IconButton(onPressed:()=>p.moveMonth(1),icon:const AppIcon(HugeIcons.strokeRoundedChevronLeft))]),
    Row(children:days.map((w)=>Expanded(child:Center(child:Text(w,style:const TextStyle(color:muted,fontSize:12))))).toList()),
    const SizedBox(height:8),
    GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:7),itemCount:42,itemBuilder:(context,i){
     final day=first.subtract(Duration(days:offset)).add(Duration(days:i));
     final selected=day.year==p.selected.year&&day.month==p.selected.month&&day.day==p.selected.day;
     final has=p.onDate(day).isNotEmpty;
     final sameMonth=day.month==p.month.month;
     return InkWell(onTap:()=>p.choose(day),child:Container(margin:const EdgeInsets.all(3),decoration:BoxDecoration(color:selected?brown:null,borderRadius:BorderRadius.circular(10)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(digits(day.day.toString()),style:TextStyle(color:selected?Colors.white:sameMonth?ink:muted.withOpacity(.4)))),if(has)Container(width:4,height:4,margin:const EdgeInsets.only(top:3),decoration:BoxDecoration(color:selected?Colors.white:bronze,shape:BoxShape.circle))])));
    })
   ])),
   const SizedBox(height:10),
   CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Heading('ظرفیت روز '+dateText(p.selected),right:digits(p.dayBookings.length.toString())+' نوبت ثبت‌شده'),
    const SizedBox(height:8),
    Row(children:[Expanded(child:StatCard('ساعت‌های آزاد',digits(slots.where((t)=>!bookedTimes.contains(t.format(context))).length.toString()),HugeIcons.strokeRoundedCalendarCheck)),const SizedBox(width:8),Expanded(child:StatCard('ساعت‌های رزرو',digits(p.dayBookings.length.toString()),HugeIcons.strokeRoundedCalendarRemove01))]),
    const SizedBox(height:8),
    Wrap(spacing:6,runSpacing:6,children:slots.map((t){final key=timeKey(t);final busy=bookedTimes.contains(key);return Container(width:65,padding:const EdgeInsets.symmetric(vertical:8),decoration:BoxDecoration(color:busy?red.withOpacity(.1):green.withOpacity(.1),borderRadius:BorderRadius.circular(8)),child:Column(children:[Text(digits(key),style:TextStyle(color:busy?red:green,fontWeight:FontWeight.bold)),Text(busy?'رزرو':'آزاد',style:TextStyle(color:busy?red:green,fontSize:10))]));}).toList())
   ])),
   const SizedBox(height:10),
   Heading('نوبت‌های روز',right:digits(filtered.length.toString())+' مورد'),
   Wrap(spacing:6,children:[
    ChoiceChip(label:const Text('همه'),selected:filter==null,onSelected:(_)=>setState(()=>filter=null)),
    ...BookingStatus.values.map((st)=>ChoiceChip(label:Text(statusLabel(st)),selected:filter==st,onSelected:(_)=>setState(()=>filter=st)))
   ]),
   if(filtered.isEmpty)const Empty('برای این تاریخ و فیلتر نوبتی پیدا نشد'),
   ...filtered.map((b)=>BookingCard(b,action:()=>showBookingMenu(context,p,b),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>BookingDetailScreen(booking:b,provider:p))))),
   const SizedBox(height:8),
   const Text('وضعیت درخواست تغییر یا لغو در کارت نوبت نمایش داده می‌شود و پس از تأیید مدیر به‌روزرسانی خواهد شد.',style:TextStyle(color:muted,fontSize:11))
  ]);
 });
}
String statusLabel(BookingStatus s)=>switch(s){BookingStatus.pending=>'در انتظار',BookingStatus.confirmed=>'تأییدشده',BookingStatus.completed=>'انجام‌شده',BookingStatus.cancelled=>'لغوشده'};
String toEnglishDigits(String value)=>value.replaceAll('۰','0').replaceAll('۱','1').replaceAll('۲','2').replaceAll('۳','3').replaceAll('۴','4').replaceAll('۵','5').replaceAll('۶','6').replaceAll('۷','7').replaceAll('۸','8').replaceAll('۹','9');
String timeKey(TimeOfDay t)=>t.hour.toString().padLeft(2,'0')+':'+t.minute.toString().padLeft(2,'0');
String timeKeyFromString(String value){final parts=toEnglishDigits(value).split(':');if(parts.length<2)return value;return parts[0].padLeft(2,'0')+':'+parts[1].padLeft(2,'0');}\nString requestStatusLabel(BookingRequestStatus s)=>switch(s){BookingRequestStatus.pending=>'در انتظار تأیید مدیر',BookingRequestStatus.approved=>'تأیید شده',BookingRequestStatus.rejected=>'رد شده'};
class BookingDetailScreen extends StatelessWidget{
 const BookingDetailScreen({super.key,required this.booking,required this.provider});
 final Booking booking;final CalendarProvider provider;
 @override Widget build(BuildContext context)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('جزئیات نوبت')),body:ListView(padding:const EdgeInsets.all(16),children:[
  CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Row(children:[Expanded(child:Text(booking.customer,style:const TextStyle(fontSize:19,fontWeight:FontWeight.bold))),StateTag(statusLabel(booking.status),booking.status==BookingStatus.pending?bronze:booking.status==BookingStatus.completed?green:booking.status==BookingStatus.cancelled?red:brown)]),
   const SizedBox(height:12),ListTile(contentPadding:EdgeInsets.zero,leading:const AppIcon(HugeIcons.strokeRoundedFlower01,color:bronze),title:const Text('خدمت'),subtitle:Text(booking.service)),
   ListTile(contentPadding:EdgeInsets.zero,leading:const AppIcon(HugeIcons.strokeRoundedCalendar01,color:bronze),title:const Text('تاریخ'),subtitle:Text(dateText(booking.date))),
   ListTile(contentPadding:EdgeInsets.zero,leading:const AppIcon(HugeIcons.strokeRoundedClock01,color:bronze),title:const Text('ساعت'),subtitle:Text(booking.time)),
   ListTile(contentPadding:EdgeInsets.zero,leading:const AppIcon(HugeIcons.strokeRoundedMoney01,color:bronze),title:const Text('مبلغ'),subtitle:Text(money(booking.price))),
   if(booking.note.isNotEmpty)ListTile(contentPadding:EdgeInsets.zero,leading:const AppIcon(HugeIcons.strokeRoundedNote,color:bronze),title:const Text('یادداشت'),subtitle:Text(booking.note))
  ])),
  if(booking.requestType!=null)CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Heading('درخواست پرسنل'),
   StateTag(booking.requestStatus==BookingRequestStatus.pending?'در انتظار تأیید مدیر':booking.requestStatus==BookingRequestStatus.approved?'تأیید مدیر':'رد درخواست',booking.requestStatus==BookingRequestStatus.pending?bronze:booking.requestStatus==BookingRequestStatus.approved?green:red),
   const SizedBox(height:8),Text(booking.requestType==BookingRequestType.move?'درخواست تغییر زمان':'درخواست لغو نوبت',style:const TextStyle(fontWeight:FontWeight.bold)),
   if(booking.requestDate!=null)Text('زمان پیشنهادی: '+dateText(booking.requestDate!)+' • '+(booking.requestTime??'')),
   if(booking.requestNote.isNotEmpty)Text('توضیحات: '+booking.requestNote)
  ])),
  SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>showBookingMenu(context,provider,booking),icon:const AppIcon(HugeIcons.strokeRoundedCalendarAdd01),label:const Text('درخواست تغییر یا لغو')))
 ]));
}
Future<void> showBookingMenu(BuildContext context,CalendarProvider p,Booking b) async{
 final choice=await showModalBottomSheet<String>(context:context,builder:(ctx)=>SafeArea(child:Wrap(children:[
  ListTile(leading:const AppIcon(HugeIcons.strokeRoundedCalendarAdd01),title:const Text('درخواست تغییر تاریخ و ساعت'),onTap:()=>Navigator.pop(ctx,'move')),
  ListTile(leading:const AppIcon(HugeIcons.strokeRoundedCancel01,color:red),title:const Text('درخواست لغو نوبت'),onTap:()=>Navigator.pop(ctx,'cancel'))
 ])));
 if(choice=='move'&&context.mounted){
  DateTime selectedDate=b.date;TimeOfDay selectedTime=TimeOfDay(hour:int.tryParse(toEnglishDigits(b.time).split(':').first)??9,minute:int.tryParse(toEnglishDigits(b.time).split(':').last)??0);
  final date=await showDatePicker(context:context,initialDate:selectedDate,firstDate:DateTime.now().subtract(const Duration(days:1)),lastDate:DateTime.now().add(const Duration(days:365)));
  if(date==null||!context.mounted)return;
  final time=await showTimePicker(context:context,initialTime:selectedTime);
  if(time==null||!context.mounted)return;
  final noteController=TextEditingController();
  final note=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(title:const Text('توضیحات درخواست تغییر'),content:TextField(controller:noteController,maxLines:3,decoration:const InputDecoration(hintText:'دلیل یا توضیح (اختیاری)')),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('انصراف')),FilledButton(onPressed:()=>Navigator.pop(ctx,noteController.text),child:const Text('ثبت درخواست'))]));
  noteController.dispose();if(note==null)return;
  p.requestMove(b,date,time.format(context),note);
  if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('درخواست تغییر برای مدیر ارسال شد (نمونه)')));
 }else if(choice=='cancel'&&context.mounted){
  final controller=TextEditingController();
  final note=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(title:const Text('درخواست لغو نوبت'),content:TextField(controller:controller,maxLines:3,decoration:const InputDecoration(hintText:'دلیل لغو را بنویسید')),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('بازگشت')),FilledButton(onPressed:()=>Navigator.pop(ctx,controller.text),child:const Text('ارسال'))]));
  controller.dispose();if(note==null||note.trim().isEmpty)return;
  p.requestCancel(b,note.trim());
  if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('درخواست لغو برای مدیر ارسال شد (نمونه)')));
 }
}
class WalletScreen extends StatefulWidget{const WalletScreen({super.key});@override State<WalletScreen> createState()=>_WalletScreenState();}
class _WalletScreenState extends State<WalletScreen>{
 @override Widget build(BuildContext context)=>Consumer<WalletProvider>(builder:(context,p,_)=>ListView(padding:const EdgeInsets.all(16),children:[
 Header('کیف پول من','درآمد، کسورات و درخواست تسویه'),
 HeroCard('مانده قابل تسویه',money(p.balance),'جمع خالص تراکنش‌های Mock',[('درآمد خالص',money(p.netIncome),HugeIcons.strokeRoundedTrendingUp),('تسویه‌ها',digits(p.settlements.length.toString()),HugeIcons.strokeRoundedReceipt)]),
 const SizedBox(height:10),
 GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,childAspectRatio:1.9,crossAxisSpacing:8,mainAxisSpacing:8,children:[
 StatCard('درآمد ناخالص',money(p.gross),HugeIcons.strokeRoundedMoney01),
 StatCard('پورسانت',money(p.commission),HugeIcons.strokeRoundedPercent),
 StatCard('کسورات',money(p.deductions),HugeIcons.strokeRoundedMinusSignCircle),
 StatCard('دریافتی خالص',money(p.netIncome),HugeIcons.strokeRoundedWallet01)
 ]),
 const SizedBox(height:12),
 CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Heading('نمودار درآمد',right:p.period==0?'هفتگی':'ماهانه'),
 SegmentedButton<int>(segments:const [ButtonSegment(value:0,label:Text('هفتگی')),ButtonSegment(value:1,label:Text('ماهانه'))],selected:{p.period},onSelectionChanged:(v)=>p.setPeriod(v.first)),
 const SizedBox(height:10),
 SizedBox(height:220,child:IncomeChart(monthly:p.period==1))
 ])),
 const SizedBox(height:12),
 CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Heading('درخواست تسویه'),
 Text('موجودی قابل درخواست: '+money(p.balance),style:const TextStyle(color:muted)),
 const SizedBox(height:8),
 SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>showSettlementRequest(context,p),icon:const AppIcon(HugeIcons.strokeRoundedInvoice),label:const Text('ثبت درخواست تسویه')))
 ])),
 const SizedBox(height:12),
 Heading('تراکنش‌ها'),
 Wrap(spacing:5,children:['همه','واریزی','برداشت'].asMap().entries.map((e)=>ChoiceChip(label:Text(e.value),selected:p.filter==e.key,onSelected:(_)=>p.setFilter(e.key))).toList()),
 ...p.transactions.map((e)=>CardBox(child:ListTile(leading:CircleAvatar(backgroundColor:e.net>=0?green.withOpacity(.12):red.withOpacity(.12),child:AppIcon(e.net>=0?HugeIcons.strokeRoundedArrowDown01:HugeIcons.strokeRoundedArrowUp01,color:e.net>=0?green:red)),title:Text(e.title),subtitle:Text(e.date+' • '+e.kind),trailing:Text((e.net>=0?'+':'−')+money(e.net),style:TextStyle(color:e.net>=0?green:red,fontWeight:FontWeight.bold)),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>TransactionDetailScreen(entry:e)))))),
 const SizedBox(height:12),
 Heading('تسویه‌ها',right:digits(p.settlements.length.toString())+' مورد'),
 ...p.settlements.map((e)=>CardBox(child:ListTile(title:Text('تسویه '+money(e.amount)),subtitle:Text(e.date+' • '+settlementLabel(e.status)),trailing:StateTag(settlementLabel(e.status),settlementColor(e.status)),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SettlementDetailScreen(entry:e)))))),
 ]));
}
Future<void> showWalletDateRange(BuildContext context,WalletProvider p)async{
 final picked=await showDateRangePicker(context:context,firstDate:DateTime(1400),lastDate:DateTime(1500),initialDateRange:p.from!=null&&p.to!=null?DateTimeRange(start:p.from!,end:p.to!):null);
 if(picked!=null)p.setDateRange(picked.start,picked.end);
}
class IncomeChart extends StatelessWidget{
 const IncomeChart({super.key,required this.monthly});final bool monthly;
 @override Widget build(BuildContext context){
 final values=monthly?[1.1,2.1,1.4,2.7,1.8,3.2,2.4,3.7,2.8,3.1,2.5,4.0]:[.4,.8,1.2,.7,1.6,1.1,2.0];
 return Column(children:[
 SizedExpandedChart(values:values,labels:monthly?['ف','ا','خ','ت','م','ش','م','آ','آ','د','ب','ا']:['ش','ی','د','س','چ','پ','ج']),
 Text(monthly?'نمای درآمد ۱۲ ماه نمونه':'درآمد روزانه هفته',style:const TextStyle(fontSize:11,color:muted))
 ]);
 }
}
class SizedExpandedChart extends StatelessWidget{
 const SizedExpandedChart({super.key,required this.values,required this.labels});final List<double> values;final List<String> labels;
 @override Widget build(BuildContext context)=>SizedBox(height:180,child:Row(crossAxisAlignment:CrossAxisAlignment.end,children:List.generate(values.length,(i)=>Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:3),child:Column(mainAxisAlignment:MainAxisAlignment.end,children:[Text(values[i].toStringAsFixed(1),style:const TextStyle(fontSize:9,color:muted)),Container(height:values[i]*42,decoration:BoxDecoration(color:bronze,borderRadius:BorderRadius.circular(5))),const SizedBox(height:5),Text(labels[i],style:const TextStyle(fontSize:10))]))))));
}
class TransactionDetailScreen extends StatelessWidget{
 const TransactionDetailScreen({super.key,required this.entry});final WalletTransaction entry;
 @override Widget build(BuildContext context)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('جزئیات تراکنش')),body:ListView(padding:const EdgeInsets.all(16),children:[CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Heading(entry.title,right:entry.kind),const SizedBox(height:12),detailRow('تاریخ',entry.date),detailRow('درآمد ناخالص',money(entry.gross)),detailRow('پورسانت',money(entry.commission)),detailRow('کسورات',money(entry.deductions)),detailRow('دریافتی خالص',(entry.net>=0?'+':'−')+money(entry.net)),if(entry.note.isNotEmpty)detailRow('توضیحات',entry.note)]))]);
}
Widget detailRow(String title,String value)=>Padding(padding:const EdgeInsets.symmetric(vertical:8),child:Row(children:[Expanded(child:Text(title,style:const TextStyle(color:muted))),Text(value,style:const TextStyle(fontWeight:FontWeight.w700))]));
String settlementLabel(SettlementStatus s)=>switch(s){SettlementStatus.pending=>'در انتظار بررسی',SettlementStatus.approved=>'تأیید شده',SettlementStatus.paid=>'پرداخت شده',SettlementStatus.rejected=>'رد شده'};
Color settlementColor(SettlementStatus s)=>s==SettlementStatus.paid?green:s==SettlementStatus.rejected?red:bronze;
class SettlementDetailScreen extends StatelessWidget{
 const SettlementDetailScreen({super.key,required this.entry});final SettlementRequest entry;
 @override Widget build(BuildContext context)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('جزئیات تسویه')),body:ListView(padding:const EdgeInsets.all(16),children:[CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Heading('درخواست تسویه'),StateTag(settlementLabel(entry.status),settlementColor(entry.status)),const SizedBox(height:12),detailRow('مبلغ درخواست',money(entry.amount)),detailRow('تاریخ ثبت',entry.date),detailRow('وضعیت',settlementLabel(entry.status)),detailRow('توضیحات',entry.note),if(entry.managerNote.isNotEmpty)detailRow('پیام مدیر',entry.managerNote)]))]);
}
Future<void> showSettlementRequest(BuildContext context,WalletProvider p)async{
 final amountController=TextEditingController();final noteController=TextEditingController();
 final result=await showDialog<(int,String)>(context:context,builder:(ctx)=>AlertDialog(title:const Text('درخواست تسویه'),content:Column(mainAxisSize:MainAxisSize.min,children:[Text('موجودی قابل درخواست: '+money(p.balance)),TextField(controller:amountController,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'مبلغ تسویه (تومان)')),TextField(controller:noteController,maxLines:2,decoration:const InputDecoration(labelText:'توضیحات'))]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('انصراف')),FilledButton(onPressed:(){final a=int.tryParse(amountController.text.replaceAll(',',''));if(a!=null&&a>0&&a<=p.balance)Navigator.pop(ctx,(a,noteController.text));},child:const Text('ثبت'))]));
 amountController.dispose();noteController.dispose();if(result==null)return;
 p.requestSettlement(result.$1,result.$2);if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('درخواست تسویه ثبت شد (Mock)')));
}
class ToolsScreen extends StatelessWidget{
 const ToolsScreen({super.key});
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
  Header('آرشکا','ابزارهای پرسنلی'),
  CardBox(child:InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const PersonnelProfileScreen())),child:Padding(padding:const EdgeInsets.all(12),child:Row(children:[const CircleAvatar(radius:28,backgroundColor:Color(0xFFF5EBDD),child:AppIcon(HugeIcons.strokeRoundedUser,color:brown,size:28)),const SizedBox(width:12),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('آرشکا',style:TextStyle(fontWeight:FontWeight.bold,fontSize:16)),Text('متخصص • پرسنل',style:TextStyle(color:muted)),Text('مشاهده و ویرایش پروفایل',style:TextStyle(fontSize:11,color:muted))])),const AppIcon(HugeIcons.strokeRoundedChevronLeft)])))),
  const SizedBox(height:10),
  ToolLink(HugeIcons.strokeRoundedInbox,'درخواست‌های مشتری','بررسی، مشاهده جزئیات و Swipe برای تصمیم',const CustomerRequestsScreen()),
  ToolLink(HugeIcons.strokeRoundedBeach,'درخواست مرخصی','ثبت درخواست و سوابق',const LeaveScreen()),
  ToolLink(HugeIcons.strokeRoundedUserGroup,'مشتریان من','مشتریان و سوابق مراجعه',const CustomersScreen()),
  ToolLink(HugeIcons.strokeRoundedNotification01,'اعلان‌ها','پیام‌ها و اطلاعیه‌ها',const NotificationsScreen()),
  ToolLink(HugeIcons.strokeRoundedClock01,'ساعت کاری','برنامه هفتگی و درخواست تغییر شیفت',const HoursScreen()),
  ToolLink(HugeIcons.strokeRoundedGridView,'UI Kit','کامپوننت‌های مشترک و حالت‌های UI',const UiKitScreen()),
  ToolLink(HugeIcons.strokeRoundedWallet01,'کیف پول و گزارش','درآمد، پرداخت و تسویه',const WalletScreen()),
  ToolLink(HugeIcons.strokeRoundedSettings01,'تنظیمات شخصی و برنامه','اعلان‌ها، ظاهر و تنظیمات اپ',const PersonnelSettingsScreen()),
  ToolLink(HugeIcons.strokeRoundedHelpCircle,'راهنما و پشتیبانی','راهنمای نسخه آزمایشی',const SupportScreen()),
  const SizedBox(height:10),const Text('فاز UI • بدون اتصال سرور',textAlign:TextAlign.center,style:TextStyle(color:muted,fontSize:11))
 ]);
}

class CustomerRequestsScreen extends StatefulWidget{const CustomerRequestsScreen({super.key});@override State<CustomerRequestsScreen> createState()=>_CustomerRequestsScreenState();}
class _CustomerRequestsScreenState extends State<CustomerRequestsScreen>{
 int filter=0;
 @override Widget build(BuildContext context)=>Consumer<DashboardProvider>(builder:(context,p,_) {
  final items=p.repo.bookings.where((b)=>filter==0?b.status==BookingStatus.pending:filter==1?b.status==BookingStatus.confirmed:b.status==BookingStatus.cancelled).toList();
  return Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('درخواست‌های مشتری'),actions:[Padding(padding:const EdgeInsets.all(12),child:Center(child:Text(digits(p.requests.toString()+' جدید'))))]),body:Column(children:[
   Padding(padding:const EdgeInsets.symmetric(horizontal:12,vertical:8),child:SegmentedButton<int>(segments:const [ButtonSegment(value:0,label:Text('جدید')),ButtonSegment(value:1,label:Text('پذیرفته')),ButtonSegment(value:2,label:Text('رد شده'))],selected:{filter},onSelectionChanged:(v)=>setState(()=>filter=v.first))),
   Expanded(child:items.isEmpty?const Center(child:Empty('درخواستی در این بخش نیست')):ListView.builder(padding:const EdgeInsets.all(12),itemCount:items.length,itemBuilder:(context,index){final b=items[index];return Padding(padding:const EdgeInsets.only(bottom:10),child:Dismissible(key:ValueKey('req-${b.id}'),direction:filter==0?DismissibleDirection.horizontal:DismissibleDirection.none,background:const SwipeBg(true),secondaryBackground:const SwipeBg(false),confirmDismiss:(direction)async{if(filter!=0)return false;final accepted=direction==DismissDirection.startToEnd;final ok=await showDialog<bool>(context:context,builder:(_)=>AlertDialog(title:Text(accepted?'پذیرش درخواست؟':'رد درخواست؟'),content:Text('درخواست ${b.customer} • ${b.service}'),actions:[TextButton(onPressed:()=>Navigator.pop(context,false),child:const Text('بازگشت')),FilledButton(onPressed:()=>Navigator.pop(context,true),child:Text(accepted?'قبول':'رد'))]));if(ok==true){p.respond(b.id,accepted);if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(accepted?'درخواست پذیرفته شد':'درخواست رد شد')));}return false;},child:RequestDetailCard(booking:b,onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>CustomerRequestDetailScreen(booking:b))))));}))
  ]));
 }
}

class RequestDetailCard extends StatelessWidget{const RequestDetailCard({super.key,required this.booking,required this.onTap});final Booking booking;final VoidCallback onTap;@override Widget build(BuildContext context)=>CardBox(child:InkWell(onTap:onTap,child:Row(children:[const CircleAvatar(backgroundColor:Color(0xFFF5EBDD),child:AppIcon(HugeIcons.strokeRoundedUser,color:brown)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(booking.customer,style:const TextStyle(fontWeight:FontWeight.bold)),Text(booking.service,style:const TextStyle(color:muted)),Text('${dateText(booking.date)} • ${booking.time}',style:const TextStyle(fontSize:12)),Text(money(booking.price),style:const TextStyle(fontWeight:FontWeight.bold,color:brown))])),const AppIcon(HugeIcons.strokeRoundedChevronLeft)])));}
class CustomerRequestDetailScreen extends StatelessWidget{const CustomerRequestDetailScreen({super.key,required this.booking});final Booking booking;@override Widget build(BuildContext context)=>Consumer<DashboardProvider>(builder:(context,p,_)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('جزئیات درخواست')),body:ListView(padding:const EdgeInsets.all(16),children:[CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Center(child:CircleAvatar(radius:36,backgroundColor:Color(0xFFF5EBDD),child:AppIcon(HugeIcons.strokeRoundedUser,color:brown,size:32))),const SizedBox(height:10),Center(child:Heading(booking.customer)),const SizedBox(height:14),_requestInfo('خدمت',booking.service),_requestInfo('تاریخ',dateText(booking.date)),_requestInfo('ساعت',booking.time),_requestInfo('مبلغ',money(booking.price)),_requestInfo('وضعیت',booking.status==BookingStatus.pending?'جدید':booking.status==BookingStatus.confirmed?'پذیرفته شده':'رد شده'),if(booking.note.isNotEmpty)_requestInfo('توضیحات',booking.note)])),if(booking.status==BookingStatus.pending)Row(children:[Expanded(child:OutlinedButton.icon(onPressed:(){p.respond(booking.id,false);Navigator.pop(context);},icon:const AppIcon(HugeIcons.strokeRoundedCancel01),label:const Text('رد درخواست'))),const SizedBox(width:10),Expanded(child:FilledButton.icon(onPressed:(){p.respond(booking.id,true);Navigator.pop(context);},icon:const AppIcon(HugeIcons.strokeRoundedCheck),label:const Text('قبول درخواست')))])]));}
Widget _requestInfo(String label,String value)=>Padding(padding:const EdgeInsets.symmetric(vertical:6),child:Row(children:[SizedBox(width:90,child:Text(label,style:const TextStyle(color:muted))),Expanded(child:Text(value,style:const TextStyle(fontWeight:FontWeight.w600)))]));}

class PersonnelProfileScreen extends StatefulWidget{const PersonnelProfileScreen({super.key});@override State<PersonnelProfileScreen> createState()=>_PersonnelProfileScreenState();}
class _PersonnelProfileScreenState extends State<PersonnelProfileScreen>{final name=TextEditingController(text:'آرشکا');final role=TextEditingController(text:'متخصص ناخن');final phone=TextEditingController(text:'۰۹۱۲۳۴۵۶۷۸۹');final bio=TextEditingController(text:'ارائه خدمات تخصصی زیبایی و مراقبت ناخن');bool active=true;@override void dispose(){name.dispose();role.dispose();phone.dispose();bio.dispose();super.dispose();}@override Widget build(BuildContext context)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('پروفایل پرسنل'),actions:[TextButton(onPressed:()=>setState(()=>active=!active),child:Text(active?'فعال':'غیرفعال'))]),body:ListView(padding:const EdgeInsets.all(16),children:[CardBox(child:Column(children:[const CircleAvatar(radius:48,backgroundColor:Color(0xFFF5EBDD),child:AppIcon(HugeIcons.strokeRoundedUser,color:brown,size:48)),const SizedBox(height:8),Text(name.text,style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),Text(role.text,style:const TextStyle(color:muted)),const SizedBox(height:8),StateTag(active?'پروفایل فعال':'پروفایل غیرفعال',active?green:red)])),CardBox(child:Column(children:[TextField(controller:name,decoration:const InputDecoration(labelText:'نام و نام خانوادگی'),onChanged:(_)=>setState((){})),TextField(controller:role,decoration:const InputDecoration(labelText:'عنوان شغلی / تخصص'),onChanged:(_)=>setState((){})),TextField(controller:phone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'شماره تماس')),TextField(controller:bio,maxLines:3,decoration:const InputDecoration(labelText:'معرفی کوتاه')),const SizedBox(height:12),SizedBox(width:double.infinity,child:FilledButton(onPressed:()=>ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('پروفایل ذخیره شد (Mock)'))),child:const Text('ذخیره تغییرات'))]))]));}

class PersonnelSettingsScreen extends StatefulWidget{const PersonnelSettingsScreen({super.key});@override State<PersonnelSettingsScreen> createState()=>_PersonnelSettingsScreenState();}
class _PersonnelSettingsScreenState extends State<PersonnelSettingsScreen>{bool notifications=true,bookingAlerts=true,leaveAlerts=true,dark=false,swipe=true,calendarReminders=true;String dateStyle='شمسی';@override Widget build(BuildContext context)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('تنظیمات')) ,body:ListView(padding:const EdgeInsets.all(16),children:[Heading('تنظیمات شخصی'),CardBox(child:Column(children:[SwitchListTile(value:notifications,onChanged:(v)=>setState(()=>notifications=v),title:const Text('فعال‌سازی اعلان‌ها')),SwitchListTile(value:bookingAlerts,onChanged:(v)=>setState(()=>bookingAlerts=v),title:const Text('اعلان درخواست نوبت')),SwitchListTile(value:leaveAlerts,onChanged:(v)=>setState(()=>leaveAlerts=v),title:const Text('اعلان وضعیت مرخصی')),SwitchListTile(value:calendarReminders,onChanged:(v)=>setState(()=>calendarReminders=v),title:const Text('یادآوری نوبت‌ها'))])),const SizedBox(height:10),Heading('تنظیمات برنامه'),CardBox(child:Column(children:[SwitchListTile(value:dark,onChanged:(v)=>setState(()=>dark=v),title:const Text('حالت تیره (نمایشی)')),SwitchListTile(value:swipe,onChanged:(v)=>setState(()=>swipe=v),title:const Text('فعال‌سازی Swipe درخواست‌ها')),ListTile(title:const Text('تقویم و تاریخ'),subtitle:Text('نمایش تاریخ: $dateStyle'),trailing:DropdownButton<String>(value:dateStyle,items:['شمسی','میلادی'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>dateStyle=v))),ListTile(title:const Text('نسخه برنامه'),subtitle:const Text('Personnel PWA • UI Prototype')),const SizedBox(height:8),SizedBox(width:double.infinity,child:OutlinedButton.icon(onPressed:()=>showAboutDialog(context:context,applicationName:'Personnel PWA',applicationVersion:'1.0.0',applicationLegalese:'نسخه آزمایشی پرسنل'),icon:const AppIcon(HugeIcons.strokeRoundedInformationCircle),label:const Text('درباره برنامه')))])),const SizedBox(height:8),const Text('تنظیمات در این نسخه فقط در همین نشست اعمال می‌شوند.',textAlign:TextAlign.center,style:TextStyle(color:muted,fontSize:11))]);}
}

class LeaveScreen extends StatefulWidget{const LeaveScreen({super.key});@override State<LeaveScreen> createState()=>_LeaveScreenState();}
class _LeaveScreenState extends State<LeaveScreen>{DateTime from=DateTime.now().add(const Duration(days:1)),to=DateTime.now().add(const Duration(days:1));String type='روزانه',start='09:00',end='17:00';final note=TextEditingController();@override void dispose(){note.dispose();super.dispose();}
Future<void> pickDate(bool isStart)async{final picked=await showDatePicker(context:context,initialDate:isStart?from:to,firstDate:DateTime.now().subtract(const Duration(days:1)),lastDate:DateTime.now().add(const Duration(days:365)));if(picked!=null)setState((){if(isStart){from=picked;if(to.isBefore(from))to=from;}else{to=picked.isBefore(from)?from:picked;}});}
Future<String?> pickTime(String initial)async{final parts=initial.split(':');final t=await showTimePicker(context:context,initialTime:TimeOfDay(hour:int.tryParse(parts[0])??9,minute:int.tryParse(parts[1])??0));return t==null?null:'${t.hour.toString().padLeft(2,'0')}:${t.minute.toString().padLeft(2,'0')}';}
String timeFa(String s)=>digits(s);
@override Widget build(BuildContext context)=>Consumer<LeaveProvider>(builder:(context,p,_)=>ListView(padding:const EdgeInsets.all(16),children:[
 Header('درخواست مرخصی','ثبت درخواست و پیگیری وضعیت'),
 CardBox(child:Column(children:[
 DropdownButtonFormField<String>(value:type,decoration:const InputDecoration(labelText:'نوع مرخصی'),items:['ساعتی','روزانه','استعلاجی','بدون حقوق'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>type=v??type)),
 const SizedBox(height:8),Row(children:[Expanded(child:DatePick('از تاریخ',from,()=>pickDate(true))),const SizedBox(width:8),Expanded(child:DatePick('تا تاریخ',to,()=>pickDate(false)))]),
 if(type=='ساعتی')Padding(padding:const EdgeInsets.only(top:10),child:Row(children:[Expanded(child:OutlinedButton(onPressed:()async{final v=await pickTime(start);if(v!=null)setState(()=>start=v);},child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('ساعت شروع',style:TextStyle(fontSize:11,color:muted)),Text(timeFa(start),style:const TextStyle(fontWeight:FontWeight.bold))]))),const SizedBox(width:8),Expanded(child:OutlinedButton(onPressed:()async{final v=await pickTime(end);if(v!=null)setState(()=>end=v);},child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('ساعت پایان',style:TextStyle(fontSize:11,color:muted)),Text(timeFa(end),style:const TextStyle(fontWeight:FontWeight.bold))])))])),
 TextField(controller:note,maxLines:3,decoration:const InputDecoration(labelText:'دلیل و توضیحات')),
 const SizedBox(height:10),SizedBox(width:double.infinity,child:FilledButton(onPressed:p.busy?null:()async{if(type=='ساعتی'&&end.compareTo(start)<=0){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('ساعت پایان باید بعد از ساعت شروع باشد')));return;}await p.add(from,to,type,note.text,startTime:type=='ساعتی'?start:'',endTime:type=='ساعتی'?end:'');note.clear();if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('درخواست ثبت شد (آزمایشی)')));},child:Text(p.busy?'در حال ثبت…':'ثبت درخواست'))])),
 const SizedBox(height:12),Heading('سوابق درخواست'),
 SegmentedButton<int>(segments:const [ButtonSegment(value:0,label:Text('همه')),ButtonSegment(value:3,label:Text('در انتظار')),ButtonSegment(value:1,label:Text('تأیید')),ButtonSegment(value:2,label:Text('رد شده'))],selected:{p.filter},onSelectionChanged:(v)=>p.setFilter(v.first)),
 const SizedBox(height:8),...p.list.map((l)=>CardBox(child:InkWell(onTap:()=>showLeaveDetail(context,l,p),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Row(children:[Expanded(child:Text(l.type,style:const TextStyle(fontWeight:FontWeight.bold))),StateTag(l.status==LeaveStatus.pending?'در انتظار':l.status==LeaveStatus.approved?'تأیید شده':l.status==LeaveStatus.rejected?'رد شده':'لغو شده',l.status==LeaveStatus.pending?bronze:l.status==LeaveStatus.approved?green:l.status==LeaveStatus.rejected?red:muted)]),
 Text('${dateText(l.from)} تا ${dateText(l.to)}'),if(l.type=='ساعتی')Text('${digits(l.startTime)} تا ${digits(l.endTime)}',style:const TextStyle(color:brown)),if(l.note.isNotEmpty)Text(l.note,maxLines:1,overflow:TextOverflow.ellipsis),
 if(l.status==LeaveStatus.pending)Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:()=>showDialog<bool>(context:context,builder:(_)=>AlertDialog(title:const Text('لغو درخواست مرخصی؟'),content:const Text('این درخواست هنوز در انتظار بررسی است.'),actions:[TextButton(onPressed:()=>Navigator.pop(context,false),child:const Text('بازگشت')),FilledButton(onPressed:()=>Navigator.pop(context,true),child:const Text('لغو درخواست'))])).then((ok){if(ok==true)p.cancel(l);}),icon:const AppIcon(HugeIcons.strokeRoundedCancelCircle),label:const Text('لغو درخواست')))
 ])))),
 ]));
}
void showLeaveDetail(BuildContext context,LeaveRequest l,LeaveProvider p)=>showModalBottomSheet<void>(context:context,isScrollControlled:true,builder:(_)=>SafeArea(child:Padding(padding:const EdgeInsets.all(20),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
 Heading('جزئیات درخواست مرخصی'),_requestInfo('نوع',l.type),_requestInfo('تاریخ',dateText(l.from)+(l.to==l.from?'':' تا '+dateText(l.to))),if(l.type=='ساعتی')_requestInfo('ساعت',digits(l.startTime)+' تا '+digits(l.endTime)),_requestInfo('وضعیت',l.status==LeaveStatus.pending?'در انتظار بررسی':l.status==LeaveStatus.approved?'تأیید شده':l.status==LeaveStatus.rejected?'رد شده':'لغو شده'),_requestInfo('توضیحات',l.note.isEmpty?'—':l.note),if(l.status==LeaveStatus.rejected)_requestInfo('دلیل رد مدیر',l.rejectionReason.isEmpty?'دلیلی ثبت نشده':l.rejectionReason),if(l.status==LeaveStatus.pending)SizedBox(width:double.infinity,child:OutlinedButton.icon(onPressed:(){p.cancel(l);Navigator.pop(context);},icon:const AppIcon(HugeIcons.strokeRoundedCancelCircle),label:const Text('لغو درخواست')))
 ]))));
}
class CustomersScreen extends StatelessWidget {
 const CustomersScreen({super.key});
 @override
 Widget build(BuildContext context) {
  return Scaffold(
   backgroundColor:bg,
   appBar:AppBar(title:const Text('مشتریان من')),
   body:Consumer<CustomerProvider>(builder:(context,p,_) {
    return ListView(padding:const EdgeInsets.all(16),children:[
     TextField(onChanged:p.query,decoration:const InputDecoration(prefixIcon:AppIcon(HugeIcons.strokeRoundedSearch01),hintText:'جستجوی نام یا شماره')),
     const SizedBox(height:8),
     SegmentedButton<int>(
      segments:const [ButtonSegment(value:0,label:Text('همه')),ButtonSegment(value:1,label:Text('وفادار')),ButtonSegment(value:2,label:Text('جدید'))],
      selected:{p.segment},onSelectionChanged:(v)=>p.setSegment(v.first)),
     Row(children:[
      const Text('مرتب‌سازی'),const SizedBox(width:8),
      Expanded(child:DropdownButton<int>(
       isExpanded:true,value:p.sort,
       items:const [DropdownMenuItem(value:0,child:Text('پیش‌فرض')),DropdownMenuItem(value:1,child:Text('کمترین مراجعه')),DropdownMenuItem(value:2,child:Text('نام نزولی')),DropdownMenuItem(value:3,child:Text('نام صعودی'))],
       onChanged:(v){if(v!=null)p.setSort(v);}
      ))
     ]),
     Heading('لیست مشتریان',right:digits(p.list.length.toString())+' نفر'),
     if(p.list.isEmpty)const Empty('مشتری یافت نشد'),
     ...p.list.map((c)=>CardBox(child:ListTile(
      leading:const CircleAvatar(backgroundColor:Color(0xFFF5EBDD),child:AppIcon(HugeIcons.strokeRoundedUser,color:brown)),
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
 const CustomerProfileScreen({super.key,required this.customer});
 final Customer customer;
 @override
 Widget build(BuildContext context)=>Consumer<CustomerProvider>(builder:(context,p,_) {
  final bookings=p.history(customer);
  final total=bookings.fold<int>(0,(sum,b)=>sum+b.price);
  return Scaffold(
   backgroundColor:bg,
   appBar:AppBar(title:const Text('پروفایل مشتری')),
   body:ListView(padding:const EdgeInsets.all(16),children:[
    CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Row(children:[
      const CircleAvatar(radius:28,backgroundColor:Color(0xFFF5EBDD),child:AppIcon(HugeIcons.strokeRoundedUser,color:brown,size:26)),
      const SizedBox(width:12),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       Text(customer.name,style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
       StateTag(customer.isLoyal?'مشتری وفادار':customer.isNew?'مشتری جدید':'فعال',customer.isLoyal?green:bronze)
      ]))
     ]),
     ListTile(title:const Text('شماره تماس'),subtitle:Text(customer.phone),trailing:IconButton(icon:const AppIcon(HugeIcons.strokeRoundedCopy,color:brown),onPressed:()=>Clipboard.setData(ClipboardData(text:customer.phone)))),
     if(customer.email.isNotEmpty)ListTile(title:const Text('ایمیل'),subtitle:Text(customer.email)),
     ListTile(title:const Text('عضویت از'),subtitle:Text(customer.joined)),
     ListTile(title:const Text('امتیاز وفاداری'),subtitle:Text(digits(customer.points.toString())+' امتیاز')),
     if(customer.address.isNotEmpty)ListTile(title:const Text('آدرس'),subtitle:Text(customer.address)),
     if(customer.note.isNotEmpty)ListTile(title:const Text('یادداشت'),subtitle:Text(customer.note)),
     SizedBox(width:double.infinity,child:FilledButton.icon(
      onPressed:()=>launchUrl(Uri.parse('tel:'+customer.phone.replaceAll('۰','0').replaceAll('۱','1').replaceAll('۲','2').replaceAll('۳','3').replaceAll('۴','4').replaceAll('۵','5').replaceAll('۶','6').replaceAll('۷','7').replaceAll('۸','8').replaceAll('۹','9'))),
      icon:const AppIcon(HugeIcons.strokeRoundedCall),label:const Text('تماس با مشتری')
     ))
    ])),
    Row(children:[
     Expanded(child:StatCard('مراجعه',digits(customer.visits.toString())+' بار',HugeIcons.strokeRoundedRepeat)),
     Expanded(child:StatCard('مجموع مبلغ',money(total),HugeIcons.strokeRoundedMoney01))
    ]),
    Heading('تاریخچه نوبت‌ها',right:digits(bookings.length.toString())+' نوبت'),
    if(bookings.isEmpty)const Empty('تاریخچه‌ای موجود نیست'),
    ...bookings.map((b)=>CardBox(child:ListTile(
     title:Text(b.service),subtitle:Text(dateText(b.date)+' • '+b.time+' • '+statusLabel(b.status)),
     trailing:Text(money(b.price),style:const TextStyle(fontWeight:FontWeight.bold,color:brown))
    ))),
    Heading('تاریخچه خدمات و مبالغ'),
    ...bookings.map((b)=>CardBox(child:ListTile(
     leading:const AppIcon(HugeIcons.strokeRoundedReceipt,color:bronze),title:Text(b.service),subtitle:Text(dateText(b.date)),trailing:Text(money(b.price))
    )))
   ])
  );
 });
}
class NotificationsScreen extends StatelessWidget {
 const NotificationsScreen({super.key});
 @override Widget build(BuildContext context)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('اعلان‌ها'),actions:[IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const NotificationSettingsScreen())),icon:const AppIcon(HugeIcons.strokeRoundedSettings01)),TextButton(onPressed:()=>context.read<NoticeProvider>().readAll(),child:const Text('خواندن همه'))]),body:Consumer<NoticeProvider>(builder:(context,p,_)=>ListView(padding:const EdgeInsets.all(16),children:[
 Wrap(spacing:6,runSpacing:6,children:[FilterChip(label:const Text('همه'),selected:p.filter==null,onSelected:(_)=>p.setFilter(null)),FilterChip(label:const Text('نوبت'),selected:p.filter==NoticeCategory.booking,onSelected:(_)=>p.setFilter(NoticeCategory.booking)),FilterChip(label:const Text('مرخصی'),selected:p.filter==NoticeCategory.leave,onSelected:(_)=>p.setFilter(NoticeCategory.leave)),FilterChip(label:const Text('تسویه'),selected:p.filter==NoticeCategory.settlement,onSelected:(_)=>p.setFilter(NoticeCategory.settlement)),FilterChip(label:const Text('مدیر'),selected:p.filter==NoticeCategory.manager,onSelected:(_)=>p.setFilter(NoticeCategory.manager))]),
 SwitchListTile(value:p.unreadOnly,onChanged:p.setUnreadOnly,title:const Text('فقط خوانده‌نشده‌ها'),contentPadding:EdgeInsets.zero),
 if(p.list.isEmpty)const Empty('اعلانی برای این فیلتر نیست'),
 ...p.list.map((n)=>CardBox(child:ListTile(leading:AppIcon(_noticeIcon(n.category),color:n.read?muted:bronze),title:Text(n.title,style:TextStyle(fontWeight:n.read?FontWeight.normal:FontWeight.bold)),subtitle:Text(n.body+' • '+n.date),trailing:n.read?const AppIcon(HugeIcons.strokeRoundedCheck,color:muted):const AppIcon(HugeIcons.strokeRoundedCircle,color:bronze,size:9),onTap:(){p.read(n);Navigator.push(context,MaterialPageRoute(builder:(_)=>NoticeDetailScreen(notice:n)));})))
 ])));
}
AppIconData _noticeIcon(NoticeCategory c)=>switch(c){NoticeCategory.booking=>HugeIcons.strokeRoundedCalendar01,NoticeCategory.leave=>HugeIcons.strokeRoundedCalendarRemove01,NoticeCategory.settlement=>HugeIcons.strokeRoundedWallet01,NoticeCategory.manager=>HugeIcons.strokeRoundedUserShield01,NoticeCategory.general=>HugeIcons.strokeRoundedNotification01};
class NoticeDetailScreen extends StatelessWidget {
 const NoticeDetailScreen({super.key,required this.notice});final Notice notice;
 @override Widget build(BuildContext context)=>Scaffold(
 backgroundColor:bg,
 appBar:AppBar(title:const Text('جزئیات اعلان')),
 body:ListView(padding:const EdgeInsets.all(16),children:[
 CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 AppIcon(_noticeIcon(notice.category),color:bronze,size:32),
 Text(notice.title,style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
 Text(notice.date,style:const TextStyle(color:muted)),
 const Divider(),
 Text(notice.details.isEmpty?notice.body:notice.details,style:const TextStyle(height:1.8)),
 StateTag('خوانده شده',green)
 ]))
 ])
 );
}
class NotificationSettingsScreen extends StatefulWidget{const NotificationSettingsScreen({super.key});@override State<NotificationSettingsScreen> createState()=>_NotificationSettingsScreenState();}
class _NotificationSettingsScreenState extends State<NotificationSettingsScreen>{bool all=true,booking=true,leave=true,settlement=true,manager=true,reminder=true;@override Widget build(BuildContext context)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('تنظیمات اعلان‌ها')),body:ListView(padding:const EdgeInsets.all(16),children:[CardBox(child:Column(children:[SwitchListTile(value:all,onChanged:(v)=>setState(()=>all=v),title:const Text('فعال‌سازی اعلان‌ها')),SwitchListTile(value:booking&&all,onChanged:all?(v)=>setState(()=>booking=v):null,title:const Text('نوبت‌ها')),SwitchListTile(value:leave&&all,onChanged:all?(v)=>setState(()=>leave=v):null,title:const Text('مرخصی‌ها')),SwitchListTile(value:settlement&&all,onChanged:all?(v)=>setState(()=>settlement=v):null,title:const Text('تسویه‌ها')),SwitchListTile(value:manager&&all,onChanged:all?(v)=>setState(()=>manager=v):null,title:const Text('پیام‌های مدیر')),SwitchListTile(value:reminder&&all,onChanged:all?(v)=>setState(()=>reminder=v):null,title:const Text('یادآوری‌ها'))])),const Text('تنظیمات نمایشی هستند و در نسخه فعلی ذخیره نمی‌شوند.',textAlign:TextAlign.center,style:TextStyle(color:muted,fontSize:12))]);}}
class HoursScreen extends StatelessWidget{
 const HoursScreen({super.key});
 @override Widget build(BuildContext context)=>Consumer<ShiftProvider>(builder:(context,p,_)=>Scaffold(
  backgroundColor:bg,
  appBar:AppBar(title:const Text('برنامه شیفت من'),actions:[IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ShiftRequestsScreen())),icon:const AppIcon(HugeIcons.strokeRoundedHistory))]),
  body:ListView(padding:const EdgeInsets.all(16),children:[
   Header('برنامه هفتگی','شیفت‌ها، تعطیلات و درخواست تغییر'),
   CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    const Text('خلاصه هفته',style:TextStyle(fontWeight:FontWeight.bold)),
    const SizedBox(height:8),
    Row(children:[Expanded(child:StatCard('روز کاری',digits(p.shifts.where((s)=>!s.isHoliday).length.toString()),HugeIcons.strokeRoundedWork)),Expanded(child:StatCard('روز تعطیل',digits(p.shifts.where((s)=>s.isHoliday).length.toString()),HugeIcons.strokeRoundedBeach))])
   ])),
   ...p.shifts.map((s)=>CardBox(child:ListTile(
    leading:CircleAvatar(backgroundColor:s.isHoliday?red.withOpacity(.1):const Color(0xFFF5EBDD),child:AppIcon(s.isHoliday?HugeIcons.strokeRoundedBeach:HugeIcons.strokeRoundedClock01,color:s.isHoliday?red:brown)),
    title:Text(s.dayName,style:const TextStyle(fontWeight:FontWeight.bold)),
    subtitle:Text(s.isHoliday?'تعطیل'+(s.note.isNotEmpty?' • '+s.note:''):'${digits(s.start)} تا ${digits(s.end)}'),
    trailing:const AppIcon(HugeIcons.strokeRoundedChevronLeft),
    onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>ShiftDetailScreen(weekday:s.weekday)))
   ))),
   Heading('درخواست‌های تغییر شیفت',right:digits(p.requests.where((r)=>r.status==ShiftRequestStatus.pending).length.toString()+' در انتظار')),
   if(p.requests.isEmpty)const Empty('درخواست تغییر برنامه‌ای ثبت نشده است'),
   ...p.requests.take(3).map((r)=>CardBox(child:ListTile(title:Text(r.dayName),subtitle:Text('${digits(r.requestedStart)} تا ${digits(r.requestedEnd)} • ${r.reason}'),trailing:StateTag('در انتظار',bronze))))
  ])
 ));
}
class ShiftDetailScreen extends StatefulWidget{const ShiftDetailScreen({super.key,required this.weekday});final int weekday;@override State<ShiftDetailScreen> createState()=>_ShiftDetailScreenState();}
class _ShiftDetailScreenState extends State<ShiftDetailScreen>{
 final startCtrl=TextEditingController(),endCtrl=TextEditingController(),noteCtrl=TextEditingController();
 @override void initState(){super.initState();final s=context.read<ShiftProvider>().shiftFor(widget.weekday);startCtrl.text=s.start;endCtrl.text=s.end;noteCtrl.text=s.note;}
 @override void dispose(){startCtrl.dispose();endCtrl.dispose();noteCtrl.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Consumer<ShiftProvider>(builder:(context,p,_) {
  final s=p.shiftFor(widget.weekday);
  return Scaffold(backgroundColor:bg,appBar:AppBar(title:Text('جزئیات شیفت • '+s.dayName)),body:ListView(padding:const EdgeInsets.all(16),children:[
   CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(s.dayName,style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
    const SizedBox(height:10),
    SwitchListTile(value:s.isHoliday,onChanged:(v)=>p.updateShift(s.weekday,holiday:v),title:const Text('این روز تعطیل است'),contentPadding:EdgeInsets.zero),
    if(!s.isHoliday)Row(children:[Expanded(child:TextField(controller:startCtrl,keyboardType:TextInputType.datetime,decoration:const InputDecoration(labelText:'شروع • HH:mm'))),const SizedBox(width:8),Expanded(child:TextField(controller:endCtrl,keyboardType:TextInputType.datetime,decoration:const InputDecoration(labelText:'پایان • HH:mm')))]),
    TextField(controller:noteCtrl,decoration:const InputDecoration(labelText:'توضیحات / یادداشت روز')),
    const SizedBox(height:10),
    FilledButton.icon(onPressed:()=>_save(p,s),icon:const AppIcon(HugeIcons.strokeRoundedSave),label:const Text('ذخیره برنامه روز'))
   ])),
   if(!s.isHoliday)CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('درخواست تغییر شیفت',style:TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:8),Text('درخواست تغییر ساعت ثبت می‌شود و نیاز به تأیید مدیر دارد.'),OutlinedButton.icon(onPressed:()=>_request(context,p,s),icon:const AppIcon(HugeIcons.strokeRoundedCalendarAdd01),label:const Text('درخواست تغییر برنامه'))]))
  ]));
 });
 void _save(ShiftProvider p,WorkShift s){
  final a=startCtrl.text.trim(),b=endCtrl.text.trim();
  if(!RegExp(r'^([01]?[0-9]|2[0-3]):[0-5][0-9]$').hasMatch(a)||!RegExp(r'^([01]?[0-9]|2[0-3]):[0-5][0-9]$').hasMatch(b)||b.compareTo(a)<=0){
   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('ساعت شروع و پایان معتبر وارد کنید. پایان باید بعد از شروع باشد.')));return;
  }
  p.updateShift(s.weekday,start:a,end:b,note:noteCtrl.text);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('برنامه روز ذخیره شد')));
 }
 Future<void> _request(BuildContext context,ShiftProvider p,WorkShift s)async{
  final a=TextEditingController(text:s.start),b=TextEditingController(text:s.end),reason=TextEditingController();
  await showDialog(context:context,builder:(ctx)=>AlertDialog(title:Text('درخواست تغییر • '+s.dayName),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:a,decoration:const InputDecoration(labelText:'ساعت شروع جدید')),TextField(controller:b,decoration:const InputDecoration(labelText:'ساعت پایان جدید')),TextField(controller:reason,decoration:const InputDecoration(labelText:'دلیل درخواست'))]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('انصراف')),FilledButton(onPressed:(){if(!RegExp(r'^([01]?[0-9]|2[0-3]):[0-5][0-9]{ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('اطلاعات درخواست را کامل و معتبر وارد کنید.')));return;}p.requestChange(s.weekday,a.text,b.text,reason.text.trim());Navigator.pop(ctx);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('درخواست تغییر شیفت ثبت شد')));},child:const Text('ثبت درخواست'))]);
  a.dispose();b.dispose();reason.dispose();
 }
}
class ShiftRequestsScreen extends StatelessWidget{const ShiftRequestsScreen({super.key});@override Widget build(BuildContext context)=>Consumer<ShiftProvider>(builder:(context,p,_)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('درخواست‌های تغییر شیفت')),body:ListView(padding:const EdgeInsets.all(16),children:[if(p.requests.isEmpty)const Empty('درخواستی ثبت نشده است'),...p.requests.map((r)=>CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(r.dayName,style:const TextStyle(fontWeight:FontWeight.bold)),Text('${digits(r.requestedStart)} تا ${digits(r.requestedEnd)}'),Text(r.reason,style:const TextStyle(color:muted)),StateTag(r.status==ShiftRequestStatus.pending?'در انتظار':r.status==ShiftRequestStatus.approved?'تأیید شده':'رد شده',r.status==ShiftRequestStatus.pending?bronze:r.status==ShiftRequestStatus.approved?green:red),if(r.managerReason.isNotEmpty)Text('دلیل مدیر: '+r.managerReason),if(r.status==ShiftRequestStatus.pending)TextButton(onPressed:()=>p.cancelRequest(r),child:const Text('لغو درخواست'))]))]) ));
}
class UiKitScreen extends StatefulWidget{const UiKitScreen({super.key});@override State<UiKitScreen> createState()=>_UiKitScreenState();}
class _UiKitScreenState extends State<UiKitScreen>{
 final formKey=GlobalKey<FormState>();final nameCtrl=TextEditingController();
 @override void dispose(){nameCtrl.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('UI Kit و اجزای مشترک')),body:LayoutBuilder(builder:(context,box)=>ListView(padding:const EdgeInsets.all(16),children:[
  Header('کامپوننت‌های مشترک','نمایش نمونه وضعیت‌ها و الگوهای یکپارچه'),
  CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Loading / Skeleton',style:TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:10),Container(height:14,width:130,decoration:BoxDecoration(color:line,borderRadius:BorderRadius.circular(20))),const SizedBox(height:8),Container(height:10,decoration:BoxDecoration(color:line,borderRadius:BorderRadius.circular(20))),const SizedBox(height:8),Container(height:70,decoration:BoxDecoration(color:line.withOpacity(.5),borderRadius:BorderRadius.circular(14)))])),
  const Heading('Empty State'),const Empty('موردی برای نمایش وجود ندارد'),
  CardBox(child:Wrap(spacing:8,runSpacing:8,children:[OutlinedButton(onPressed:()=>showDialog(context:context,builder:(_)=>AlertDialog(title:const Text('Dialog یکپارچه'),content:const Text('الگوی تأیید و هشدار برای استفاده در صفحات.'),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('بستن')),FilledButton(onPressed:()=>Navigator.pop(context),child:const Text('تأیید'))])),child:const Text('نمایش Dialog')),OutlinedButton(onPressed:()=>showModalBottomSheet(context:context,backgroundColor:bg,showDragHandle:true,builder:(_)=>Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[const Text('Bottom Sheet مشترک',style:TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:12),const Text('الگوی انتخاب، جزئیات و اکشن‌های سریع'),FilledButton(onPressed:()=>Navigator.pop(context),child:const Text('بستن'))]))),child:const Text('نمایش Bottom Sheet')),FilledButton(onPressed:()=>ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('عملیات با موفقیت انجام شد'))),child:const Text('پیام موفقیت')),TextButton(onPressed:()=>ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('نمونه پیام خطا / Validation'))),child:const Text('پیام خطا'))])),
  CardBox(child:Form(key:formKey,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('فرم و Validation',style:TextStyle(fontWeight:FontWeight.bold)),TextFormField(controller:nameCtrl,decoration:const InputDecoration(labelText:'نام (اجباری)'),validator:(v)=>v==null||v.trim().isEmpty?'این فیلد الزامی است':null),const SizedBox(height:8),FilledButton(onPressed:()=>formKey.currentState?.validate(),child:const Text('بررسی فرم'))])),
  CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Responsive Preview',style:TextStyle(fontWeight:FontWeight.bold)),Text(box.maxWidth<600?'حالت موبایل':'حالت تبلت / دسکتاپ'),Wrap(spacing:8,runSpacing:8,children:[SizedBox(width:box.maxWidth<600?box.maxWidth:150,child:StatCard('موبایل','تک ستون',HugeIcons.strokeRoundedSmartPhone01)),SizedBox(width:box.maxWidth<600?box.maxWidth:150,child:StatCard('تبلت','چند ستون',HugeIcons.strokeRoundedTablet01)),SizedBox(width:box.maxWidth<600?box.maxWidth:150,child:StatCard('دسکتاپ','عرض بیشتر',HugeIcons.strokeRoundedComputer))])]))
 ])));
}
class SupportScreen extends StatelessWidget{const SupportScreen({super.key});@override Widget build(BuildContext context)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('راهنما')),body:const Padding(padding:EdgeInsets.all(16),child:CardBox(child:Text('• مرخصی پس از تأیید مدیر نهایی می‌شود.\n• تغییر یا لغو نوبت نیازمند تأیید مدیر است.\n• مبالغ کیف پول و تراکنش‌ها آزمایشی هستند.\n• اعلان‌ها در این نسخه نمونه محلی هستند.',style:TextStyle(height:2)))));}
class Header extends StatelessWidget{const Header(this.title,this.subtitle,{this.onTap,this.badge=0});final String title,subtitle;final VoidCallback? onTap;final int badge;@override Widget build(BuildContext context)=>Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:21,fontWeight:FontWeight.w900,color:ink)),Text(subtitle,style:const TextStyle(fontSize:12,color:muted))])),if(onTap!=null)IconButton(onPressed:onTap,icon:Stack(children:[AppIcon(HugeIcons.strokeRoundedNotification01,color:brown),if(badge>0)const Positioned(right:0,top:0,child:CircleAvatar(radius:4,backgroundColor:red))]))]);}
class Heading extends StatelessWidget{const Heading(this.text,{this.right});final String text;final String? right;@override Widget build(BuildContext context)=>Row(children:[Expanded(child:Text(text,style:const TextStyle(fontSize:15,fontWeight:FontWeight.bold,color:ink))),if(right!=null)Text(right!,style:const TextStyle(color:bronze,fontSize:11))]);}
class CardBox extends StatelessWidget{const CardBox({super.key,required this.child});final Widget child;@override Widget build(BuildContext context)=>Container(margin:const EdgeInsets.only(bottom:10),decoration:BoxDecoration(color:Colors.white.withOpacity(.8),border:Border.all(color:line),borderRadius:BorderRadius.circular(18),boxShadow:[BoxShadow(color:brown.withOpacity(.04),blurRadius:14,offset:const Offset(0,4))]),padding:const EdgeInsets.all(14),child:child);}
class HeroCard extends StatelessWidget{const HeroCard(this.title,this.amount,this.subtitle,this.metrics);final String title,amount,subtitle;final List<(String,String,AppIconData)> metrics;@override Widget build(BuildContext context)=>CardBox(child:Container(decoration:BoxDecoration(color:brown,borderRadius:BorderRadius.circular(14)),padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:Colors.white70)),Text(amount,style:const TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.bold)),Text(subtitle,style:const TextStyle(color:Colors.white70,fontSize:11)),const SizedBox(height:12),Row(children:metrics.map((m)=>Expanded(child:Container(margin:const EdgeInsetsDirectional.only(end:6),padding:const EdgeInsets.all(9),decoration:BoxDecoration(color:Colors.white.withOpacity(.15),borderRadius:BorderRadius.circular(12)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[AppIcon(m.$3,color:Colors.white70,size:17),Text(m.$2,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),Text(m.$1,style:const TextStyle(color:Colors.white70,fontSize:10))]))).toList())])));}
class StatCard extends StatelessWidget{const StatCard(this.title,this.value,this.icon);final String title,value;final AppIconData icon;@override Widget build(BuildContext context)=>CardBox(child:Row(children:[AppIcon(icon,color:bronze),const SizedBox(width:8),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(value,style:const TextStyle(fontWeight:FontWeight.bold)),Text(title,style:const TextStyle(color:muted,fontSize:11))]))]));}
class BookingCard extends StatelessWidget{const BookingCard(this.booking,{this.action,this.onTap});final Booking booking;final VoidCallback? action,onTap;@override Widget build(BuildContext context)=>CardBox(child:Column(children:[InkWell(onTap:onTap,child:Row(children:[Container(width:52,padding:const EdgeInsets.symmetric(vertical:8),decoration:BoxDecoration(color:const Color(0xFFF5EBDD),borderRadius:BorderRadius.circular(10)),child:Text(booking.time,textAlign:TextAlign.center)),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(booking.customer,style:const TextStyle(fontWeight:FontWeight.bold)),Text(booking.service,style:const TextStyle(color:muted,fontSize:11))])),StateTag(statusLabel(booking.status),booking.status==BookingStatus.pending?bronze:booking.status==BookingStatus.completed?green:booking.status==BookingStatus.cancelled?red:brown)])),if(booking.requestType!=null)Padding(padding:const EdgeInsets.only(top:8),child:Row(children:[AppIcon(HugeIcons.strokeRoundedInformationCircle,color:booking.requestStatus==BookingRequestStatus.pending?bronze:booking.requestStatus==BookingRequestStatus.approved?green:red,size:16),const SizedBox(width:5),Expanded(child:Text(booking.requestType==BookingRequestType.move?'درخواست تغییر • '+requestStatusLabel(booking.requestStatus):'درخواست لغو • '+requestStatusLabel(booking.requestStatus),style:const TextStyle(fontSize:11,color:muted)))])),if(action!=null)Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:action,icon:const AppIcon(HugeIcons.strokeRoundedMoreHorizontal),label:const Text('مدیریت نوبت')))]));}
class RequestCard extends StatelessWidget{const RequestCard(this.booking,this.accept,this.reject);final Booking booking;final VoidCallback accept,reject;@override Widget build(BuildContext context)=>Dismissible(key:ValueKey(booking.id),background:const SwipeBg(true),secondaryBackground:const SwipeBg(false),confirmDismiss:(direction)async{if(direction==DismissDirection.startToEnd){accept();ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('درخواست پذیرفته شد')));}else{reject();ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('درخواست رد شد')));}return true;},child:CardBox(child:Row(children:[const CircleAvatar(backgroundColor:Color(0xFFF5EBDD),child:AppIcon(HugeIcons.strokeRoundedUser,color:brown)),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(booking.customer,style:const TextStyle(fontWeight:FontWeight.bold)),Text(booking.service,style:const TextStyle(color:muted,fontSize:11)),Text(dateText(booking.date)+' • '+booking.time,style:const TextStyle(fontSize:11))])),const AppIcon(HugeIcons.strokeRoundedSwipeRight01,color:bronze)])));}
class SwipeBg extends StatelessWidget{const SwipeBg(this.accept);final bool accept;@override Widget build(BuildContext context)=>Container(alignment:accept?Alignment.centerRight:Alignment.centerLeft,padding:const EdgeInsets.symmetric(horizontal:20),decoration:BoxDecoration(color:accept?green:red,borderRadius:BorderRadius.circular(16)),child:AppIcon(accept?HugeIcons.strokeRoundedCheckmarkCircle01:HugeIcons.strokeRoundedCancel01,color:Colors.white));}
class StateTag extends StatelessWidget{const StateTag(this.label,this.color);final String label;final Color color;@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:5),decoration:BoxDecoration(color:color.withOpacity(.12),borderRadius:BorderRadius.circular(30)),child:Text(label,style:TextStyle(color:color,fontSize:10,fontWeight:FontWeight.bold)));}
class Empty extends StatelessWidget{const Empty(this.label);final String label;@override Widget build(BuildContext context)=>CardBox(child:Center(child:Text(label,style:const TextStyle(color:muted))));}
class ToolLink extends StatelessWidget{const ToolLink(this.icon,this.title,this.subtitle,this.page);final AppIconData icon;final String title,subtitle;final Widget page;@override Widget build(BuildContext context)=>CardBox(child:ListTile(leading:Container(width:42,height:42,decoration:BoxDecoration(color:const Color(0xFFF5EBDD),borderRadius:BorderRadius.circular(12)),child:AppIcon(icon,color:brown)),title:Text(title,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text(subtitle,style:const TextStyle(fontSize:11,color:muted)),trailing:const AppIcon(HugeIcons.strokeRoundedChevronLeft),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>page))));}
class DatePick extends StatelessWidget{const DatePick(this.label,this.date,this.tap);final String label;final DateTime date;final VoidCallback tap;@override Widget build(BuildContext context)=>OutlinedButton(onPressed:tap,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(fontSize:11,color:muted)),Text(dateText(date),style:const TextStyle(fontWeight:FontWeight.bold))]));}
).hasMatch(a.text)||!RegExp(r'^([01]?[0-9]|2[0-3]):[0-5][0-9]{ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('اطلاعات درخواست را کامل و معتبر وارد کنید.')));return;}p.requestChange(s.weekday,a.text,b.text,reason.text.trim());Navigator.pop(ctx);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('درخواست تغییر شیفت ثبت شد')));},child:const Text('ثبت درخواست'))]);
  a.dispose();b.dispose();reason.dispose();
 }
}
class ShiftRequestsScreen extends StatelessWidget{const ShiftRequestsScreen({super.key});@override Widget build(BuildContext context)=>Consumer<ShiftProvider>(builder:(context,p,_)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('درخواست‌های تغییر شیفت')),body:ListView(padding:const EdgeInsets.all(16),children:[if(p.requests.isEmpty)const Empty('درخواستی ثبت نشده است'),...p.requests.map((r)=>CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(r.dayName,style:const TextStyle(fontWeight:FontWeight.bold)),Text('${digits(r.requestedStart)} تا ${digits(r.requestedEnd)}'),Text(r.reason,style:const TextStyle(color:muted)),StateTag(r.status==ShiftRequestStatus.pending?'در انتظار':r.status==ShiftRequestStatus.approved?'تأیید شده':'رد شده',r.status==ShiftRequestStatus.pending?bronze:r.status==ShiftRequestStatus.approved?green:red),if(r.managerReason.isNotEmpty)Text('دلیل مدیر: '+r.managerReason),if(r.status==ShiftRequestStatus.pending)TextButton(onPressed:()=>p.cancelRequest(r),child:const Text('لغو درخواست'))]))]) ));
}
class SupportScreen extends StatelessWidget{const SupportScreen({super.key});@override Widget build(BuildContext context)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('راهنما')),body:const Padding(padding:EdgeInsets.all(16),child:CardBox(child:Text('• مرخصی پس از تأیید مدیر نهایی می‌شود.\n• تغییر یا لغو نوبت نیازمند تأیید مدیر است.\n• مبالغ کیف پول و تراکنش‌ها آزمایشی هستند.\n• اعلان‌ها در این نسخه نمونه محلی هستند.',style:TextStyle(height:2)))));}
class Header extends StatelessWidget{const Header(this.title,this.subtitle,{this.onTap,this.badge=0});final String title,subtitle;final VoidCallback? onTap;final int badge;@override Widget build(BuildContext context)=>Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:21,fontWeight:FontWeight.w900,color:ink)),Text(subtitle,style:const TextStyle(fontSize:12,color:muted))])),if(onTap!=null)IconButton(onPressed:onTap,icon:Stack(children:[AppIcon(HugeIcons.strokeRoundedNotification01,color:brown),if(badge>0)const Positioned(right:0,top:0,child:CircleAvatar(radius:4,backgroundColor:red))]))]);}
class Heading extends StatelessWidget{const Heading(this.text,{this.right});final String text;final String? right;@override Widget build(BuildContext context)=>Row(children:[Expanded(child:Text(text,style:const TextStyle(fontSize:15,fontWeight:FontWeight.bold,color:ink))),if(right!=null)Text(right!,style:const TextStyle(color:bronze,fontSize:11))]);}
class CardBox extends StatelessWidget{const CardBox({super.key,required this.child});final Widget child;@override Widget build(BuildContext context)=>Container(margin:const EdgeInsets.only(bottom:10),decoration:BoxDecoration(color:Colors.white.withOpacity(.8),border:Border.all(color:line),borderRadius:BorderRadius.circular(18),boxShadow:[BoxShadow(color:brown.withOpacity(.04),blurRadius:14,offset:const Offset(0,4))]),padding:const EdgeInsets.all(14),child:child);}
class HeroCard extends StatelessWidget{const HeroCard(this.title,this.amount,this.subtitle,this.metrics);final String title,amount,subtitle;final List<(String,String,AppIconData)> metrics;@override Widget build(BuildContext context)=>CardBox(child:Container(decoration:BoxDecoration(color:brown,borderRadius:BorderRadius.circular(14)),padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:Colors.white70)),Text(amount,style:const TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.bold)),Text(subtitle,style:const TextStyle(color:Colors.white70,fontSize:11)),const SizedBox(height:12),Row(children:metrics.map((m)=>Expanded(child:Container(margin:const EdgeInsetsDirectional.only(end:6),padding:const EdgeInsets.all(9),decoration:BoxDecoration(color:Colors.white.withOpacity(.15),borderRadius:BorderRadius.circular(12)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[AppIcon(m.$3,color:Colors.white70,size:17),Text(m.$2,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),Text(m.$1,style:const TextStyle(color:Colors.white70,fontSize:10))]))).toList())])));}
class StatCard extends StatelessWidget{const StatCard(this.title,this.value,this.icon);final String title,value;final AppIconData icon;@override Widget build(BuildContext context)=>CardBox(child:Row(children:[AppIcon(icon,color:bronze),const SizedBox(width:8),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(value,style:const TextStyle(fontWeight:FontWeight.bold)),Text(title,style:const TextStyle(color:muted,fontSize:11))]))]));}
class BookingCard extends StatelessWidget{const BookingCard(this.booking,{this.action,this.onTap});final Booking booking;final VoidCallback? action,onTap;@override Widget build(BuildContext context)=>CardBox(child:Column(children:[InkWell(onTap:onTap,child:Row(children:[Container(width:52,padding:const EdgeInsets.symmetric(vertical:8),decoration:BoxDecoration(color:const Color(0xFFF5EBDD),borderRadius:BorderRadius.circular(10)),child:Text(booking.time,textAlign:TextAlign.center)),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(booking.customer,style:const TextStyle(fontWeight:FontWeight.bold)),Text(booking.service,style:const TextStyle(color:muted,fontSize:11))])),StateTag(statusLabel(booking.status),booking.status==BookingStatus.pending?bronze:booking.status==BookingStatus.completed?green:booking.status==BookingStatus.cancelled?red:brown)])),if(booking.requestType!=null)Padding(padding:const EdgeInsets.only(top:8),child:Row(children:[AppIcon(HugeIcons.strokeRoundedInformationCircle,color:booking.requestStatus==BookingRequestStatus.pending?bronze:booking.requestStatus==BookingRequestStatus.approved?green:red,size:16),const SizedBox(width:5),Expanded(child:Text(booking.requestType==BookingRequestType.move?'درخواست تغییر • '+requestStatusLabel(booking.requestStatus):'درخواست لغو • '+requestStatusLabel(booking.requestStatus),style:const TextStyle(fontSize:11,color:muted)))])),if(action!=null)Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:action,icon:const AppIcon(HugeIcons.strokeRoundedMoreHorizontal),label:const Text('مدیریت نوبت')))]));}
class RequestCard extends StatelessWidget{const RequestCard(this.booking,this.accept,this.reject);final Booking booking;final VoidCallback accept,reject;@override Widget build(BuildContext context)=>Dismissible(key:ValueKey(booking.id),background:const SwipeBg(true),secondaryBackground:const SwipeBg(false),confirmDismiss:(direction)async{if(direction==DismissDirection.startToEnd){accept();ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('درخواست پذیرفته شد')));}else{reject();ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('درخواست رد شد')));}return true;},child:CardBox(child:Row(children:[const CircleAvatar(backgroundColor:Color(0xFFF5EBDD),child:AppIcon(HugeIcons.strokeRoundedUser,color:brown)),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(booking.customer,style:const TextStyle(fontWeight:FontWeight.bold)),Text(booking.service,style:const TextStyle(color:muted,fontSize:11)),Text(dateText(booking.date)+' • '+booking.time,style:const TextStyle(fontSize:11))])),const AppIcon(HugeIcons.strokeRoundedSwipeRight01,color:bronze)])));}
class SwipeBg extends StatelessWidget{const SwipeBg(this.accept);final bool accept;@override Widget build(BuildContext context)=>Container(alignment:accept?Alignment.centerRight:Alignment.centerLeft,padding:const EdgeInsets.symmetric(horizontal:20),decoration:BoxDecoration(color:accept?green:red,borderRadius:BorderRadius.circular(16)),child:AppIcon(accept?HugeIcons.strokeRoundedCheckmarkCircle01:HugeIcons.strokeRoundedCancel01,color:Colors.white));}
class StateTag extends StatelessWidget{const StateTag(this.label,this.color);final String label;final Color color;@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:5),decoration:BoxDecoration(color:color.withOpacity(.12),borderRadius:BorderRadius.circular(30)),child:Text(label,style:TextStyle(color:color,fontSize:10,fontWeight:FontWeight.bold)));}
class Empty extends StatelessWidget{const Empty(this.label);final String label;@override Widget build(BuildContext context)=>CardBox(child:Center(child:Text(label,style:const TextStyle(color:muted))));}
class ToolLink extends StatelessWidget{const ToolLink(this.icon,this.title,this.subtitle,this.page);final AppIconData icon;final String title,subtitle;final Widget page;@override Widget build(BuildContext context)=>CardBox(child:ListTile(leading:Container(width:42,height:42,decoration:BoxDecoration(color:const Color(0xFFF5EBDD),borderRadius:BorderRadius.circular(12)),child:AppIcon(icon,color:brown)),title:Text(title,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text(subtitle,style:const TextStyle(fontSize:11,color:muted)),trailing:const AppIcon(HugeIcons.strokeRoundedChevronLeft),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>page))));}
class DatePick extends StatelessWidget{const DatePick(this.label,this.date,this.tap);final String label;final DateTime date;final VoidCallback tap;@override Widget build(BuildContext context)=>OutlinedButton(onPressed:tap,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(fontSize:11,color:muted)),Text(dateText(date),style:const TextStyle(fontWeight:FontWeight.bold))]));}
).hasMatch(b.text)||b.text.compareTo(a.text)<=0||reason.text.trim().isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('اطلاعات درخواست را کامل و معتبر وارد کنید.')));return;}p.requestChange(s.weekday,a.text,b.text,reason.text.trim());Navigator.pop(ctx);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('درخواست تغییر شیفت ثبت شد')));},child:const Text('ثبت درخواست'))]);
  a.dispose();b.dispose();reason.dispose();
 }
}
class ShiftRequestsScreen extends StatelessWidget{const ShiftRequestsScreen({super.key});@override Widget build(BuildContext context)=>Consumer<ShiftProvider>(builder:(context,p,_)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('درخواست‌های تغییر شیفت')),body:ListView(padding:const EdgeInsets.all(16),children:[if(p.requests.isEmpty)const Empty('درخواستی ثبت نشده است'),...p.requests.map((r)=>CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(r.dayName,style:const TextStyle(fontWeight:FontWeight.bold)),Text('${digits(r.requestedStart)} تا ${digits(r.requestedEnd)}'),Text(r.reason,style:const TextStyle(color:muted)),StateTag(r.status==ShiftRequestStatus.pending?'در انتظار':r.status==ShiftRequestStatus.approved?'تأیید شده':'رد شده',r.status==ShiftRequestStatus.pending?bronze:r.status==ShiftRequestStatus.approved?green:red),if(r.managerReason.isNotEmpty)Text('دلیل مدیر: '+r.managerReason),if(r.status==ShiftRequestStatus.pending)TextButton(onPressed:()=>p.cancelRequest(r),child:const Text('لغو درخواست'))]))]) ));
}
class SupportScreen extends StatelessWidget{const SupportScreen({super.key});@override Widget build(BuildContext context)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('راهنما')),body:const Padding(padding:EdgeInsets.all(16),child:CardBox(child:Text('• مرخصی پس از تأیید مدیر نهایی می‌شود.\n• تغییر یا لغو نوبت نیازمند تأیید مدیر است.\n• مبالغ کیف پول و تراکنش‌ها آزمایشی هستند.\n• اعلان‌ها در این نسخه نمونه محلی هستند.',style:TextStyle(height:2)))));}
class Header extends StatelessWidget{const Header(this.title,this.subtitle,{this.onTap,this.badge=0});final String title,subtitle;final VoidCallback? onTap;final int badge;@override Widget build(BuildContext context)=>Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:21,fontWeight:FontWeight.w900,color:ink)),Text(subtitle,style:const TextStyle(fontSize:12,color:muted))])),if(onTap!=null)IconButton(onPressed:onTap,icon:Stack(children:[AppIcon(HugeIcons.strokeRoundedNotification01,color:brown),if(badge>0)const Positioned(right:0,top:0,child:CircleAvatar(radius:4,backgroundColor:red))]))]);}
class Heading extends StatelessWidget{const Heading(this.text,{this.right});final String text;final String? right;@override Widget build(BuildContext context)=>Row(children:[Expanded(child:Text(text,style:const TextStyle(fontSize:15,fontWeight:FontWeight.bold,color:ink))),if(right!=null)Text(right!,style:const TextStyle(color:bronze,fontSize:11))]);}
class CardBox extends StatelessWidget{const CardBox({super.key,required this.child});final Widget child;@override Widget build(BuildContext context)=>Container(margin:const EdgeInsets.only(bottom:10),decoration:BoxDecoration(color:Colors.white.withOpacity(.8),border:Border.all(color:line),borderRadius:BorderRadius.circular(18),boxShadow:[BoxShadow(color:brown.withOpacity(.04),blurRadius:14,offset:const Offset(0,4))]),padding:const EdgeInsets.all(14),child:child);}
class HeroCard extends StatelessWidget{const HeroCard(this.title,this.amount,this.subtitle,this.metrics);final String title,amount,subtitle;final List<(String,String,AppIconData)> metrics;@override Widget build(BuildContext context)=>CardBox(child:Container(decoration:BoxDecoration(color:brown,borderRadius:BorderRadius.circular(14)),padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:Colors.white70)),Text(amount,style:const TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.bold)),Text(subtitle,style:const TextStyle(color:Colors.white70,fontSize:11)),const SizedBox(height:12),Row(children:metrics.map((m)=>Expanded(child:Container(margin:const EdgeInsetsDirectional.only(end:6),padding:const EdgeInsets.all(9),decoration:BoxDecoration(color:Colors.white.withOpacity(.15),borderRadius:BorderRadius.circular(12)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[AppIcon(m.$3,color:Colors.white70,size:17),Text(m.$2,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),Text(m.$1,style:const TextStyle(color:Colors.white70,fontSize:10))]))).toList())])));}
class StatCard extends StatelessWidget{const StatCard(this.title,this.value,this.icon);final String title,value;final AppIconData icon;@override Widget build(BuildContext context)=>CardBox(child:Row(children:[AppIcon(icon,color:bronze),const SizedBox(width:8),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(value,style:const TextStyle(fontWeight:FontWeight.bold)),Text(title,style:const TextStyle(color:muted,fontSize:11))]))]));}
class BookingCard extends StatelessWidget{const BookingCard(this.booking,{this.action,this.onTap});final Booking booking;final VoidCallback? action,onTap;@override Widget build(BuildContext context)=>CardBox(child:Column(children:[InkWell(onTap:onTap,child:Row(children:[Container(width:52,padding:const EdgeInsets.symmetric(vertical:8),decoration:BoxDecoration(color:const Color(0xFFF5EBDD),borderRadius:BorderRadius.circular(10)),child:Text(booking.time,textAlign:TextAlign.center)),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(booking.customer,style:const TextStyle(fontWeight:FontWeight.bold)),Text(booking.service,style:const TextStyle(color:muted,fontSize:11))])),StateTag(statusLabel(booking.status),booking.status==BookingStatus.pending?bronze:booking.status==BookingStatus.completed?green:booking.status==BookingStatus.cancelled?red:brown)])),if(booking.requestType!=null)Padding(padding:const EdgeInsets.only(top:8),child:Row(children:[AppIcon(HugeIcons.strokeRoundedInformationCircle,color:booking.requestStatus==BookingRequestStatus.pending?bronze:booking.requestStatus==BookingRequestStatus.approved?green:red,size:16),const SizedBox(width:5),Expanded(child:Text(booking.requestType==BookingRequestType.move?'درخواست تغییر • '+requestStatusLabel(booking.requestStatus):'درخواست لغو • '+requestStatusLabel(booking.requestStatus),style:const TextStyle(fontSize:11,color:muted)))])),if(action!=null)Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:action,icon:const AppIcon(HugeIcons.strokeRoundedMoreHorizontal),label:const Text('مدیریت نوبت')))]));}
class RequestCard extends StatelessWidget{const RequestCard(this.booking,this.accept,this.reject);final Booking booking;final VoidCallback accept,reject;@override Widget build(BuildContext context)=>Dismissible(key:ValueKey(booking.id),background:const SwipeBg(true),secondaryBackground:const SwipeBg(false),confirmDismiss:(direction)async{if(direction==DismissDirection.startToEnd){accept();ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('درخواست پذیرفته شد')));}else{reject();ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('درخواست رد شد')));}return true;},child:CardBox(child:Row(children:[const CircleAvatar(backgroundColor:Color(0xFFF5EBDD),child:AppIcon(HugeIcons.strokeRoundedUser,color:brown)),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(booking.customer,style:const TextStyle(fontWeight:FontWeight.bold)),Text(booking.service,style:const TextStyle(color:muted,fontSize:11)),Text(dateText(booking.date)+' • '+booking.time,style:const TextStyle(fontSize:11))])),const AppIcon(HugeIcons.strokeRoundedSwipeRight01,color:bronze)])));}
class SwipeBg extends StatelessWidget{const SwipeBg(this.accept);final bool accept;@override Widget build(BuildContext context)=>Container(alignment:accept?Alignment.centerRight:Alignment.centerLeft,padding:const EdgeInsets.symmetric(horizontal:20),decoration:BoxDecoration(color:accept?green:red,borderRadius:BorderRadius.circular(16)),child:AppIcon(accept?HugeIcons.strokeRoundedCheckmarkCircle01:HugeIcons.strokeRoundedCancel01,color:Colors.white));}
class StateTag extends StatelessWidget{const StateTag(this.label,this.color);final String label;final Color color;@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:5),decoration:BoxDecoration(color:color.withOpacity(.12),borderRadius:BorderRadius.circular(30)),child:Text(label,style:TextStyle(color:color,fontSize:10,fontWeight:FontWeight.bold)));}
class Empty extends StatelessWidget{const Empty(this.label);final String label;@override Widget build(BuildContext context)=>CardBox(child:Center(child:Text(label,style:const TextStyle(color:muted))));}
class ToolLink extends StatelessWidget{const ToolLink(this.icon,this.title,this.subtitle,this.page);final AppIconData icon;final String title,subtitle;final Widget page;@override Widget build(BuildContext context)=>CardBox(child:ListTile(leading:Container(width:42,height:42,decoration:BoxDecoration(color:const Color(0xFFF5EBDD),borderRadius:BorderRadius.circular(12)),child:AppIcon(icon,color:brown)),title:Text(title,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text(subtitle,style:const TextStyle(fontSize:11,color:muted)),trailing:const AppIcon(HugeIcons.strokeRoundedChevronLeft),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>page))));}
class DatePick extends StatelessWidget{const DatePick(this.label,this.date,this.tap);final String label;final DateTime date;final VoidCallback tap;@override Widget build(BuildContext context)=>OutlinedButton(onPressed:tap,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(fontSize:11,color:muted)),Text(dateText(date),style:const TextStyle(fontWeight:FontWeight.bold))]));}
