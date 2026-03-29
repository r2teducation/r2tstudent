import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:r2tinstitute/login.dart';

// ✅ Global ScaffoldMessenger key
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  bool dbConnected = false;

  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyB8lDBZYn8ArJTSMNqM81aApCQtRKmNvyk",
        authDomain: "r2tinstitute.firebaseapp.com",
        projectId: "r2tinstitute",
        storageBucket: "r2tinstitute.firebasestorage.app",
        messagingSenderId: "7425739378",
        appId: "1:7425739378:web:9d3b67b70dbd72b79a10eb",
      ),
    );

    await ensureAuth();

    // 🔥 Firestore ping (real connection test)
    await FirebaseFirestore.instance
        .collection('_healthcheck')
        .limit(1)
        .get();

    dbConnected = true;
  } catch (e) {
    dbConnected = false;
    debugPrint('DB connection error: $e');
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => GlobalData(),
      child: MainWidget(dbConnected: dbConnected),
    ),
  );
}

// ======================================================
// Anonymous Auth
// ======================================================
Future<void> ensureAuth() async {
  final auth = FirebaseAuth.instance;
  if (auth.currentUser == null) {
    await auth.signInAnonymously();
  }
}

// ======================================================
// App Root
// ======================================================
class MainWidget extends StatelessWidget {
  final bool dbConnected;
  const MainWidget({super.key, required this.dbConnected});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // 🔔 Show snackbar AFTER first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      scaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text(
            dbConnected
                ? '✅ DB connection successful'
                : '❌ DB connection failed',
          ),
          backgroundColor:
              dbConnected ? Colors.green : Colors.red,
        ),
      );
    });

    return MaterialApp(
      scaffoldMessengerKey: scaffoldMessengerKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        textTheme: GoogleFonts.outfitTextTheme(textTheme),
      ),
      home: const LoginWidget(),
    );
  }
}

// ======================================================
// Global State
// ======================================================
class GlobalData extends ChangeNotifier {
  bool _isUserLoggedIn = false;

  bool get isUserLoggedIn => _isUserLoggedIn;

  void setIsUserLoggedIn(bool value) {
    _isUserLoggedIn = value;
    notifyListeners();
  }
}