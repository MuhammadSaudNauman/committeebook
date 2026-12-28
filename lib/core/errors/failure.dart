// app's own error, so the screen can show the message directly
class Failure implements Exception {
  final String message;

  Failure(this.message);

  @override
  String toString() => message;
}
