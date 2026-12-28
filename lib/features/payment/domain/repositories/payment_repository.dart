import '../entities/payment.dart';

abstract class PaymentRepository {
  Future<List<Payment>> getPayments(String committeeId);

  Future<void> savePayment(Payment payment);
}
