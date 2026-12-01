import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/personnel_models.dart';
import '../utils/jalali_date.dart';
import '../theme/personnel_theme.dart';
import '../data/personnel_mock_repository.dart';

DateTime _parseWalletDate(String raw){
 final digitsOnly=raw.replaceAll(RegExp(r'[^0-9]'),'');
 if(digitsOnly.length>=8){
  final year=int.tryParse(digitsOnly.substring(0,4))??2000;
  final month=int.tryParse(digitsOnly.substring(4,6))??1;
  final day=int.tryParse(digitsOnly.substring(6,8))??1;
  return DateTime(year,month,day);
 }
 return DateTime.now();
}
class DashboardProvider extends ChangeNotifier {
 DashboardProvider(this.repo); final PersonnelMockRepository repo;
 int get requests=>repo.pending; int get income=>repo.income;
 List<Booking> get today=>repo.bookings.where((b)=>b.date.day==DateTime.now().day&&b.date.month==DateTime.now().month).toList();
 void respond(String id,bool accepted){final b=repo.bookings.firstWhere((b)=>b.id==id);b.status=accepted?BookingStatus.confirmed:BookingStatus.cancelled;notifyListeners();}
}
DateTime _jalaliMonthStart(DateTime date){final j=JalaliDate.fromGregorian(date);return JalaliDate(j.year,j.month,1).toGregorian();}
class CalendarProvider extends ChangeNotifier {
 CalendarProvider(this.repo);final PersonnelMockRepository repo;
 DateTime selected=DateTime.now();
 late DateTime month = _jalaliMonthStart(DateTime.now());
 List<Booking> get dayBookings=>onDate(selected);
 List<Booking> onDate(DateTime d)=>repo.bookings.where((b)=>b.date.year==d.year&&b.date.month==d.month&&b.date.day==d.day).toList();
 void choose(DateTime d){selected=d;notifyListeners();}
 void moveMonth(int delta){final jalali=JalaliDate.fromGregorian(month).addMonths(delta);month=JalaliDate(jalali.year,jalali.month,1).toGregorian();notifyListeners();}
 void showMonth(DateTime date){month=DateTime(date.year,date.month,1);notifyListeners();}
 void requestMove(Booking b,DateTime newDate,String newTime,String note){b.requestType=BookingRequestType.move;b.requestDate=newDate;b.requestTime=newTime;b.requestNote=note;b.requestStatus=BookingRequestStatus.pending;notifyListeners();}
 void requestCancel(Booking b,String note){b.requestType=BookingRequestType.cancel;b.requestDate=null;b.requestTime=null;b.requestNote=note;b.requestStatus=BookingRequestStatus.pending;notifyListeners();}
}
class WalletProvider extends ChangeNotifier {
 WalletProvider(this.repo);final PersonnelMockRepository repo;int filter=0,period=0;DateTime? from,to;
 List<WalletEntry> get list=>repo.wallet.where((e)=>filter==0||(filter==1&&e.amount>0)||(filter==2&&e.amount<0)).toList();
 List<WalletTransaction> get transactions=>repo.transactions.where((e){final d=_parseWalletDate(e.date);final kindOk=filter==0||(filter==1&&e.net>0)||(filter==2&&e.net<0);final dateOk=(from==null||!d.isBefore(DateTime(from!.year,from!.month,from!.day)))&&(to==null||!d.isAfter(DateTime(to!.year,to!.month,to!.day)));return kindOk&&dateOk;}).toList();
 List<SettlementRequest> get settlements=>repo.settlements;
 int get balance=>repo.transactions.fold<int>(0,(s,e)=>s+e.net);
 int get gross=>repo.transactions.fold<int>(0,(s,e)=>s+e.gross);
 int get commission=>repo.transactions.fold<int>(0,(s,e)=>s+e.commission);
 int get deductions=>repo.transactions.fold<int>(0,(s,e)=>s+e.deductions);
 int get netIncome=>repo.transactions.where((e)=>e.kind=='income').fold<int>(0,(s,e)=>s+e.net);
 void setFilter(int f){filter=f;notifyListeners();}
 void setPeriod(int v){period=v;notifyListeners();}
 void setDateRange(DateTime? a,DateTime? b){from=a;to=b;notifyListeners();}
 void requestSettlement(int amount,String note){repo.settlements.insert(0,SettlementRequest(id:DateTime.now().microsecondsSinceEpoch.toString(),amount:amount,date:'امروز',status:SettlementStatus.pending,note:note));notifyListeners();}
}
class LeaveProvider extends ChangeNotifier {
 LeaveProvider(this.repo);final PersonnelMockRepository repo;bool busy=false;int filter=0;
 List<LeaveRequest> get list=>repo.leaves.where((l)=>filter==0||(filter==1&&l.status==LeaveStatus.approved)||(filter==2&&l.status==LeaveStatus.rejected)||(filter==3&&l.status==LeaveStatus.pending)).toList();
 void setFilter(int v){filter=v;notifyListeners();}
 void cancel(LeaveRequest l){if(l.status==LeaveStatus.pending){l.status=LeaveStatus.cancelled;notifyListeners();}}
 Future<void> add(DateTime from,DateTime to,String type,String note,{String startTime='',String endTime=''})async{busy=true;notifyListeners();await Future<void>.delayed(const Duration(milliseconds:150));repo.addLeave(LeaveRequest(id:DateTime.now().microsecondsSinceEpoch.toString(),from:from,to:to,type:type,note:note,startTime:startTime,endTime:endTime));busy=false;notifyListeners();}
}
class CustomerProvider extends ChangeNotifier {
 CustomerProvider(this.repo);final PersonnelMockRepository repo;String search='';int segment=0,sort=0;
 List<Customer> get list {
  final filtered=repo.customers.where((c)=>(c.name.contains(search)||c.phone.contains(search))&&(segment==0||(segment==1&&c.isLoyal)||(segment==2&&c.isNew))).toList();
  if(sort==1)filtered.sort((a,b)=>a.visits.compareTo(b.visits));
  if(sort==2)filtered.sort((a,b)=>b.name.compareTo(a.name));
  if(sort==3)filtered.sort((a,b)=>a.name.compareTo(b.name));
  return filtered;
 }
 List<Booking> history(Customer c)=>repo.bookings.where((b)=>b.customer==c.name).toList()..sort((a,b)=>b.date.compareTo(a.date));
 void query(String s){search=s;notifyListeners();}
 void setSegment(int v){segment=v;notifyListeners();}
 void setSort(int v){sort=v;notifyListeners();}
}
class NoticeProvider extends ChangeNotifier {
 NoticeProvider(this.repo);final PersonnelMockRepository repo;NoticeCategory? filter;bool unreadOnly=false;
 List<Notice> get list=>repo.notices.where((n)=>(filter==null||n.category==filter)&&(!unreadOnly||!n.read)).toList();
 int get unread=>repo.notices.where((n)=>!n.read).length;
 void read(Notice n){n.read=true;notifyListeners();}
 void readAll(){for(final n in repo.notices){n.read=true;}notifyListeners();}
 void setFilter(NoticeCategory? v){filter=v;notifyListeners();}
 void setUnreadOnly(bool v){unreadOnly=v;notifyListeners();}
}

class ShiftProvider extends ChangeNotifier {
 ShiftProvider(this.repo); final PersonnelMockRepository repo;
 List<WorkShift> get shifts=>repo.shifts;
 List<ShiftChangeRequest> get requests=>repo.shiftRequests;
 WorkShift shiftFor(int weekday)=>repo.shifts.firstWhere((s)=>s.weekday==weekday);
 void updateShift(int weekday,{String? start,String? end,bool? holiday,String? note}) {
  final s=shiftFor(weekday); if(start!=null)s.start=start; if(end!=null)s.end=end; if(holiday!=null)s.isHoliday=holiday; if(note!=null)s.note=note; notifyListeners();
 }
 void requestChange(int weekday,String start,String end,String reason) {
  final s=shiftFor(weekday);
  repo.shiftRequests.insert(0,ShiftChangeRequest(id:DateTime.now().microsecondsSinceEpoch.toString(),weekday:weekday,dayName:s.dayName,requestedStart:start,requestedEnd:end,reason:reason));
  notifyListeners();
 }
 void cancelRequest(ShiftChangeRequest request){if(request.status==ShiftRequestStatus.pending){repo.shiftRequests.remove(request);notifyListeners();}}
}

/// Cycles through the four palettes shared with the main DateTime app.
class PaletteProvider extends ChangeNotifier {
 PaletteProvider(){_restore();}
 int index=3;
 String get label=>PersonnelPalette.all[index].label;
 Future<void> _restore() async {
  final prefs=await SharedPreferences.getInstance();
  index=prefs.getInt('personnel_palette_index')??3;
  index=index%PersonnelPalette.all.length;
  PersonnelTheme.activate(index);
  notifyListeners();
 }
 void next(){
  index=(index+1)%PersonnelPalette.all.length;
  PersonnelTheme.activate(index);
  SharedPreferences.getInstance().then((prefs)=>prefs.setInt('personnel_palette_index',index));
  notifyListeners();
 }
}
