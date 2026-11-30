import 'personnel_models.dart';
class PersonnelMockRepository {
 final bookings=<Booking>[
 Booking(id:'b1',customer:'فاطمه کریمی',service:'کاشت و طراحی',date:DateTime.now(),time:'۰۹:۰۰',price:1250000,status:BookingStatus.completed),
 Booking(id:'b2',customer:'الناز صادقی',service:'ترمیم ناخن',date:DateTime.now(),time:'۱۱:۳۰',price:680000,status:BookingStatus.completed),
 Booking(id:'b3',customer:'آیدا موسوی',service:'ژلیش',date:DateTime.now(),time:'۱۴:۰۰',price:450000,status:BookingStatus.confirmed),
 Booking(id:'b4',customer:'مریم احمدی',service:'ترمیم ناخن',date:DateTime.now().add(const Duration(days:1)),time:'۱۰:۰۰',price:720000,status:BookingStatus.pending),
 Booking(id:'b5',customer:'سارا محمدی',service:'کاشت ناخن',date:DateTime.now().add(const Duration(days:1)),time:'۱۲:۳۰',price:1750000,status:BookingStatus.confirmed),
 Booking(id:'b6',customer:'نیلوفر رضایی',service:'مانیکور',date:DateTime.now().add(const Duration(days:2)),time:'۱۶:۰۰',price:390000,status:BookingStatus.pending)];
 final leaves=<LeaveRequest>[LeaveRequest(id:'l1',from:DateTime.now().add(const Duration(days:8)),to:DateTime.now().add(const Duration(days:8)),type:'روزانه',note:'کار شخصی',status:LeaveStatus.approved)];
 final wallet=<WalletEntry>[const WalletEntry('پورسانت خدمات کاشت','امروز • ۱۴:۲۵',850000),const WalletEntry('پرداخت حقوق','۲۸ آبان',-2000000),const WalletEntry('پورسانت ترمیم','۲۷ آبان',350000),const WalletEntry('پاداش عملکرد','۲۵ آبان',1200000),const WalletEntry('کسورات','۲۴ آبان',-150000)];
 final customers=<Customer>[const Customer('مریم احمدی','۰۹۱۲۱۲۳۴۵۶۷',12,'این هفته','ترمیم ناخن'),const Customer('سارا محمدی','۰۹۱۲۳۴۵۶۷۸۹',8,'۲ روز پیش','کاشت ناخن'),const Customer('نیلوفر رضایی','۰۹۳۵۱۲۳۴۵۶۷',6,'۵ روز پیش','مانیکور'),const Customer('آیدا موسوی','۰۹۱۹۸۷۶۵۴۳۲',5,'هفته گذشته','ژلیش'),const Customer('فاطمه کریمی','۰۹۰۲۱۲۳۴۵۶۷۸',18,'امروز','کاشت و طراحی')];
 final notices=<Notice>[Notice('یادآوری شیفت','فردا شیفت شما از ساعت ۹ شروع می‌شود.','امروز'),Notice('تسویه ثبت شد','تسویه دوره قبل در کیف پول ثبت شده است.','دیروز'),Notice('درخواست مشتری','یک درخواست نوبت جدید برای بررسی دارید.','۲ روز پیش')];
 int get income=>wallet.where((e)=>e.amount>0).fold(0,(s,e)=>s+e.amount);
 int get paid=>wallet.where((e)=>e.amount<0).fold(0,(s,e)=>s+e.amount.abs());
 int get pending=>bookings.where((b)=>b.status==BookingStatus.pending).length;
 void addLeave(LeaveRequest l)=>leaves.insert(0,l);
}
