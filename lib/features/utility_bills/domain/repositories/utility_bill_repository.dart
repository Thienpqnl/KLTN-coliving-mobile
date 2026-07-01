import '../entities/utility_bill.dart';

abstract class UtilityBillRepository {
  Future<List<UtilityBillEntity>> getUtilityBills(String contractId);
  Future<String> getContractIdByRoomId(String roomId);
  Future<UtilityBillEntity> submitPaymentProof(
    String billId,
    String paymentProofUrl,
  );
  Future<UtilityBillEntity> approvePaymentProof(String billId);
}
