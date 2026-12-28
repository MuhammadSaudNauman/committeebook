import '../entities/payment.dart';
import '../repositories/payment_repository.dart';

class GetPayments {
  final PaymentRepository repo;

  GetPayments(this.repo);

  Future<List<Payment>> call(String committeeId) => repo.getPayments(committeeId);
}
