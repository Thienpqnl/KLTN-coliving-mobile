import '../../domain/entities/utility_bill.dart';

abstract class UtilityBillState {}

class UtilityBillInitial extends UtilityBillState {}

class UtilityBillLoading extends UtilityBillState {}

class UtilityBillLoaded extends UtilityBillState {
  final List<UtilityBillEntity> bills;
  UtilityBillLoaded({required this.bills});
}

class PaymentProofSubmitted extends UtilityBillState {
  final String message;
  PaymentProofSubmitted({required this.message});
}

class PaymentProofApproved extends UtilityBillState {
  final String message;
  PaymentProofApproved({required this.message});
}

class UtilityBillFailure extends UtilityBillState {
  final String error;
  UtilityBillFailure(this.error);
}
