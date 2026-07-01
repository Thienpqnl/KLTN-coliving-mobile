import '../../domain/entities/utility_bill.dart';
import '../../domain/repositories/utility_bill_repository.dart';
import '../datasources/utility_bill_remote_datasource.dart';

class UtilityBillRepositoryImpl implements UtilityBillRepository {
  final UtilityBillRemoteDataSource remoteDataSource;

  UtilityBillRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<UtilityBillEntity>> getUtilityBills(String contractId) async {
    return await remoteDataSource.fetchUtilityBills(contractId);
  }

  @override
  Future<String> getContractIdByRoomId(String roomId) async {
    return await remoteDataSource.fetchContractIdByRoomId(roomId);
  }

  @override
  Future<UtilityBillEntity> submitPaymentProof(
    String billId,
    String paymentProofUrl,
  ) async {
    return await remoteDataSource.submitPaymentProof(billId, paymentProofUrl);
  }

  @override
  Future<UtilityBillEntity> approvePaymentProof(String billId) async {
    return await remoteDataSource.approvePaymentProof(billId);
  }
}
