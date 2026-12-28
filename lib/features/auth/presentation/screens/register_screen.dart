import 'package:committeebook/core/utils/snack.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  String role = 'member';
  bool loading = false;

  Future<void> register() async {
    setState(() => loading = true);
    try {
      final user = await ref.read(registerProvider)(
          name.text, phone.text, email.text, password.text, role);
      ref.read(currentUserProvider.notifier).state = user;
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) snack(context, e.toString());
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('register')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'name'),
            ),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'phone',
                helperText: 'use the same number the organizer added',
              ),
            ),
            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'email'),
            ),
            TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'password'),
            ),
            const SizedBox(height: 16),
            DropdownButton<String>(
              value: role,
              isExpanded: true,
              items: const [
                DropdownMenuItem(value: 'member', child: Text('member')),
                DropdownMenuItem(value: 'organizer', child: Text('organizer')),
              ],
              onChanged: (v) => setState(() => role = v!),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: loading ? null : register,
              child: Text(loading ? 'wait...' : 'register'),
            ),
          ],
        ),
      ),
    );
  }
}
