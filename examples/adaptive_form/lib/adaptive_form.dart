// Preserves Flutter <3.47 compatibility (sdk: >=3.6.0 <4.0.0).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Example implementation of the responsive form standard (FU-UI-001).
///
/// Rules demonstrated by this app:
/// - Uses [MediaQuery] breakpoints instead of hardcoded layouts.
/// - Text fields are validated by the form; the submit action only acts
///   when the form validates (invalid input shows field errors and the
///   submit does nothing).
/// - Works unchanged across phone / tablet / desktop (see the test matrix).
class AdaptiveLoginForm extends StatefulWidget {
  const AdaptiveLoginForm({super.key});

  @override
  State<AdaptiveLoginForm> createState() => _AdaptiveLoginFormState();
}

class _AdaptiveLoginFormState extends State<AdaptiveLoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _userController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _userController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    final valid = _formKey.currentState!.validate();
    if (!valid || _submitting) return;
    _submitting = true;
    // Simulated async submit. No real network here.
    Future<void>.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _submitting = false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Submitted (simulated).')),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 840;
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _userController,
            decoration: const InputDecoration(labelText: 'Username'),
            validator: (v) => (v == null || v.isEmpty) ? 'required' : null,
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Password'),
            validator: (v) =>
                (v == null || v.length < 4) ? 'min 4 chars' : null,
          ),
          const SizedBox(height: 16),
          isWide
              ? Row(
                  children: [
                    ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      child: const Text('Submit'),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () => _formKey.currentState!.reset(),
                      child: const Text('Reset'),
                    ),
                  ],
                )
              : Column(
                  children: [
                    ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      child: const Text('Submit'),
                    ),
                    TextButton(
                      onPressed: () => _formKey.currentState!.reset(),
                      child: const Text('Reset'),
                    ),
                  ],
                ),
        ],
      ),
    );
  }
}
