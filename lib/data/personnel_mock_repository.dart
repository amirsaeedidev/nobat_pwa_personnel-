import 'personnel_models.dart';
class PersonnelMockRepository {
 final bookings=<Booking>[
  Booking(id:'b1',customer:'فاطمه کریمی',service:'کاشت و طراحی',date:DateTime.now(),time:'۰۹:۰۰',price:1250000,status:BookingStatus.completed),
  Booking(id:'b2',customer:'الناز صادقی',service:'ترمیم ناخن',date:DateTime.now(),time:'۱۱:۳۰',price:680000,status:BookingStatus.completed),
  Booking(id:'b3',customer:'آیدا موسوی',service:'ژلیش',date:DateTime.now(),time:'۱۴:۰۰',price:450000,status:BookingStatus.confirmed),
  Booking(id:'b4',customer:'مریم احمدی',service:'ترمیم ناخن',date:DateTime.now().add(const Duration(days:1)),time:'۱۰:۰۰',price:720000,status:BookingStatus.pending),
  Booking(id:'b5',customer:'سارا محمدی',service:'کاشت ناخن',date:DateTime.now().add(const Duration(days:1)),time:'۱۲:۳۰',price:1750000,status:BookingStatus.confirmed),
  Booking(id:'b6',customer:'نیلوفر رضایی',service:'مانیکور',date:DateTime.now().add(const Duration(days:2)),time:'۱۶:۰۰',price:390000,status:BookingStatus.pending),
 ];
 final leaves=<LeaveRequest>[
  LeaveRequest(id:'l1',from:DateTime.now().add(const Duration(days:8)),to:DateTime.now().add(const Duration(days:8)),type:'روزانه',note:'کار شخصی',status:LeaveStatus.approved),
  LeaveRequest(id:'l2',from:DateTime.now().add(const Duration(days:2)),to:DateTime.now().add(const Duration(days:2)),type:'ساعتی',note:'قرار پزشک',startTime:'10:00',endTime:'12:30',status:LeaveStatus.pending),
  LeaveRequest(id:'l3',from:DateTime.now().add(const Duration(days:4)),to:DateTime.now().add(const Duration(days:4)),type:'روزانه',note:'سفر خانوادگی',status:LeaveStatus.rejected,rejectionReason:'به دلیل تداخل با شیفت برنامه‌ریزی‌شده، لطفاً تاریخ دیگری انتخاب کنید.')
 ];
 final wallet=<WalletEntry>[
  const WalletEntry('پورسانت خدمات کاشت','امروز • ۱۴:۲۵',850000),
  const WalletEntry('پرداخت حقوق','۲۸ آبان',-2000000),
  const WalletEntry('پورسانت ترمیم','۲۷ آبان',350000),
  const WalletEntry('پاداش عملکرد','۲۵ آبان',1200000),
  const WalletEntry('کسورات','۲۴ آبان',-150000)
 ];
 final transactions=<WalletTransaction>[
  WalletTransaction(id:'tx1',title:'خدمت کاشت و طراحی',date:'۱۴۰۵/۰۸/۳۰',gross:1250000,commission:437500,deductions:0,net:437500,kind:'income',note:'درآمد پورسانت از نوبت فاطمه کریمی'),
  WalletTransaction(id:'tx2',title:'ترمیم ناخن',date:'۱۴۰۵/۰۸/۲۹',gross:680000,commission:238000,deductions:10000,net:228000,kind:'income'),
  WalletTransaction(id:'tx3',title:'تسویه دوره قبل',date:'۱۴۰۵/۰۸/۲۸',gross:0,commission:0,deductions:0,net:-2000000,kind:'settlement',note:'واریز به حساب'),
  WalletTransaction(id:'tx4',title:'پاداش عملکرد',date:'۱۴۰۵/۰۸/۲۵',gross:0,commission:0,deductions:0,net:1200000,kind:'bonus'),
  WalletTransaction(id:'tx5',title:'کسورات',date:'۱۴۰۵/۰۸/۲۴',gross:0,commission:0,deductions:150000,net:-150000,kind:'deduction')
 ];
 final settlements=<SettlementRequest>[
  SettlementRequest(id:'st1',amount:1500000,date:'۱۴۰۵/۰۸/۲۶',status:SettlementStatus.paid,note:'تسویه دوره گذشته'),
  SettlementRequest(id:'st2',amount:800000,date:'۱۴۰۵/۰۸/۳۰',status:SettlementStatus.pending,note:'در انتظار بررسی مدیر')
 ];
 final customers=<Customer>[
  const Customer('مریم احمدی','۰۹۱۲۱۲۳۴۵۶۷',12,'این هفته','ترمیم ناخن',email:'maryam@example.com',joined:'۱۴۰۵/۰۳/۰۵',points:920,note:'ترجیح رنگ‌های طبیعی'),
  const Customer('سارا محمدی','۰۹۱۲۳۴۵۶۷۸۹',8,'۲ روز پیش','کاشت ناخن',email:'sara@example.com',joined:'۱۴۰۵/۰۵/۲۰',points:640),
  const Customer('نیلوفر رضایی','۰۹۳۵۱۲۳۴۵۶۷',6,'۵ روز پیش','مانیکور',email:'nilou@example.com',joined:'۱۴۰۵/۰۶/۱۰',points:320),
  const Customer('آیدا موسوی','۰۹۱۹۸۷۶۵۴۳۲',1,'هفته گذشته','ژلیش',email:'aida@example.com',joined:'۱۴۰۵/۰۸/۲۸',points:40),
  const Customer('فاطمه کریمی','۰۹۰۲۱۲۳۴۵۶۷۸',18,'امروز','کاشت و طراحی',email:'fateme@example.com',joined:'۱۴۰۴/۱۲/۱۵',points:1540,note:'مشتری وفادار')
 ];
 final notices=<Notice>[
  Notice('یادآوری شیفت','فردا شیفت شما از ساعت ۹ شروع می‌شود.','امروز',category:NoticeCategory.manager,details:'شیفت فردا ساعت ۹:۰۰ شروع می‌شود. لطفاً ۱۰ دقیقه زودتر حضور داشته باشید.'),
  Notice('تسویه ثبت شد','تسویه دوره قبل در کیف پول ثبت شده است.','دیروز',category:NoticeCategory.settlement,details:'تسویه ۲٬۰۰۰٬۰۰۰ تومان ثبت شد.'),
  Notice('درخواست مشتری','یک درخواست نوبت جدید برای بررسی دارید.','۲ روز پیش',category:NoticeCategory.booking,details:'درخواست نوبت جدید برای کاشت ناخن دریافت شد.'),
  Notice('مرخصی تأیید شد','درخواست مرخصی شما تأیید شد.','۳ روز پیش',category:NoticeCategory.leave,details:'مرخصی روزانه شما تأیید شده است.')
 ];
 final shifts=<WorkShift>[
  WorkShift(weekday:6,dayName:'شنبه',start:'09:00',end:'18:00'),
  WorkShift(weekday:7,dayName:'یکشنبه',start:'09:00',end:'18:00'),
  WorkShift(weekday:1,dayName:'دوشنبه',start:'09:00',end:'18:00'),
  WorkShift(weekday:2,dayName:'سه‌شنبه',start:'09:00',end:'18:00'),
  WorkShift(weekday:3,dayName:'چهارشنبه',start:'09:00',end:'18:00'),
  WorkShift(weekday:4,dayName:'پنجشنبه',start:'09:00',end:'14:00'),
  WorkShift(weekday:5,dayName:'جمعه',start:'',end:'',isHoliday:true,note:'روز تعطیل')
 ];
 final shiftRequests=<ShiftChangeRequest>[
  ShiftChangeRequest(id:'sr1',weekday:4,dayName:'پنجشنبه',requestedStart:'10:00',requestedEnd:'16:00',reason:'نیاز به جابه‌جایی برنامه',status:ShiftRequestStatus.pending)
 ];
 int get income=>wallet.where((e)=>e.amount>0).fold(0,(s,e)=>s+e.amount);
 int get paid=>wallet.where((e)=>e.amount<0).fold(0,(s,e)=>s+e.amount.abs());
 int get pending=>bookings.where((b)=>b.status==BookingStatus.pending).length;
 void addLeave(LeaveRequest l)=>leaves.insert(0,l);
}