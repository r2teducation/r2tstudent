import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:r2tinstitute/homewidget.dart';

class LoginWidget extends StatefulWidget {
  const LoginWidget({super.key});

  @override
  State<LoginWidget> createState() => _LoginWidgetState();
}

class _LoginWidgetState extends State<LoginWidget> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String _hash(String v) => v.trim(); // placeholder

  // ======================================================
  // LOGIN
  // ======================================================
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final password = _hash(_passwordController.text);

    try {
      final snap = await FirebaseFirestore.instance
          .collection('students')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (snap.docs.isEmpty) {
        _showNotRegisteredDialog();
        return;
      }

      final doc = snap.docs.first;
      final data = doc.data();

      if (data['passwordHash'] != password) {
        _showSnack('❌ Wrong password', Colors.red);
        return;
      }

      final status = data['status'];

      if (status == 'pending') {
        _showSnack(
          '⏳ Your registration is under admin review',
          Colors.orange,
        );
        return;
      }

      if (status == 'rejected') {
        _showSnack(
          '❌ Rejected: ${data['rejectedReason'] ?? 'Contact admin'}',
          Colors.red,
        );
        return;
      }

      if (status == 'active') {
        await doc.reference.update({
          'lastLoginAt': FieldValue.serverTimestamp(),
        });

        _showSnack('✅ Login successful', Colors.green);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeWidget()),
        );
      }
    } catch (e) {
      _showSnack('Login failed: $e', Colors.red);
    }
  }

  // ======================================================
  // NOT REGISTERED
  // ======================================================
  void _showNotRegisteredDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Not Registered'),
        content: const Text(
          'You are not registered with R2T.\nWould you like to register?',
        ),
        actions: [
          _pillOutlineButton(
            label: 'Cancel',
            onTap: () => Navigator.pop(context),
          ),
          _pillFilledButton(
            label: 'Yes',
            onTap: () {
              Navigator.pop(context);
              _openRegisterDialog();
            },
          ),
        ],
      ),
    );
  }

  // ======================================================
  // REGISTER
  // ======================================================
  void _openRegisterDialog() {
    final formKey = GlobalKey<FormState>();

    final name = TextEditingController();
    final email = TextEditingController();
    final phone = TextEditingController();
    final pass = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Student Registration'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(name, 'Name', Icons.person),
                const SizedBox(height: 12),
                _field(email, 'Email', Icons.email),
                const SizedBox(height: 12),
                _field(phone, 'Phone Number', Icons.phone),
                const SizedBox(height: 12),
                _field(pass, 'Password', Icons.lock, obscure: true),
              ],
            ),
          ),
        ),
        actions: [
          _pillOutlineButton(
            label: 'Cancel',
            onTap: () => Navigator.pop(context),
          ),
          _pillFilledButton(
            label: 'Submit',
            onTap: () async {
              if (!formKey.currentState!.validate()) return;

              await FirebaseFirestore.instance.collection('students').add({
                'name': name.text.trim(),
                'email': email.text.trim(),
                'phoneNumber': phone.text.trim(),
                'passwordHash': _hash(pass.text),
                'status': 'pending',
                'requestedFrom': 'studentApp',
                'createdAt': FieldValue.serverTimestamp(),
              });

              Navigator.pop(context);

              _showSnack(
                '✅ Registration submitted. Await admin approval.',
                Colors.green,
              );
            },
          ),
        ],
      ),
    );
  }

  // ======================================================
  // UI
  // ======================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RawKeyboardListener(
        focusNode: FocusNode(),
        onKey: (e) =>
            e is RawKeyDownEvent && e.logicalKey == LogicalKeyboardKey.enter
                ? _login()
                : null,
        child: Center(
          child: Form(
            key: _formKey,
            child: SizedBox(
              width: 380,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _field(_emailController, 'Email', Icons.email),
                  const SizedBox(height: 16),
                  _field(_passwordController, 'Password', Icons.lock,
                      obscure: true),
                  const SizedBox(height: 32),
                  _pillFilledButton(label: 'Login', onTap: _login),
                  TextButton(
                    onPressed: _openRegisterDialog,
                    child: const Text('Register',
                        style: TextStyle(color: Colors.black)),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon,
      {bool obscure = false}) {
    return TextFormField(
      controller: c,
      obscureText: obscure,
      validator: (v) => v == null || v.isEmpty ? 'Required' : null,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
    );
  }

  Widget _pillFilledButton(
      {required String label, required VoidCallback onTap}) {
    return SizedBox(
      height: 42,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          shape: const StadiumBorder(),
        ),
        child: Text(label),
      ),
    );
  }

  Widget _pillOutlineButton(
      {required String label, required VoidCallback onTap}) {
    return SizedBox(
      height: 42,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          shape: const StadiumBorder(),
          side: const BorderSide(color: Colors.black),
        ),
        child: Text(label),
      ),
    );
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }
}