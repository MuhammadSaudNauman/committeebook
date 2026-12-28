import '../entities/payment.dart';
import '../repositories/payment_repository.dart';

// organizer confirms the money was received
class ConfirmPayment {
  final PaymentRepository repo;

  ConfirmPayment(this.repo);

  Future<void> call(Payment p) {
    return repo.savePayment(p.withStatus(PaymentStatus.confirmed));
  }
}
