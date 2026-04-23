import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:castle_black/firebase_options.dart';
import 'package:castle_black/core/theme.dart';
import 'package:castle_black/core/auth_service.dart';
import 'package:castle_black/core/app_state.dart';
import 'package:castle_black/screens/auth/login_screen.dart';
import 'package:castle_black/screens/shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // ⚙️ Load persisted settings
  await AppState.loadSettings();

  // 🔐 Disable Auth Persistence: For security, the app will now auto-lock
  //    and return to the Login screen every time the browser is refreshed.
  await FirebaseAuth.instance.setPersistence(Persistence.NONE);

  runApp(const CastleBlackApp());
}

class CastleBlackApp extends StatelessWidget {
  const CastleBlackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService.userStream,
      builder: (context, snapshot) {
        final user = snapshot.data;

        return MaterialApp(
          title: 'Castle Black Enterprise',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: CB.isDark ? Brightness.dark : Brightness.light,
            scaffoldBackgroundColor: CB.bg,
            useMaterial3: true,
            fontFamily: 'Inter',
          ),
          home: user == null ? const LoginScreen() : const MainShell(),
        );
      },
    );
  }
}
