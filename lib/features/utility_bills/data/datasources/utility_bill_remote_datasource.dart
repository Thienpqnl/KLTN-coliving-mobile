import 'package:flutter_application_kltn/core/network/api_client.dart';
import 'package:flutter_application_kltn/core/network/api_exception.dart';

import '../model/utility_bill_model.dart';

abstract class UtilityBillRemoteDataSource {
  Future<List<UtilityBillModel>> fetchUtilityBills(String contractId);
  Future<String> fetchContractIdByRoomId(String roomId);
  Future<UtilityBillModel> submitPaymentProof(
    String billId,
    String paymentProofUrl,
  );
  Future<UtilityBillModel> approvePaymentProof(String billId);
}

class UtilityBillRemoteDataSourceImpl implements UtilityBillRemoteDataSource {
  final ApiClient apiClient;

  UtilityBillRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<UtilityBillModel>> fetchUtilityBills(String contractId) async {
    try {
      final response = await apiClient.get(
        '/contracts/$contractId/utility-bills',
      );
      final data = response.data['data'] as List<dynamic>;
      return UtilityBillModel.fromJsonList(data);
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<String> fetchContractIdByRoomId(String roomId) async {
    try {
      final response = await apiClient.get('/rooms/$roomId/contract');
      final data = response.data['data'] as Map<String, dynamic>?;
      final contractId = data?['id']?.toString() ?? '';
      if (contractId.isEmpty) {
        throw Exception('Không tìm thấy hợp đồng cho phòng này');
      }
      return contractId;
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<UtilityBillModel> submitPaymentProof(
    String billId,
    String paymentProofUrl,
  ) async {
    try {
      final response = await apiClient.post(
        '/utility-bills/$billId/proof',
        data: {'paymentProofUrl': paymentProofUrl},
      );
      return UtilityBillModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<UtilityBillModel> approvePaymentProof(String billId) async {
    try {
      final response = await apiClient.put('/utility-bills/$billId/approve');
      return UtilityBillModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }
}
