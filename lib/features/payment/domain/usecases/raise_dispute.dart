import '../entities/payment.dart';
import '../repositories/payment_repository.dart';

// organizer disputes: money was not received
class RaiseDispute {
  final PaymentRepository repo;

  RaiseDispute(this.repo);

  Future<void> call(Payment p) {
    return repo.savePayment(p.withStatus(PaymentStatus.disputed));
  }
}
