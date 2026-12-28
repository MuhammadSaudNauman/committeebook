import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/payment_local_source.dart';
import '../../data/repositories/payment_repository_impl.dart';
import '../../domain/entities/payment.dart';
import '../../domain/repositories/payment_repository.dart';
import '../../domain/usecases/confirm_payment.dart';
import '../../domain/usecases/get_payments.dart';
import '../../domain/usecases/get_pending_dues.dart';
import '../../domain/usecases/mark_paid.dart';
import '../../domain/usecases/raise_dispute.dart';

final paymentRepoProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepositoryImpl(PaymentLocalSource());
});

final paymentsProvider =
    FutureProvider.family<List<Payment>, String>((ref, committeeId) {
  return GetPayments(ref.read(paymentRepoProvider))(committeeId);
});

final markPaidProvider = Provider((ref) => MarkPaid(ref.read(paymentRepoProvider)));
final confirmPaymentProvider =
    Provider((ref) => ConfirmPayment(ref.read(paymentRepoProvider)));
final raiseDisputeProvider =
    Provider((ref) => RaiseDispute(ref.read(paymentRepoProvider)));
final pendingDuesProvider = Provider((ref) => GetPendingDues());
