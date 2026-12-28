import '../entities/payment.dart';
import '../repositories/payment_repository.dart';

// member says the money was paid
class MarkPaid {
  final PaymentRepository repo;

  MarkPaid(this.repo);

  Future<void> call(Payment p) {
    return repo.savePayment(p.withStatus(PaymentStatus.paidByMember));
  }
}
