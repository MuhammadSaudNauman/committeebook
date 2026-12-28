import 'dart:math';

// simple unique id: time + random number
String newId() {
  final time = DateTime.now().microsecondsSinceEpoch;
  final rand = Random().nextInt(9999);
  return '$time$rand';
}
