import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'signin.dart';
import 'register.dart';
import 'home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

final _appOffWhite = Color(0xFFFAF9F7);
final _mutedText = Color(0xFF5B5B5B);
final _accent = Color(0xFF486581);

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auth Demo',
      theme: ThemeData(
        scaffoldBackgroundColor: _appOffWhite,
        primaryColor: _accent,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _accent, background: _appOffWhite),
      ),
      home: const AuthHome(),
    );
  }
}

class AuthHome extends StatefulWidget {
  const AuthHome({super.key});
  @override
  State<AuthHome> createState() => _AuthHomeState();
}

class _AuthHomeState extends State<AuthHome> with SingleTickerProviderStateMixin {
  late final TabController _tc = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.hasData && snap.data != null) {
          // On successful auth navigate to HomeScreen and remove back history
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => HomeScreen(user: snap.data!)),
              (route) => false,
            );
          });
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Welcome'),
            centerTitle: true,
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: _mutedText,
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  TabBar(
                    controller: _tc,
                    indicator: const BoxDecoration(), // hide default indicator
                    labelColor: _accent, // highlighted text color
                    unselectedLabelColor: _mutedText,
                    labelStyle: const TextStyle(fontWeight: FontWeight.w700),
                    unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w400),
                    tabs: const [Tab(text: 'Sign In'), Tab(text: 'Register')],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: TabBarView(
                          controller: _tc,
                          children: [
                            SignInForm(onSignedIn: (user) {
                              Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(builder: (_) => HomeScreen(user: user)),
                                  (route) => false);
                            }),
                            RegisterForm(onRegistered: (user) {
                              Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(builder: (_) => HomeScreen(user: user)),
                                  (route) => false);
                            }),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
