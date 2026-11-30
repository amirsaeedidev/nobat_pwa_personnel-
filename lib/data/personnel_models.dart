import 'package:flutter/material.dart';
enum BookingStatus { pending, confirmed, completed, cancelled }
enum LeaveStatus { pending, approved, rejected }
class Booking { Booking({required this.id,required this.customer,required this.service,required this.date,required this.time,required this.price,required this.status,this.note='' }); final String id,customer,service,time,note; final DateTime date; final int price; BookingStatus status; }
class LeaveRequest { LeaveRequest({required this.id,required this.from,required this.to,required this.type,required this.note,this.status=LeaveStatus.pending}); final String id,type,note; final DateTime from,to; LeaveStatus status; }
class WalletEntry { const WalletEntry(this.title,this.date,this.amount); final String title,date; final int amount; }
class Customer { const Customer(this.name,this.phone,this.visits,this.lastVisit,this.service); final String name,phone,lastVisit,service; final int visits; }
class Notice { Notice(this.title,this.body,this.date,{this.read=false}); final String title,body,date; bool read; }
