import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/personnel_models.dart';
import '../data/personnel_mock_repository.dart';
import '../providers/personnel_providers.dart';

const bg=Color(0xFFFFF8F0),ink=Color(0xFF38291F),muted=Color(0xFF725B49),brown=Color(0xFF8B5E3C),bronze=Color(0xFFB8875C),line=Color(0xFFE6D5C3),green=Color(0xFF52846A),red=Color(0xFFB66D62);
String digits(String s)=>s.replaceAll('0','۰').replaceAll('1','۱').replaceAll('2','۲').replaceAll('3','۳').replaceAll('4','۴').replaceAll('5','۵').replaceAll('6','۶').replaceAll('7','۷').replaceAll('8','۸').replaceAll('9','۹');
String money(int v)=>digits(v.abs().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'),(m)=>','))+' تومان';
String dateText(DateTime d)=>digits(d.year.toString())+'/'+digits(d.month.toString().padLeft(2,'0'))+'/'+digits(d.day.toString().padLeft(2,'0'));
String monthName(DateTime d)=>['','فروردین','اردیبهشت','خرداد','تیر','مرداد','شهریور','مهر','آبان','آذر','دی','بهمن','اسفند'][d.month]+' '+digits(d.year.toString());

class PersonnelShell extends StatefulWidget{const PersonnelShell({super.key});@override State<PersonnelShell> createState()=>_PersonnelShellState();}
class _PersonnelShellState extends State<PersonnelShell>{int tab=0;final views=[const DashboardScreen(),const CalendarScreen(),const WalletScreen(),const ToolsScreen()];@override Widget build(BuildContext context)=>Scaffold(body:SafeArea(child:views[tab]),bottomNavigationBar:NavigationBar(height:70,backgroundColor:bg,indicatorColor:const Color(0xFFEAD8C4),selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const [NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home),label:'خانه'),NavigationDestination(icon:Icon(Icons.calendar_month_outlined),selectedIcon:Icon(Icons.calendar_month),label:'تقویم'),NavigationDestination(icon:Icon(Icons.wallet_outlined),selectedIcon:Icon(Icons.wallet),label:'کیف پول'),NavigationDestination(icon:Icon(Icons.grid_view_outlined),selectedIcon:Icon(Icons.grid_view),label:'آرشکا') ]));}

class DashboardScreen extends StatelessWidget{const DashboardScreen({super.key});@override Widget build(BuildContext context)=>Consumer2<DashboardProvider,NoticeProvider>(builder:(context,p,n,_)=>ListView(padding:const EdgeInsets.all(16),children:[Header('سلام آرشکا 👋','نمای کلی کار و برنامه امروز',onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const NotificationsScreen())),badge:n.unread),HeroCard('درآمد امروز',money(p.income),'درآمد ثبت‌شده در نمونه',[('نوبت امروز',digits(p.today.length.toString()),Icons.calendar_today),('در انتظار',digits(p.requests.toString()),Icons.pending_actions)]),const SizedBox(height:12),Heading('درخواست‌های مشتری',right:digits(p.requests.toString())+' مورد'),if(p.requests==0)const Empty('درخواست جدیدی ندارید'),...p.repo.bookings.where((b)=>b.status==BookingStatus.pending).map((b)=>RequestCard(b,()=>p.respond(b.id,true),()=>p.respond(b.id,false))),const SizedBox(height:12),Heading('برنامه امروز'),...p.today.map((b)=>BookingCard(b)),Row(children:[Expanded(child:StatCard('ساعت کاری','۶ ساعت و ۲۰ دقیقه',Icons.schedule)),const SizedBox(width:8),Expanded(child:StatCard('امتیاز','۴٫۹ از ۵',Icons.star))]) ]));}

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
    Row(children:[IconButton(onPressed:()=>p.moveMonth(-1),icon:const Icon(Icons.chevron_right)),Expanded(child:Center(child:Text(monthName(p.month),style:const TextStyle(fontWeight:FontWeight.bold)))),IconButton(onPressed:()=>p.moveMonth(1),icon:const Icon(Icons.chevron_left))]),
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
    Row(children:[Expanded(child:StatCard('ساعت‌های آزاد',digits(slots.where((t)=>!bookedTimes.contains(t.format(context))).length.toString()),Icons.event_available)),const SizedBox(width:8),Expanded(child:StatCard('ساعت‌های رزرو',digits(p.dayBookings.length.toString()),Icons.event_busy))]),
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
   const SizedBox(height:12),ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.spa,color:bronze),title:const Text('خدمت'),subtitle:Text(booking.service)),
   ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.calendar_today,color:bronze),title:const Text('تاریخ'),subtitle:Text(dateText(booking.date))),
   ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.schedule,color:bronze),title:const Text('ساعت'),subtitle:Text(booking.time)),
   ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.payments,color:bronze),title:const Text('مبلغ'),subtitle:Text(money(booking.price))),
   if(booking.note.isNotEmpty)ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.notes,color:bronze),title:const Text('یادداشت'),subtitle:Text(booking.note))
  ])),
  if(booking.requestType!=null)CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Heading('درخواست پرسنل'),
   StateTag(booking.requestStatus==BookingRequestStatus.pending?'در انتظار تأیید مدیر':booking.requestStatus==BookingRequestStatus.approved?'تأیید مدیر':'رد درخواست',booking.requestStatus==BookingRequestStatus.pending?bronze:booking.requestStatus==BookingRequestStatus.approved?green:red),
   const SizedBox(height:8),Text(booking.requestType==BookingRequestType.move?'درخواست تغییر زمان':'درخواست لغو نوبت',style:const TextStyle(fontWeight:FontWeight.bold)),
   if(booking.requestDate!=null)Text('زمان پیشنهادی: '+dateText(booking.requestDate!)+' • '+(booking.requestTime??'')),
   if(booking.requestNote.isNotEmpty)Text('توضیحات: '+booking.requestNote)
  ])),
  SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>showBookingMenu(context,provider,booking),icon:const Icon(Icons.edit_calendar),label:const Text('درخواست تغییر یا لغو')))
 ]));
}
Future<void> showBookingMenu(BuildContext context,CalendarProvider p,Booking b) async{
 final choice=await showModalBottomSheet<String>(context:context,builder:(ctx)=>SafeArea(child:Wrap(children:[
  ListTile(leading:const Icon(Icons.edit_calendar),title:const Text('درخواست تغییر تاریخ و ساعت'),onTap:()=>Navigator.pop(ctx,'move')),
  ListTile(leading:const Icon(Icons.cancel,color:red),title:const Text('درخواست لغو نوبت'),onTap:()=>Navigator.pop(ctx,'cancel'))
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
 HeroCard('مانده قابل تسویه',money(p.balance),'جمع خالص تراکنش‌های Mock',[('درآمد خالص',money(p.netIncome),Icons.trending_up),('تسویه‌ها',digits(p.settlements.length.toString()),Icons.receipt_long)]),
 const SizedBox(height:10),
 GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,childAspectRatio:1.9,crossAxisSpacing:8,mainAxisSpacing:8,children:[
 StatCard('درآمد ناخالص',money(p.gross),Icons.payments),
 StatCard('پورسانت',money(p.commission),Icons.percent),
 StatCard('کسورات',money(p.deductions),Icons.remove_circle_outline),
 StatCard('دریافتی خالص',money(p.netIncome),Icons.account_balance_wallet)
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
 SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>showSettlementRequest(context,p),icon:const Icon(Icons.request_quote),label:const Text('ثبت درخواست تسویه')))
 ])),
 const SizedBox(height:12),
 Heading('تراکنش‌ها'),
 Wrap(spacing:5,children:['همه','واریزی','برداشت'].asMap().entries.map((e)=>ChoiceChip(label:Text(e.value),selected:p.filter==e.key,onSelected:(_)=>p.setFilter(e.key))).toList()),
 ...p.transactions.map((e)=>CardBox(child:ListTile(leading:CircleAvatar(backgroundColor:e.net>=0?green.withOpacity(.12):red.withOpacity(.12),child:Icon(e.net>=0?Icons.arrow_downward:Icons.arrow_upward,color:e.net>=0?green:red)),title:Text(e.title),subtitle:Text(e.date+' • '+e.kind),trailing:Text((e.net>=0?'+':'−')+money(e.net),style:TextStyle(color:e.net>=0?green:red,fontWeight:FontWeight.bold)),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>TransactionDetailScreen(entry:e)))))),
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
class ToolsScreen extends StatelessWidget{const ToolsScreen({super.key});@override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[Header('آرشکا','ابزارهای پرسنلی'),CardBox(child:const ListTile(leading:CircleAvatar(backgroundColor:Color(0xFFF5EBDD),child:Icon(Icons.person,color:brown)),title:Text('آرشکا',style:TextStyle(fontWeight:FontWeight.bold)),subtitle:Text('متخصص • پرسنل'))),ToolLink(Icons.beach_access,'درخواست مرخصی','ثبت درخواست و سوابق',const LeaveScreen()),ToolLink(Icons.people,'مشتریان من','مشتریان و سوابق مراجعه',const CustomersScreen()),ToolLink(Icons.notifications_none,'اعلان‌ها','پیام‌ها و اطلاعیه‌ها',const NotificationsScreen()),ToolLink(Icons.schedule,'ساعت کاری','برنامه هفتگی',const HoursScreen()),ToolLink(Icons.wallet,'کیف پول و گزارش','درآمد، پرداخت و تسویه',const WalletScreen()),ToolLink(Icons.help_outline,'راهنما و پشتیبانی','راهنمای نسخه آزمایشی',const SupportScreen()),const SizedBox(height:10),const Text('فاز UI • بدون اتصال سرور',textAlign:TextAlign.center,style:TextStyle(color:muted,fontSize:11)) ]);}

class LeaveScreen extends StatefulWidget{const LeaveScreen({super.key});@override State<LeaveScreen> createState()=>_LeaveScreenState();}
class _LeaveScreenState extends State<LeaveScreen>{DateTime from=DateTime.now().add(const Duration(days:1)),to=DateTime.now().add(const Duration(days:1));String type='روزانه';final note=TextEditingController();@override void dispose(){note.dispose();super.dispose();}Future<void> pickDate(bool start)async{final picked=await showDatePicker(context:context,initialDate:start?from:to,firstDate:DateTime.now().subtract(const Duration(days:1)),lastDate:DateTime.now().add(const Duration(days:365)));if(picked!=null)setState((){if(start){from=picked;if(to.isBefore(from))to=from;}else{to=picked.isBefore(from)?from:picked;}});}@override Widget build(BuildContext context)=>Consumer<LeaveProvider>(builder:(context,p,_)=>ListView(padding:const EdgeInsets.all(16),children:[Header('درخواست مرخصی','ارسال درخواست برای تأیید مدیر'),CardBox(child:Column(children:[DropdownButtonFormField<String>(value:type,decoration:const InputDecoration(labelText:'نوع مرخصی'),items:['ساعتی','روزانه','استعلاجی','بدون حقوق'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>type=v??type)),const SizedBox(height:10),Row(children:[Expanded(child:DatePick('از تاریخ',from,()=>pickDate(true))),const SizedBox(width:8),Expanded(child:DatePick('تا تاریخ',to,()=>pickDate(false)))]),TextField(controller:note,maxLines:3,decoration:const InputDecoration(labelText:'دلیل و توضیحات')),const SizedBox(height:10),SizedBox(width:double.infinity,child:FilledButton(onPressed:p.busy?null:()async{await p.add(from,to,type,note.text);note.clear();if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('درخواست ثبت شد (آزمایشی)')));},child:Text(p.busy?'در حال ثبت…':'ثبت درخواست'))])),const SizedBox(height:12),Heading('سوابق درخواست'),...p.list.map((l)=>CardBox(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Expanded(child:Text(l.type,style:const TextStyle(fontWeight:FontWeight.bold))),StateTag(l.status.name=='pending'?'در انتظار تأیید':l.status.name=='approved'?'تأیید شده':'رد شده',l.status==LeaveStatus.pending?bronze:l.status==LeaveStatus.approved?green:red)]),Text(dateText(l.from)+' تا '+dateText(l.to)),if(l.note.isNotEmpty)Text(l.note)]))) ]));}
class CustomersScreen extends StatelessWidget{const CustomersScreen({super.key});@override Widget build(BuildContext context)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('مشتریان من')),body:Consumer<CustomerProvider>(builder:(context,p,_)=>ListView(padding:const EdgeInsets.all(16),children:[TextField(onChanged:p.query,decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'جستجوی نام یا شماره')),const SizedBox(height:8),...p.list.map((c)=>CardBox(child:ListTile(leading:const CircleAvatar(backgroundColor:Color(0xFFF5EBDD),child:Icon(Icons.person,color:brown)),title:Text(c.name),subtitle:Text(c.phone+'\n'+digits(c.visits.toString())+' مراجعه • آخرین مراجعه '+c.lastVisit),isThreeLine:true,onTap:()=>showCustomer(context,c))))]));}
void showCustomer(BuildContext context,Customer c)=>showModalBottomSheet<void>(context:context,builder:(_)=>SafeArea(child:Padding(padding:const EdgeInsets.all(18),child:Column(mainAxisSize:MainAxisSize.min,children:[Heading(c.name),ListTile(title:const Text('شماره تماس'),subtitle:Text(c.phone)),ListTile(title:const Text('تعداد مراجعات'),subtitle:Text(digits(c.visits.toString()))),ListTile(title:const Text('خدمت محبوب'),subtitle:Text(c.service)),ListTile(title:const Text('آخرین مراجعه'),subtitle:Text(c.lastVisit))]))));
class NotificationsScreen extends StatelessWidget{const NotificationsScreen({super.key});@override Widget build(BuildContext context)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('اعلان‌ها'),actions:[TextButton(onPressed:()=>context.read<NoticeProvider>().readAll(),child:const Text('خواندن همه'))]),body:Consumer<NoticeProvider>(builder:(context,p,_)=>ListView(padding:const EdgeInsets.all(16),children:p.list.map((n)=>CardBox(child:ListTile(leading:Icon(n.read?Icons.notifications_none:Icons.notifications_active,color:n.read?muted:bronze),title:Text(n.title),subtitle:Text(n.body+' • '+n.date),onTap:()=>p.read(n)))).toList()));}
class HoursScreen extends StatelessWidget{const HoursScreen({super.key});static const hours=[('شنبه','۹:۰۰ تا ۱۸:۰۰'),('یکشنبه','۹:۰۰ تا ۱۸:۰۰'),('دوشنبه','۹:۰۰ تا ۱۸:۰۰'),('سه‌شنبه','۹:۰۰ تا ۱۸:۰۰'),('چهارشنبه','۹:۰۰ تا ۱۸:۰۰'),('پنجشنبه','۹:۰۰ تا ۱۴:۰۰'),('جمعه','تعطیل')];@override Widget build(BuildContext context)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('ساعت کاری')),body:ListView(padding:const EdgeInsets.all(16),children:hours.map((h)=>CardBox(child:ListTile(title:Text(h.$1),trailing:Text(h.$2)))).toList()));}
class SupportScreen extends StatelessWidget{const SupportScreen({super.key});@override Widget build(BuildContext context)=>Scaffold(backgroundColor:bg,appBar:AppBar(title:const Text('راهنما')),body:const Padding(padding:EdgeInsets.all(16),child:CardBox(child:Text('• مرخصی پس از تأیید مدیر نهایی می‌شود.\n• تغییر یا لغو نوبت نیازمند تأیید مدیر است.\n• مبالغ کیف پول و تراکنش‌ها آزمایشی هستند.\n• اعلان‌ها در این نسخه نمونه محلی هستند.',style:TextStyle(height:2)))));}
class Header extends StatelessWidget{const Header(this.title,this.subtitle,{this.onTap,this.badge=0});final String title,subtitle;final VoidCallback? onTap;final int badge;@override Widget build(BuildContext context)=>Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:21,fontWeight:FontWeight.w900,color:ink)),Text(subtitle,style:const TextStyle(fontSize:12,color:muted))])),if(onTap!=null)IconButton(onPressed:onTap,icon:Stack(children:[Icon(Icons.notifications_none,color:brown),if(badge>0)const Positioned(right:0,top:0,child:CircleAvatar(radius:4,backgroundColor:red)]))]);}
class Heading extends StatelessWidget{const Heading(this.text,{this.right});final String text;final String? right;@override Widget build(BuildContext context)=>Row(children:[Expanded(child:Text(text,style:const TextStyle(fontSize:15,fontWeight:FontWeight.bold,color:ink))),if(right!=null)Text(right!,style:const TextStyle(color:bronze,fontSize:11))]);}
class CardBox extends StatelessWidget{const CardBox({super.key,required this.child});final Widget child;@override Widget build(BuildContext context)=>Container(margin:const EdgeInsets.only(bottom:10),decoration:BoxDecoration(color:Colors.white.withOpacity(.8),border:Border.all(color:line),borderRadius:BorderRadius.circular(18),boxShadow:[BoxShadow(color:brown.withOpacity(.04),blurRadius:14,offset:const Offset(0,4))]),padding:const EdgeInsets.all(14),child:child);}
class HeroCard extends StatelessWidget{const HeroCard(this.title,this.amount,this.subtitle,this.metrics);final String title,amount,subtitle;final List<(String,String,IconData)> metrics;@override Widget build(BuildContext context)=>CardBox(child:Container(decoration:BoxDecoration(color:brown,borderRadius:BorderRadius.circular(14)),padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:Colors.white70)),Text(amount,style:const TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.bold)),Text(subtitle,style:const TextStyle(color:Colors.white70,fontSize:11)),const SizedBox(height:12),Row(children:metrics.map((m)=>Expanded(child:Container(margin:const EdgeInsetsDirectional.only(end:6),padding:const EdgeInsets.all(9),decoration:BoxDecoration(color:Colors.white.withOpacity(.15),borderRadius:BorderRadius.circular(12)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(m.$3,color:Colors.white70,size:17),Text(m.$2,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),Text(m.$1,style:const TextStyle(color:Colors.white70,fontSize:10))]))).toList())])));}
class StatCard extends StatelessWidget{const StatCard(this.title,this.value,this.icon);final String title,value;final IconData icon;@override Widget build(BuildContext context)=>CardBox(child:Row(children:[Icon(icon,color:bronze),const SizedBox(width:8),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(value,style:const TextStyle(fontWeight:FontWeight.bold)),Text(title,style:const TextStyle(color:muted,fontSize:11))]))]));}
class BookingCard extends StatelessWidget{const BookingCard(this.booking,{this.action,this.onTap});final Booking booking;final VoidCallback? action,onTap;@override Widget build(BuildContext context)=>CardBox(child:Column(children:[InkWell(onTap:onTap,child:Row(children:[Container(width:52,padding:const EdgeInsets.symmetric(vertical:8),decoration:BoxDecoration(color:const Color(0xFFF5EBDD),borderRadius:BorderRadius.circular(10)),child:Text(booking.time,textAlign:TextAlign.center)),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(booking.customer,style:const TextStyle(fontWeight:FontWeight.bold)),Text(booking.service,style:const TextStyle(color:muted,fontSize:11))])),StateTag(statusLabel(booking.status),booking.status==BookingStatus.pending?bronze:booking.status==BookingStatus.completed?green:booking.status==BookingStatus.cancelled?red:brown)])),if(booking.requestType!=null)Padding(padding:const EdgeInsets.only(top:8),child:Row(children:[Icon(Icons.info_outline,color:booking.requestStatus==BookingRequestStatus.pending?bronze:booking.requestStatus==BookingRequestStatus.approved?green:red,size:16),const SizedBox(width:5),Expanded(child:Text(booking.requestType==BookingRequestType.move?'درخواست تغییر • '+requestStatusLabel(booking.requestStatus):'درخواست لغو • '+requestStatusLabel(booking.requestStatus),style:const TextStyle(fontSize:11,color:muted)))])),if(action!=null)Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:action,icon:const Icon(Icons.more_horiz),label:const Text('مدیریت نوبت')))]));}
class RequestCard extends StatelessWidget{const RequestCard(this.booking,this.accept,this.reject);final Booking booking;final VoidCallback accept,reject;@override Widget build(BuildContext context)=>Dismissible(key:ValueKey(booking.id),background:const SwipeBg(true),secondaryBackground:const SwipeBg(false),confirmDismiss:(direction)async{if(direction==DismissDirection.startToEnd){accept();ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('درخواست پذیرفته شد')));}else{reject();ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('درخواست رد شد')));}return true;},child:CardBox(child:Row(children:[const CircleAvatar(backgroundColor:Color(0xFFF5EBDD),child:Icon(Icons.person,color:brown)),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(booking.customer,style:const TextStyle(fontWeight:FontWeight.bold)),Text(booking.service,style:const TextStyle(color:muted,fontSize:11)),Text(dateText(booking.date)+' • '+booking.time,style:const TextStyle(fontSize:11))])),const Icon(Icons.swipe,color:bronze)])));}
class SwipeBg extends StatelessWidget{const SwipeBg(this.accept);final bool accept;@override Widget build(BuildContext context)=>Container(alignment:accept?Alignment.centerRight:Alignment.centerLeft,padding:const EdgeInsets.symmetric(horizontal:20),decoration:BoxDecoration(color:accept?green:red,borderRadius:BorderRadius.circular(16)),child:Icon(accept?Icons.check_circle:Icons.close,color:Colors.white));}
class StateTag extends StatelessWidget{const StateTag(this.label,this.color);final String label;final Color color;@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:5),decoration:BoxDecoration(color:color.withOpacity(.12),borderRadius:BorderRadius.circular(30)),child:Text(label,style:TextStyle(color:color,fontSize:10,fontWeight:FontWeight.bold)));}
class Empty extends StatelessWidget{const Empty(this.label);final String label;@override Widget build(BuildContext context)=>CardBox(child:Center(child:Text(label,style:const TextStyle(color:muted))));}
class ToolLink extends StatelessWidget{const ToolLink(this.icon,this.title,this.subtitle,this.page);final IconData icon;final String title,subtitle;final Widget page;@override Widget build(BuildContext context)=>CardBox(child:ListTile(leading:Container(width:42,height:42,decoration:BoxDecoration(color:const Color(0xFFF5EBDD),borderRadius:BorderRadius.circular(12)),child:Icon(icon,color:brown)),title:Text(title,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text(subtitle,style:const TextStyle(fontSize:11,color:muted)),trailing:const Icon(Icons.chevron_left),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>page))));}
class DatePick extends StatelessWidget{const DatePick(this.label,this.date,this.tap);final String label;final DateTime date;final VoidCallback tap;@override Widget build(BuildContext context)=>OutlinedButton(onPressed:tap,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(fontSize:11,color:muted)),Text(dateText(date),style:const TextStyle(fontWeight:FontWeight.bold))]));}
