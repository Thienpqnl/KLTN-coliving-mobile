abstract class UtilityBillEvent {}

class FetchUtilityBills extends UtilityBillEvent {
  final String contractId;
  final String roomId;

  FetchUtilityBills({this.contractId = '', this.roomId = ''});
}

class SubmitPaymentProof extends UtilityBillEvent {
  final String billId;
  final String paymentProofUrl;
  SubmitPaymentProof({required this.billId, required this.paymentProofUrl});
}

class ApprovePaymentProof extends UtilityBillEvent {
  final String billId;
  ApprovePaymentProof(this.billId);
}
