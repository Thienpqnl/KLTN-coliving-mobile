import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/utility_bill_repository.dart';
import 'utility_bill_event.dart';
import 'utility_bill_state.dart';

class UtilityBillBloc extends Bloc<UtilityBillEvent, UtilityBillState> {
  final UtilityBillRepository repository;

  UtilityBillBloc({required this.repository}) : super(UtilityBillInitial()) {
    on<FetchUtilityBills>((event, emit) async {
      emit(UtilityBillLoading());
      try {
        String contractId = event.contractId.trim();

        if (contractId.isEmpty && event.roomId.trim().isNotEmpty) {
          contractId = await repository.getContractIdByRoomId(
            event.roomId.trim(),
          );
        }

        if (contractId.isEmpty) {
          throw Exception('Không tìm thấy contractId để tải hóa đơn điện nước');
        }

        final bills = await repository.getUtilityBills(contractId);
        emit(UtilityBillLoaded(bills: bills));
      } catch (e) {
        emit(UtilityBillFailure(e.toString()));
      }
    });

    on<SubmitPaymentProof>((event, emit) async {
      try {
        await repository.submitPaymentProof(
          event.billId,
          event.paymentProofUrl,
        );
        emit(
          PaymentProofSubmitted(
            message: 'Payment proof submitted successfully',
          ),
        );
      } catch (e) {
        emit(UtilityBillFailure(e.toString()));
      }
    });

    on<ApprovePaymentProof>((event, emit) async {
      try {
        await repository.approvePaymentProof(event.billId);
        emit(
          PaymentProofApproved(message: 'Payment proof approved successfully'),
        );
      } catch (e) {
        emit(UtilityBillFailure(e.toString()));
      }
    });
  }
}
