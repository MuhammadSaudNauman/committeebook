import '../../domain/entities/payment.dart';
import '../../domain/repositories/payment_repository.dart';
import '../datasources/payment_local_source.dart';
import '../models/payment_model.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  final PaymentLocalSource local;

  PaymentRepositoryImpl(this.local);

  @override
  Future<List<Payment>> getPayments(String committeeId) {
    return local.getPayments(committeeId);
  }

  // every change is saved as "not synced", the sync service uploads it later
  @override
  Future<void> savePayment(Payment payment) {
    return local.save(PaymentModel.fromEntity(payment, isSynced: false));
  }
}
