enum BookingStatus { pending, confirmed, completed, cancelled }
enum LeaveStatus { pending, approved, rejected, cancelled }
enum BookingRequestType { move, cancel }
enum BookingRequestStatus { pending, approved, rejected }
class Booking { Booking({required this.id,required this.customer,required this.service,required this.date,required this.time,required this.price,required this.status,this.note='',this.requestType,this.requestDate,this.requestTime,this.requestNote='',this.requestStatus=BookingRequestStatus.pending }); final String id,customer,service,time; String note; final DateTime date; final int price; BookingStatus status; BookingRequestType? requestType; DateTime? requestDate; String? requestTime; String requestNote; BookingRequestStatus requestStatus; }
class LeaveRequest { LeaveRequest({required this.id,required this.from,required this.to,required this.type,required this.note,this.status=LeaveStatus.pending,this.startTime='',this.endTime='',this.rejectionReason=''}); final String id,type,note,startTime,endTime; final DateTime from,to; LeaveStatus status; String rejectionReason; }
class WalletEntry { const WalletEntry(this.title,this.date,this.amount); final String title,date; final int amount; }
class Customer { const Customer(this.name,this.phone,this.visits,this.lastVisit,this.service,{this.email='',this.joined='۱۴۰۵/۰۱/۰۱',this.points=0,this.note='',this.address=''}); final String name,phone,lastVisit,service,email,joined,note,address; final int visits,points; bool get isLoyal=>visits>=8; bool get isNew=>visits<=2; }
enum NoticeCategory { booking, leave, settlement, manager, general }
class Notice { Notice(this.title,this.body,this.date,{this.read=false,this.category=NoticeCategory.general,this.details=''}); final String title,body,date,details; final NoticeCategory category; bool read; }

class WalletTransaction {
 WalletTransaction({required this.id,required this.title,required this.date,required this.gross,required this.commission,required this.deductions,required this.net,required this.kind,this.note=''});
 final String id,title,date,kind,note;
 final int gross,commission,deductions,net;
}
enum SettlementStatus { pending, approved, paid, rejected }
class SettlementRequest {
 SettlementRequest({required this.id,required this.amount,required this.date,required this.status,this.note='',this.managerNote=''});
 final String id,date,note;
 final int amount;
 SettlementStatus status;
 String managerNote;
}


enum ShiftRequestStatus { pending, approved, rejected }
class WorkShift {
 WorkShift({required this.weekday,required this.dayName,required this.start,required this.end,this.isHoliday=false,this.note=''});
 final int weekday; final String dayName; String start,end; bool isHoliday; String note;
}
class ShiftChangeRequest {
 ShiftChangeRequest({required this.id,required this.weekday,required this.dayName,required this.requestedStart,required this.requestedEnd,required this.reason,this.status=ShiftRequestStatus.pending,this.managerReason=''});
 final String id,dayName,requestedStart,requestedEnd,reason; final int weekday; ShiftRequestStatus status; String managerReason;
}
