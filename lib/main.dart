
import 'dart:async';
import 'dart:math' as math;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:video_player/video_player.dart';
import 'package:http/http.dart' as http;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:convert';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const NexoraApp());
}

const Color azul = Color(0xFF20C8FF);
const Color morado = Color(0xFF9857FF);
const Color fondo = Color(0xFF050817);
const Color panel = Color(0xFF111A30);

// Cuenta administradora principal de NEXORA. La seguridad real también se aplica en Firestore Rules.
const String nexoraAdminUid = 'UTBeCl3tY3h1X6hq8PkDhaq7vGD3';

class NexoraApp extends StatelessWidget {
  const NexoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NEXORA',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: fondo,
        colorScheme: const ColorScheme.dark(
          primary: azul,
          secondary: morado,
          surface: panel,
        ),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: fondo,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: panel,
          hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.07)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: azul, width: 1.4),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF0B1224),
          indicatorColor: azul.withOpacity(0.16),
          height: 70,
          labelTextStyle: MaterialStateProperty.resolveWith((states) {
            final selected = states.contains(MaterialState.selected);
            return TextStyle(
              color: selected ? azul : Colors.white54,
              fontSize: 11,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            );
          }),
          iconTheme: MaterialStateProperty.resolveWith((states) {
            return IconThemeData(
              color: states.contains(MaterialState.selected)
                  ? azul
                  : Colors.white54,
              size: 23,
            );
          }),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: const Color(0xFF1B2945),
          contentTextStyle: const TextStyle(color: Colors.white),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        chipTheme: ThemeData.dark().chipTheme.copyWith(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          side: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: fondo,
            body: Center(child: CircularProgressIndicator(color: azul)),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          return const MainScreen();
        }

        return const WelcomeScreen();
      },
    );
  }
}

// PORTADA NEXORA

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController animation;

  @override
  void initState() {
    super.initState();
    animation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    animation.dispose();
    super.dispose();
  }

  void abrirAcceso(String tipo) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AccessScreen(tipo: tipo)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxHeight < 760;
          final mascotHeight = compact ? 225.0 : 295.0;
          return Stack(
            children: [
              const Positioned.fill(child: CustomPaint(painter: StarPainter())),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.12),
                      radius: 1.15,
                      colors: [
                        const Color(0xFF123D83).withOpacity(0.78),
                        const Color(0xFF171044).withOpacity(0.86),
                        const Color(0xFF030615),
                      ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(22, compact ? 8 : 13, 22, 20),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - (compact ? 28 : 33),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0x66101836),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white24),
                              ),
                              child: IconButton(
                                tooltip: 'Configuración',
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Configuración próximamente.'),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.settings_rounded,
                                  color: Colors.white,
                                  size: 25,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: compact ? 0 : 4),
                        Column(
                          children: [
                            AnimatedBuilder(
                              animation: animation,
                              builder: (context, child) {
                                return Transform.scale(
                                  scale: 1 + animation.value * 0.035,
                                  child: child,
                                );
                              },
                              child: const NexoraLogo(size: 88),
                            ),
                            const SizedBox(height: 3),
                            ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                colors: [Colors.white, Color(0xFFBBD8FF), azul, morado],
                              ).createShader(bounds),
                              child: Text(
                                'NEXORA',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: compact ? 39 : 46,
                                  height: 1,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 4.2,
                                  shadows: const [Shadow(color: azul, blurRadius: 25)],
                                ),
                              ),
                            ),
                            const SizedBox(height: 9),
                            const Text(
                              'Tu mundo. Tu entretenimiento.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                fontStyle: FontStyle.italic,
                                letterSpacing: 0.4,
                                shadows: [Shadow(color: morado, blurRadius: 12)],
                              ),
                            ),
                            const SizedBox(height: 13),
                            Container(
                              width: 190,
                              height: 3,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                gradient: const LinearGradient(colors: [azul, morado]),
                                boxShadow: const [BoxShadow(color: azul, blurRadius: 12)],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: compact ? 0 : 7),
                        SizedBox(
                          height: mascotHeight,
                          child: const WelcomeMascot(),
                        ),
                        Column(
                          children: [
                            NeonButton(
                              text: 'Iniciar Sesión',
                              icon: Icons.person_rounded,
                              color: azul,
                              onTap: () => abrirAcceso('Iniciar sesión'),
                            ),
                            const SizedBox(height: 13),
                            NeonButton(
                              text: 'Crear Cuenta',
                              icon: Icons.person_add_alt_1_rounded,
                              color: morado,
                              onTap: () => abrirAcceso('Crear cuenta'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xCC080F27),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: azul.withOpacity(0.45), width: 1.2),
                            boxShadow: [
                              BoxShadow(color: azul.withOpacity(0.12), blurRadius: 18),
                            ],
                          ),
                          child: const Row(
                            children: [
                              WelcomeCategory(icon: Icons.movie_creation_rounded, label: 'Películas'),
                              WelcomeDivider(),
                              WelcomeCategory(icon: Icons.live_tv_rounded, label: 'Series'),
                              WelcomeDivider(),
                              WelcomeCategory(icon: Icons.sports_esports_rounded, label: 'Juegos'),
                              WelcomeDivider(),
                              WelcomeCategory(icon: Icons.star_rounded, label: 'Y mucho más...'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 17),
                        Row(
                          children: [
                            const Expanded(child: NeonLine()),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                'DISFRUTA  ·  EXPLORA  ·  DESCUBRE',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: azul,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2.0,
                                ),
                              ),
                            ),
                            const Expanded(child: NeonLine()),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class NexoraLogo extends StatelessWidget {
  final double size;

  const NexoraLogo({super.key, this.size = 100});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -0.55,
            child: Container(
              width: size * 0.94,
              height: size * 0.36,
              decoration: BoxDecoration(
                border: Border.all(color: azul, width: 4),
                borderRadius: BorderRadius.circular(100),
                boxShadow: const [
                  BoxShadow(color: azul, blurRadius: 13),
                ],
              ),
            ),
          ),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [azul, Colors.white, morado],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(bounds),
            child: Icon(
              Icons.change_history_rounded,
              size: size * 0.88,
              color: Colors.white,
            ),
          ),
          Icon(
            Icons.play_arrow_rounded,
            size: size * 0.35,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}

class WelcomeMascot extends StatelessWidget {
  const WelcomeMascot({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 285,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 7,
            child: Container(
              width: 235,
              height: 65,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: azul.withOpacity(0.45),
                    blurRadius: 42,
                    spreadRadius: 9,
                  ),
                  BoxShadow(
                    color: morado.withOpacity(0.35),
                    blurRadius: 55,
                    spreadRadius: 5,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            bottom: 45,
            child: Transform.rotate(
              angle: -0.15,
              child: const Icon(
                Icons.movie_filter_rounded,
                color: Color(0xFF9D7BFF),
                size: 76,
                shadows: [Shadow(color: morado, blurRadius: 18)],
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 75,
            child: Transform.rotate(
              angle: 0.12,
              child: Container(
                width: 72,
                height: 62,
                decoration: BoxDecoration(
                  color: const Color(0xFF111B42),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: morado, width: 2),
                  boxShadow: const [
                    BoxShadow(color: morado, blurRadius: 15),
                  ],
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: azul,
                  size: 49,
                ),
              ),
            ),
          ),
          Positioned(
            right: 8,
            bottom: 5,
            child: const Icon(
              Icons.local_movies_rounded,
              color: Color(0xFFFFB6DC),
              size: 57,
              shadows: [Shadow(color: morado, blurRadius: 15)],
            ),
          ),
          Positioned(
            left: 5,
            top: 18,
            child: Icon(
              Icons.star,
              color: azul.withOpacity(0.9),
              size: 18,
              shadows: const [Shadow(color: azul, blurRadius: 12)],
            ),
          ),
          Positioned(
            right: 25,
            top: 18,
            child: Icon(
              Icons.auto_awesome,
              color: morado.withOpacity(0.95),
              size: 22,
              shadows: const [Shadow(color: morado, blurRadius: 12)],
            ),
          ),
          const Positioned(
            bottom: 0,
            child: NexoraRobot(),
          ),
        ],
      ),
    );
  }
}

class NexoraRobot extends StatelessWidget {
  const NexoraRobot({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 225,
      height: 265,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 52,
            child: Container(
              width: 178,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: azul.withOpacity(0.18),
                    blurRadius: 45,
                    spreadRadius: 12,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              width: 150,
              height: 105,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(60),
                  bottom: Radius.circular(25),
                ),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF172C50),
                    Color(0xFF070F25),
                  ],
                ),
                border: Border.all(color: azul, width: 2),
                boxShadow: const [
                  BoxShadow(color: azul, blurRadius: 17),
                ],
              ),
              child: const Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.only(bottom: 17),
                  child: Text(
                    'N',
                    style: TextStyle(
                      color: azul,
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                      shadows: [Shadow(color: azul, blurRadius: 16)],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 43,
            child: Container(
              width: 153,
              height: 137,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(47),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFF1FAFF),
                    Color(0xFF9DBDD9),
                    Color(0xFF334C78),
                  ],
                ),
                border: Border.all(color: azul, width: 2.5),
                boxShadow: const [
                  BoxShadow(color: azul, blurRadius: 20),
                ],
              ),
              child: Center(
                child: Container(
                  width: 119,
                  height: 83,
                  decoration: BoxDecoration(
                    color: const Color(0xFF07132B),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: azul, width: 2),
                    boxShadow: const [
                      BoxShadow(color: azul, blurRadius: 12),
                    ],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      RobotEye(),
                      RobotEye(),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 8,
            child: Container(
              width: 150,
              height: 57,
              decoration: BoxDecoration(
                color: const Color(0xFF090F28),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(65),
                  bottom: Radius.circular(15),
                ),
                border: Border.all(color: azul, width: 2),
                boxShadow: const [
                  BoxShadow(color: morado, blurRadius: 12),
                ],
              ),
              child: const Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.only(bottom: 3),
                  child: Text(
                    'N',
                    style: TextStyle(
                      color: azul,
                      fontWeight: FontWeight.w900,
                      fontSize: 22,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 15,
            top: 80,
            child: _robotEar(azul),
          ),
          Positioned(
            right: 15,
            top: 80,
            child: _robotEar(morado),
          ),
          Positioned(
            right: 7,
            bottom: 78,
            child: Transform.rotate(
              angle: -0.65,
              child: Container(
                width: 43,
                height: 72,
                decoration: BoxDecoration(
                  color: const Color(0xFFB8D8F2),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: azul, width: 2),
                  boxShadow: const [
                    BoxShadow(color: azul, blurRadius: 13),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _robotEar(Color color) {
    return Container(
      width: 34,
      height: 68,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF172B50), Color(0xFF050B1D)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color, width: 2.5),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.85), blurRadius: 17),
        ],
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color.withOpacity(0.9), width: 2),
          color: color.withOpacity(0.16),
        ),
      ),
    );
  }
}

class RobotEye extends StatelessWidget {
  const RobotEye({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 29,
      decoration: BoxDecoration(
        color: azul,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: azul, blurRadius: 15),
        ],
      ),
    );
  }
}

class WelcomeCategory extends StatelessWidget {
  final IconData icon;
  final String label;

  const WelcomeCategory({
    super.key,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: azul, size: 27),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class WelcomeDivider extends StatelessWidget {
  const WelcomeDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 47,
      width: 1,
      color: morado.withOpacity(0.65),
    );
  }
}

class NeonLine extends StatelessWidget {
  const NeonLine({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 2,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.transparent, azul],
        ),
        boxShadow: [
          BoxShadow(color: azul.withOpacity(0.5), blurRadius: 8),
        ],
      ),
    );
  }
}

// BOTONES

class NeonButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const NeonButton({
    super.key,
    required this.text,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 66,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.38),
              blurRadius: 19,
              spreadRadius: 1,
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            backgroundColor: color == azul
                ? const Color(0xFF0879D9)
                : const Color(0xFF8500D7),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(40),
              side: BorderSide(color: color, width: 2),
            ),
            elevation: 0,
          ),
          child: Row(
            children: [
              Icon(icon, size: 31),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, size: 31),
            ],
          ),
        ),
      ),
    );
  }
}

// ACCESO FIREBASE

class AccessScreen extends StatefulWidget {
  final String tipo;

  const AccessScreen({super.key, required this.tipo});

  @override
  State<AccessScreen> createState() => _AccessScreenState();
}

class _AccessScreenState extends State<AccessScreen> {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool cargando = false;
  bool ocultarPassword = true;

  bool get esRegistro => widget.tipo == 'Crear cuenta';

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  String mensajeError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'El correo electrónico no es válido.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos.';
      case 'email-already-in-use':
        return 'Este correo ya tiene una cuenta.';
      case 'weak-password':
        return 'La contraseña debe tener al menos 6 caracteres.';
      case 'network-request-failed':
        return 'Revisa tu conexión a internet.';
      case 'too-many-requests':
        return 'Demasiados intentos. Inténtalo más tarde.';
      default:
        return 'No se pudo completar la operación. Inténtalo nuevamente.';
    }
  }

  Future<void> continuar() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => cargando = true);

    try {
      if (esRegistro) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text,
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text,
        );
      }

      if (mounted) Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mensajeError(e))),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ocurrió un error. Inténtalo nuevamente.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  Future<void> recuperarPassword() async {
    final email = emailController.text.trim();

    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Escribe tu correo para recuperar la contraseña.'),
        ),
      );
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Te enviamos un enlace para recuperar tu contraseña.',
            ),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mensajeError(e))),
        );
      }
    }
  }

  void cambiarTipo() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => AccessScreen(
          tipo: esRegistro ? 'Iniciar sesión' : 'Crear cuenta',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = esRegistro ? morado : azul;
    return Scaffold(
      backgroundColor: fondo,
      body: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: StarPainter())),
          Positioned(
            top: -110,
            right: -90,
            child: _AmbientGlow(color: accent.withOpacity(0.32), size: 250),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.arrow_back_rounded),
                          tooltip: 'Volver',
                        ),
                        const Spacer(),
                        const Text('NEXORA', style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3,
                        )),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Center(child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent.withOpacity(0.12),
                        border: Border.all(color: accent.withOpacity(0.6)),
                        boxShadow: [BoxShadow(color: accent.withOpacity(0.18), blurRadius: 28)],
                      ),
                      child: NexoraLogo(size: 76),
                    )),
                    const SizedBox(height: 24),
                    Text(
                      esRegistro ? 'ÚNETE A NEXORA' : 'QUÉ BUENO TENERTE DE VUELTA',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: 0.7),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      esRegistro ? 'Crea tu cuenta y comienza a descubrir.' : 'Inicia sesión para entrar a tu universo de entretenimiento.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white60, fontSize: 13, height: 1.5),
                    ),
                    const SizedBox(height: 30),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xCC101A32),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: accent.withOpacity(0.28)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text('CORREO ELECTRÓNICO', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
                          const SizedBox(height: 9),
                          TextFormField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            autocorrect: false,
                            decoration: const InputDecoration(hintText: 'tu correo electrónico', prefixIcon: Icon(Icons.email_outlined)),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Escribe tu correo electrónico.';
                              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value.trim())) return 'Escribe un correo válido.';
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          const Text('CONTRASEÑA', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
                          const SizedBox(height: 9),
                          TextFormField(
                            controller: passwordController,
                            obscureText: ocultarPassword,
                            decoration: InputDecoration(
                              hintText: 'Tu contraseña',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                onPressed: () => setState(() => ocultarPassword = !ocultarPassword),
                                icon: Icon(ocultarPassword ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'Escribe tu contraseña.';
                              if (esRegistro && value.length < 6) return 'Usa al menos 6 caracteres.';
                              return null;
                            },
                          ),
                          if (!esRegistro)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(onPressed: recuperarPassword, child: const Text('¿Olvidaste tu contraseña?', style: TextStyle(color: azul))),
                            )
                          else
                            const SizedBox(height: 18),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 56,
                            child: ElevatedButton.icon(
                              onPressed: cargando ? null : continuar,
                              icon: cargando ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Icon(esRegistro ? Icons.person_add_alt_1_rounded : Icons.login_rounded),
                              label: Text(esRegistro ? 'CREAR MI CUENTA' : 'ENTRAR A NEXORA', style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accent == azul ? const Color(0xFF0879D9) : const Color(0xFF7628C8),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: accent, width: 1.2)),
                                elevation: 0,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextButton(
                      onPressed: cambiarTipo,
                      child: Text(
                        esRegistro ? '¿Ya tienes cuenta? Inicia sesión' : '¿Aún no tienes cuenta? Regístrate',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: accent, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.verified_user_rounded, color: Colors.white38, size: 15),
                        SizedBox(width: 7),
                        Text('Acceso protegido mediante Firebase', style: TextStyle(color: Colors.white38, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// MENÚ PRINCIPAL

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selected = 0;

  final pages = const [
    HomePage(),
    MoviesPage(),
    ExplorePage(),
    LibraryPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      body: Stack(
        children: [
          const Positioned(
            top: -130,
            right: -110,
            child: _AmbientGlow(color: Color(0x3320C8FF), size: 260),
          ),
          IndexedStack(index: selected, children: pages),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xF20B1224),
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: azul.withOpacity(0.22)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.35), blurRadius: 22, offset: const Offset(0, 7))],
          ),
          child: Row(
            children: [
              _NavItem(icon: Icons.home_rounded, label: 'Inicio', selected: selected == 0, onTap: () => setState(() => selected = 0)),
              _NavItem(icon: Icons.movie_rounded, label: 'Películas', selected: selected == 1, onTap: () => setState(() => selected = 1)),
              _NavItem(icon: Icons.explore_rounded, label: 'Explorar', selected: selected == 2, onTap: () => setState(() => selected = 2)),
              _NavItem(icon: Icons.bookmark_rounded, label: 'Biblioteca', selected: selected == 3, onTap: () => setState(() => selected = 3)),
              _NavItem(icon: Icons.person_rounded, label: 'Perfil', selected: selected == 4, onTap: () => setState(() => selected = 4)),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({required this.icon, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          decoration: BoxDecoration(
            color: selected ? azul.withOpacity(0.13) : Colors.transparent,
            borderRadius: BorderRadius.circular(17),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: selected ? azul : Colors.white54, size: 22),
              const SizedBox(height: 4),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: selected ? azul : Colors.white54, fontSize: 9, fontWeight: selected ? FontWeight.w900 : FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}

class _AmbientGlow extends StatelessWidget {
  final Color color;
  final double size;

  const _AmbientGlow({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withOpacity(0.01),
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: color, blurRadius: 100, spreadRadius: 35)],
        ),
      ),
    );
  }
}

// PELÍCULAS DE DEMOSTRACIÓN

class MovieData {
  final String title;
  final String category;
  final String year;
  final String description;
  final String duration;
  final String image;

  const MovieData({
    required this.title,
    required this.category,
    required this.year,
    required this.description,
    required this.duration,
    required this.image,
  });
}

const List<MovieData> movies = [
  MovieData(
    title: 'Universo desconocido',
    category: 'Ciencia ficción',
    year: '2025',
    description:
        'Una expedición se adentra en los misterios del universo para descubrir mundos y secretos que cambiarán su destino.',
    duration: '1 h 48 min',
    image:
        'https://images.unsplash.com/photo-1462331940025-496dfbfc7564?w=900',
  ),
  MovieData(
    title: 'Mundo salvaje',
    category: 'Aventura',
    year: '2024',
    description:
        'Un viaje por paisajes extraordinarios donde la naturaleza revela toda su fuerza y belleza.',
    duration: '1 h 35 min',
    image:
        'https://images.unsplash.com/photo-1511497584788-876760111969?w=900',
  ),
  MovieData(
    title: 'La gran aventura',
    category: 'Acción',
    year: '2023',
    description:
        'Una aventura llena de desafíos, descubrimientos y decisiones que pondrán a prueba a sus protagonistas.',
    duration: '2 h 05 min',
    image:
        'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=900',
  ),
  MovieData(
    title: 'Más allá del espacio',
    category: 'Fantasía',
    year: '2025',
    description:
        'Una travesía imaginaria hacia lugares sorprendentes más allá de las estrellas.',
    duration: '1 h 52 min',
    image:
        'https://images.unsplash.com/photo-1446776811953-b23d57bd21aa?w=900',
  ),
  MovieData(
    title: 'Horizonte azul',
    category: 'Drama',
    year: '2022',
    description:
        'Una historia sobre nuevos comienzos, esperanza y la fuerza para seguir adelante.',
    duration: '1 h 41 min',
    image:
        'https://images.unsplash.com/photo-1470252649378-9c29740c9fa8?w=900',
  ),
  MovieData(
    title: 'Noche estelar',
    category: 'Ciencia ficción',
    year: '2024',
    description:
        'Un misterio en el espacio lleva a un grupo de exploradores a enfrentar lo desconocido.',
    duration: '1 h 56 min',
    image:
        'https://images.unsplash.com/photo-1500534623283-312aade485b7?w=900',
  ),
  MovieData(
    title: 'El planeta azul',
    category: 'Documental',
    year: '2023',
    description:
        'Un recorrido visual por algunos de los paisajes más fascinantes de nuestro planeta.',
    duration: '1 h 20 min',
    image:
        'https://images.unsplash.com/photo-1470770841072-f978cf4d019e?w=900',
  ),
  MovieData(
    title: 'Camino a la cima',
    category: 'Aventura',
    year: '2025',
    description:
        'Una aventura de superación en la que cada paso acerca a los protagonistas a su objetivo.',
    duration: '1 h 44 min',
    image:
        'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=900',
  ),
];

const List<String> movieGenres = [
  'Todas',
  'Acción',
  'Aventura',
  'Animación',
  'Comedia',
  'Crimen',
  'Documental',
  'Drama',
  'Familiar',
  'Fantasía',
  'Historia',
  'Terror',
  'Música',
  'Misterio',
  'Romance',
  'Ciencia ficción',
  'Suspenso',
  'Bélica',
  'Western',
];

// Guarda series y anime en la biblioteca privada del usuario.
Future<void> saveNexoraFavorite({
  required BuildContext context,
  required String type,
  required String id,
  required String title,
  required String category,
  required String year,
  required String description,
  required String image,
}) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Inicia sesión para guardar favoritos.')),
    );
    return;
  }
  try {
    final ref = FirebaseFirestore.instance
        .collection('users').doc(user.uid).collection('favorites')
        .doc('${type}_$id');
    await ref.set({
      'type': type, 'title': title, 'category': category, 'year': year,
      'description': description, 'image': image,
      'savedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agregado a Mi lista.')),
      );
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar. Inténtalo de nuevo.')),
      );
    }
  }
}

// REGISTRO DE HISTORIAL POR USUARIO
Future<void> saveNexoraHistory({
  required String title,
  required String type,
  String image = '',
}) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null || title.trim().isEmpty) return;
  try {
    final id = '${type}_${title.trim().toLowerCase().hashCode}';
    await FirebaseFirestore.instance
        .collection('users').doc(user.uid).collection('watch_history')
        .doc(id).set({
      'title': title,
      'type': type,
      'image': image,
      'watchedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  } catch (_) {}
}

// CATÁLOGO REAL DE SERIES - TVMAZE (CC BY-SA, CON ATRIBUCIÓN)

class SeriesData {
  final int id;
  final String title;
  final String genre;
  final String synopsis;
  final String year;
  final String image;
  final String status;
  final double rating;
  final String language;
  final String type;
  final String runtime;

  const SeriesData({
    required this.id,
    required this.title,
    required this.genre,
    required this.synopsis,
    required this.year,
    required this.image,
    required this.status,
    required this.rating,
    required this.language,
    required this.type,
    required this.runtime,
  });

  factory SeriesData.fromJson(Map<String, dynamic> json) {
    final premiered = (json['premiered'] ?? '').toString();
    final imageData = json['image'] is Map ? json['image'] as Map : null;
    final genresData = json['genres'];
    final genres = genresData is List
        ? genresData.map((item) => item.toString()).where((item) => item.isNotEmpty).join(' · ')
        : '';
    final rawSummary = (json['summary'] ?? 'Sin sinopsis disponible.').toString();
    final cleanSummary = rawSummary
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .trim();

    return SeriesData(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['name'] ?? 'Serie sin título').toString(),
      genre: genres.isEmpty ? 'Series' : genres,
      synopsis: cleanSummary.isEmpty ? 'Sin sinopsis disponible.' : cleanSummary,
      year: premiered.length >= 4 ? premiered.substring(0, 4) : 'Año no disponible',
      image: (imageData?['original'] ?? imageData?['medium'] ?? '').toString(),
      status: (json['status'] ?? 'Información no disponible').toString(),
      rating: ((json['rating'] is Map ? (json['rating'] as Map)['average'] : null) as num?)?.toDouble() ?? 0,
      language: (json['language'] ?? 'No especificado').toString(),
      type: (json['type'] ?? 'Serie').toString(),
      runtime: json['runtime'] == null ? 'No disponible' : '${json['runtime']} min',
    );
  }
}


// Traduce sinopsis y descripciones al español. Si el servicio no responde,
// evita mostrar una descripción en otro idioma.
final Map<String, String> _spanishTranslationCache = {};

Future<String> translateNexoraText(String text) async {
  final source = text.trim();
  if (source.isEmpty) return 'Descripción no disponible en español.';
  if (_spanishTranslationCache.containsKey(source)) {
    return _spanishTranslationCache[source]!;
  }
  final client = HttpClient();
  try {
    final uri = Uri.https('api.mymemory.translated.net', '/get', {
      'q': source.length > 450 ? source.substring(0, 450) : source,
      'langpair': 'en|es',
    });
    final request = await client.getUrl(uri).timeout(const Duration(seconds: 10));
    request.headers.set(HttpHeaders.userAgentHeader, 'NEXORA-Android/1.0');
    final response = await request.close().timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) throw Exception('Translation unavailable');
    final decoded = jsonDecode(await response.transform(utf8.decoder).join());
    final responseData = decoded is Map ? decoded['responseData'] : null;
    final translated = responseData is Map
        ? responseData['translatedText']?.toString().trim()
        : null;
    if (translated == null || translated.isEmpty) throw Exception('Empty translation');
    final clean = translated
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>');
    _spanishTranslationCache[source] = clean;
    return clean;
  } catch (_) {
    return 'Descripción no disponible en español por el momento.';
  } finally {
    client.close(force: true);
  }
}

Future<List<SeriesData>> searchTvMazeShows(String query) async {
  final client = HttpClient();
  try {
    final uri = Uri.https('api.tvmaze.com', '/search/shows', {'q': query});
    final request = await client.getUrl(uri).timeout(const Duration(seconds: 15));
    request.headers.set(HttpHeaders.userAgentHeader, 'NEXORA-Android/1.0');
    final response = await request.close().timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('No fue posible consultar el catálogo (${response.statusCode}).');
    }
    final body = await response.transform(utf8.decoder).join();
    final decoded = jsonDecode(body);
    if (decoded is! List) return [];
    return decoded
        .where((item) => item is Map && item['show'] is Map)
        .map((item) => SeriesData.fromJson(Map<String, dynamic>.from(item['show'] as Map)))
        .where((show) => show.id > 0)
        .toList();
  } finally {
    client.close(force: true);
  }
}

Future<List<SeriesData>> loadTvMazeCatalog() async {
  final client = HttpClient();
  try {
    final collected = <SeriesData>[];
    // Tres páginas amplían el catálogo sin depender de una única página.
    for (var page = 0; page < 3; page++) {
      final uri = Uri.https('api.tvmaze.com', '/shows', {'page': '$page'});
      final request = await client.getUrl(uri).timeout(const Duration(seconds: 20));
      request.headers.set(HttpHeaders.userAgentHeader, 'NEXORA-Android/1.0');
      final response = await request.close().timeout(const Duration(seconds: 20));
      if (response.statusCode == 404) break;
      if (response.statusCode != 200) {
        if (collected.isEmpty) throw Exception('No fue posible cargar el catálogo de series.');
        break;
      }
      final decoded = jsonDecode(await response.transform(utf8.decoder).join());
      if (decoded is! List || decoded.isEmpty) break;
      collected.addAll(decoded.whereType<Map>()
          .map((item) => SeriesData.fromJson(Map<String, dynamic>.from(item)))
          .where((show) => show.id > 0));
    }
    final unique = <int, SeriesData>{};
    for (final show in collected) { unique[show.id] = show; }
    return unique.values.toList();
  } finally {
    client.close(force: true);
  }
}

Future<List<Map<String, dynamic>>> loadTvMazeEpisodes(int showId) async {
  final client = HttpClient();
  try {
    final uri = Uri.https('api.tvmaze.com', '/shows/$showId/episodes');
    final request = await client.getUrl(uri).timeout(const Duration(seconds: 15));
    request.headers.set(HttpHeaders.userAgentHeader, 'NEXORA-Android/1.0');
    final response = await request.close().timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('No fue posible cargar los episodios.');
    }
    final body = await response.transform(utf8.decoder).join();
    final decoded = jsonDecode(body);
    if (decoded is! List) return [];
    return decoded.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
  } finally {
    client.close(force: true);
  }
}

class SeriesPage extends StatefulWidget {
  const SeriesPage({super.key});

  @override
  State<SeriesPage> createState() => _SeriesPageState();
}

class _SeriesPageState extends State<SeriesPage> {
  final TextEditingController searchController = TextEditingController();
  List<SeriesData> results = [];
  List<SeriesData> allSeries = [];
  bool loading = true;
  String? errorMessage;
  String selectedFilter = 'Todo';

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    final term = query.trim();
    setState(() {
      loading = true;
      errorMessage = null;
    });
    try {
      if (allSeries.isEmpty) {
        allSeries = await loadTvMazeCatalog();
      }
      var found = term.isEmpty
          ? List<SeriesData>.from(allSeries)
          : allSeries.where((show) =>
              show.title.toLowerCase().contains(term.toLowerCase()) ||
              show.genre.toLowerCase().contains(term.toLowerCase())).toList();
      if (selectedFilter == 'Populares') {
        found = found.where((show) => show.rating >= 7).toList()
          ..sort((a, b) => b.rating.compareTo(a.rating));
      } else if (selectedFilter == 'En emisión') {
        found = found.where((show) => show.status.toLowerCase() == 'running').toList();
      } else if (selectedFilter == 'Finalizadas') {
        found = found.where((show) => show.status.toLowerCase() == 'ended').toList();
      } else if (selectedFilter == 'Estrenos') {
        final currentYear = DateTime.now().year;
        found = found.where((show) => int.tryParse(show.year) != null && int.parse(show.year) >= currentYear - 1).toList()
          ..sort((a, b) => b.year.compareTo(a.year));
      }
      if (!mounted) return;
      setState(() {
        results = found;
        loading = false;
        if (found.isEmpty) errorMessage = 'No encontramos series con esa búsqueda.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        errorMessage = 'No se pudo conectar al catálogo. Revisa tu internet e inténtalo de nuevo.';
      });
    }
  }

  void _showDetails(BuildContext context, SeriesData series) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF101A30),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(5)))),
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(17),
                  child: series.image.isEmpty
                      ? Container(height: 175, width: double.infinity, color: panel, child: const Icon(Icons.live_tv_rounded, color: azul, size: 55))
                      : Image.network(series.image, height: 175, width: double.infinity, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(height: 175, color: panel, child: const Icon(Icons.live_tv_rounded, color: azul, size: 55))),
                ),
                const SizedBox(height: 16),
                Text(series.title, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text('${series.genre}  ·  ${series.year}  ·  ${series.status}', style: const TextStyle(color: azul, fontSize: 11, fontWeight: FontWeight.w700)),
                const SizedBox(height: 7),
                Text('Idioma: ${series.language}  ·  Formato: ${series.type}  ·  Duración: ${series.runtime}  ·  Calificación: ${series.rating > 0 ? series.rating.toStringAsFixed(1) : 'Sin dato'}', style: const TextStyle(color: Colors.white54, fontSize: 10, height: 1.4)),
                const SizedBox(height: 12),
                FutureBuilder<String>(
                  future: translateNexoraText(series.synopsis),
                  builder: (context, snapshot) => Text(
                    snapshot.data ?? 'Traduciendo sinopsis al español...',
                    style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(width: double.infinity, height: 46, child: OutlinedButton.icon(
                  onPressed: () => saveNexoraFavorite(
                    context: sheetContext, type: 'series', id: series.id.toString(),
                    title: series.title, category: series.genre, year: series.year,
                    description: series.synopsis, image: series.image,
                  ),
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: const Text('AGREGAR A MI LISTA'),
                  style: OutlinedButton.styleFrom(foregroundColor: azul, side: const BorderSide(color: azul)),
                )),
                const SizedBox(height: 18),
                const Text('TEMPORADAS Y EPISODIOS', style: TextStyle(color: azul, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
                const SizedBox(height: 9),
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: loadTvMazeEpisodes(series.id),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(padding: EdgeInsets.all(18), child: Center(child: CircularProgressIndicator(color: azul)));
                    }
                    if (snapshot.hasError) {
                      return const Text('No se pudieron cargar las temporadas y episodios.', style: TextStyle(color: Colors.white54, fontSize: 12));
                    }
                    final episodes = snapshot.data ?? [];
                    if (episodes.isEmpty) {
                      return const Text('No hay episodios publicados en el catálogo.', style: TextStyle(color: Colors.white54, fontSize: 12));
                    }
                    final seasonNumbers = episodes
                        .map((episode) => (episode['season'] as num?)?.toInt() ?? 0)
                        .where((season) => season > 0).toSet().toList()..sort();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: seasonNumbers.map((seasonNumber) {
                        final seasonEpisodes = episodes.where((episode) => (episode['season'] as num?)?.toInt() == seasonNumber).toList()
                          ..sort((a, b) => ((a['number'] as num?)?.toInt() ?? 0).compareTo((b['number'] as num?)?.toInt() ?? 0));
                        return Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(14), border: Border.all(color: morado.withOpacity(0.25))),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              const Icon(Icons.video_library_rounded, color: azul, size: 19),
                              const SizedBox(width: 8),
                              Expanded(child: Text('TEMPORADA $seasonNumber', style: const TextStyle(color: azul, fontSize: 12, fontWeight: FontWeight.w900))),
                              Text('${seasonEpisodes.length} episodios', style: const TextStyle(color: Colors.white54, fontSize: 10)),
                            ]),
                            const SizedBox(height: 9),
                            ...seasonEpisodes.map((episode) {
                              final number = episode['number'] ?? '?';
                              final name = (episode['name'] ?? 'Episodio').toString();
                              final rawSummary = (episode['summary'] ?? '').toString()
                                  .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
                                  .replaceAll(RegExp(r'<[^>]*>'), '').trim();
                              return InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () {
                                  Navigator.of(context).pop();
                                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlayerScreen(
                                    title: '${series.title} · E$number · $name', type: 'series', image: series.image,
                                  )));
                                },
                                child: Container(
                                margin: const EdgeInsets.only(bottom: 7),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: fondo.withOpacity(0.65), borderRadius: BorderRadius.circular(10)),
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Row(children: [
                                    const Icon(Icons.play_circle_outline_rounded, color: azul, size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text('E$number · $name', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800))),
                                  ]),
                                  if (rawSummary.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 28, top: 5),
                                      child: FutureBuilder<String>(
                                        future: translateNexoraText(rawSummary),
                                        builder: (context, translated) => Text(
                                          translated.data ?? 'Traduciendo descripción...',
                                          maxLines: 4, overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: Colors.white60, fontSize: 10, height: 1.4),
                                        ),
                                      ),
                                    ),
                                ]),
                              ));
                            }),
                          ]),
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(width: double.infinity, height: 48, child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlayerScreen(title: series.title, type: 'series', image: series.image)));
                  },
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('BUSCAR SERVIDORES', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                  style: ElevatedButton.styleFrom(backgroundColor: azul, foregroundColor: fondo, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13))),
                )),
                const SizedBox(height: 8),
                const Text('TVmaze aporta los datos de la serie. NEXORA busca las fuentes de reproducción configuradas para cada título o episodio.', style: TextStyle(color: Colors.white38, fontSize: 10, height: 1.4)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(title: const Row(children: [Icon(Icons.live_tv_rounded, color: azul), SizedBox(width: 9), Text('SERIES NEXORA')])),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('DESCUBRE SERIES REALES', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
                const SizedBox(height: 5),
                const Text('Busca títulos, consulta temporadas y conoce sus episodios.', style: TextStyle(color: Colors.white60, fontSize: 11)),
                const SizedBox(height: 14),
                TextField(
                  controller: searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: _search,
                  decoration: InputDecoration(
                    hintText: 'Buscar una serie...',
                    prefixIcon: const Icon(Icons.search_rounded, color: azul),
                    suffixIcon: IconButton(icon: const Icon(Icons.arrow_forward_rounded, color: azul), onPressed: () => _search(searchController.text)),
                    filled: true,
                    fillColor: panel,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(height: 36, child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: ['Todo', 'Populares', 'Estrenos', 'En emisión', 'Finalizadas'].map((filter) => Padding(
                    padding: const EdgeInsets.only(right: 7),
                    child: ChoiceChip(
                      label: Text(filter, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                      selected: selectedFilter == filter,
                      selectedColor: azul.withOpacity(0.22),
                      backgroundColor: panel,
                      labelStyle: TextStyle(color: selectedFilter == filter ? azul : Colors.white70),
                      side: BorderSide(color: selectedFilter == filter ? azul : Colors.white12),
                      onSelected: (_) { setState(() => selectedFilter = filter); _search(searchController.text); },
                    ),
                  )).toList(),
                )),
                const SizedBox(height: 7),
                Text('Catálogo ampliado · TVmaze · ${allSeries.length} series', style: const TextStyle(color: Colors.white38, fontSize: 10)),
              ]),
            ),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator(color: azul))
                  : errorMessage != null
                      ? Center(child: Padding(padding: const EdgeInsets.all(25), child: Column(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.cloud_off_rounded, color: Colors.white38, size: 38),
                          const SizedBox(height: 12),
                          Text(errorMessage!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60, fontSize: 12)),
                          const SizedBox(height: 12),
                          OutlinedButton(onPressed: () => _search(searchController.text), child: const Text('REINTENTAR')),
                        ])))
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(18, 4, 18, 25),
                          itemCount: results.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 13, mainAxisSpacing: 17, childAspectRatio: 0.62),
                          itemBuilder: (context, index) {
                            final series = results[index];
                            return InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => _showDetails(context, series),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Expanded(child: Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), border: Border.all(color: morado.withOpacity(0.3))),
                                  child: ClipRRect(borderRadius: BorderRadius.circular(14), child: series.image.isEmpty
                                      ? Container(color: panel, child: const Icon(Icons.live_tv_rounded, color: morado, size: 45))
                                      : Image.network(series.image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: panel, child: const Icon(Icons.live_tv_rounded, color: morado, size: 45)))),
                                )),
                                const SizedBox(height: 8),
                                Text(series.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                                const SizedBox(height: 3),
                                Text('${series.genre} · ${series.year}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54, fontSize: 9)),
                                if (series.rating > 0) Row(children: [const Icon(Icons.star_rounded, color: Color(0xFFFFC857), size: 12), const SizedBox(width: 3), Text(series.rating.toStringAsFixed(1), style: const TextStyle(color: Color(0xFFFFC857), fontSize: 9, fontWeight: FontWeight.w800))]),
                                Text(series.status, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: morado, fontSize: 9, fontWeight: FontWeight.w700)),
                              ]),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

// INICIO ESTILO PLATAFORMA DE STREAMING

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const List<CategoryData> categories = [
    CategoryData('Películas', Icons.movie_rounded),
    CategoryData('Series', Icons.live_tv_rounded),
    CategoryData('Anime', Icons.animation_rounded),
    CategoryData('TV en vivo', Icons.tv_rounded),
    CategoryData('Deportes', Icons.sports_soccer_rounded),
    CategoryData('Música', Icons.music_note_rounded),
    CategoryData('Videos', Icons.video_library_rounded),
    CategoryData('Documentales', Icons.public_rounded),
    CategoryData('Educación', Icons.school_rounded),
  ];

  void openMovies(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const MoviesPage()));
  }

  @override
  Widget build(BuildContext context) {
    final featured = movies[0];
    final trending = movies.take(5).toList();
    final adventures = movies.where((m) => m.category == 'Aventura').toList();
    final sciFi = movies.where((m) => m.category == 'Ciencia ficción').toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
        children: [
          Row(
            children: [
              const NexoraLogo(size: 39),
              const SizedBox(width: 9),
              const Text('NEXORA', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 2.4, shadows: [Shadow(color: azul, blurRadius: 12)])),
              const Spacer(),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(FirebaseAuth.instance.currentUser?.uid ?? 'none')
                    .collection('notifications')
                    .where('read', isEqualTo: false)
                    .snapshots(),
                builder: (context, snapshot) {
                  final count = snapshot.data?.docs.length ?? 0;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        tooltip: 'Notificaciones',
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const NotificationsPage()),
                        ),
                        icon: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 26),
                      ),
                      if (count > 0)
                        Positioned(
                          right: 7,
                          top: 6,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(color: Color(0xFFFF4D78), shape: BoxShape.circle),
                            constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                            child: Text(count > 9 ? '9+' : '$count', textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900)),
                          ),
                        ),
                    ],
                  );
                },
              ),
              IconButton(
                tooltip: 'Buscar contenido',
                onPressed: () => openMovies(context),
                icon: const Icon(Icons.search_rounded, color: Colors.white, size: 27),
              ),
              IconButton(
                tooltip: 'Mi perfil',
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePage())),
                icon: const Icon(Icons.account_circle_rounded, color: azul, size: 28),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Text('HOLA, BIENVENIDO', style: TextStyle(color: azul, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: const Color(0xFF14243F), borderRadius: BorderRadius.circular(20), border: Border.all(color: azul.withOpacity(0.25))),
                child: const Row(children: [Icon(Icons.circle, color: Color(0xFF39E6A5), size: 7), SizedBox(width: 6), Text('TU UNIVERSO', style: TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1))]),
              ),
            ],
          ),
          const SizedBox(height: 9),
          const Text('¿QUÉ VAMOS A VER HOY?', style: TextStyle(fontSize: 25, height: 1.08, fontWeight: FontWeight.w900, letterSpacing: 0.2)),
          const SizedBox(height: 7),
          const Text('Encuentra tu próxima historia favorita.', style: TextStyle(color: Color(0xFF9BAAC8), fontSize: 12)),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(23),
            child: Container(
              height: 285,
              decoration: BoxDecoration(border: Border.all(color: azul.withOpacity(0.38)), borderRadius: BorderRadius.circular(23), boxShadow: [BoxShadow(color: azul.withOpacity(0.12), blurRadius: 24)]),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(featured.image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF183C70), Color(0xFF321B59), fondo])), child: Center(child: Icon(Icons.movie_filter_rounded, color: azul, size: 76)))),
                  const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x11000000), Color(0xDD050817), Color(0xFF050817)]))),
                  Positioned(left: 17, right: 17, bottom: 17, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: azul.withOpacity(0.18), borderRadius: BorderRadius.circular(20), border: Border.all(color: azul.withOpacity(0.8))), child: const Text('NEXORA  ·  DESTACADO', style: TextStyle(color: azul, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.2))),
                    const SizedBox(height: 10),
                    Text(featured.title.toUpperCase(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 25, height: 1.05, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black, blurRadius: 12)])),
                    const SizedBox(height: 6),
                    Text(featured.category + '  ·  ' + featured.duration, style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 13),
                    Row(children: [
                      ElevatedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MovieDetailPage(movie: featured))), icon: const Icon(Icons.play_arrow_rounded, size: 20), label: const Text('VER AHORA', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.7)), style: ElevatedButton.styleFrom(backgroundColor: azul, foregroundColor: fondo, padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
                      const SizedBox(width: 9),
                      OutlinedButton.icon(onPressed: () => openMovies(context), icon: const Icon(Icons.explore_rounded, size: 17), label: const Text('EXPLORAR', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)), style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: BorderSide(color: Colors.white.withOpacity(0.45)), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
                    ]),
                  ])),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseAuth.instance.currentUser == null
                ? null
                : FirebaseFirestore.instance
                    .collection('users')
                    .doc(FirebaseAuth.instance.currentUser!.uid)
                    .collection('watch_history')
                    .orderBy('watchedAt', descending: true)
                    .limit(8)
                    .snapshots(),
            builder: (context, snapshot) {
              final recent = snapshot.data?.docs ?? [];
              if (recent.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'CONTINÚA EN TU UNIVERSO',
                    subtitle: 'Tus últimos contenidos vistos',
                  ),
                  const SizedBox(height: 13),
                  SizedBox(
                    height: 154,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: recent.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final data = recent[index].data();
                        final title = data['title'] as String? ?? 'Contenido';
                        final type = data['type'] as String? ?? 'movie';
                        final image = data['image'] as String? ?? '';
                        final label = type == 'tv'
                            ? 'TV EN VIVO'
                            : type == 'series'
                                ? 'SERIE'
                                : type == 'anime'
                                    ? 'ANIME'
                                    : 'PELÍCULA';
                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const HistoryPage()),
                          ),
                          child: SizedBox(
                            width: 112,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: SizedBox(
                                      width: 112,
                                      child: image.isEmpty
                                          ? Container(
                                              color: panel,
                                              child: const Icon(Icons.play_circle_outline_rounded, color: azul, size: 34),
                                            )
                                          : CachedNetworkImage(
                                              imageUrl: image,
                                              fit: BoxFit.cover,
                                              errorWidget: (_, __, ___) => Container(
                                                color: panel,
                                                child: const Icon(Icons.play_circle_outline_rounded, color: azul, size: 34),
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                                Text(label, style: const TextStyle(color: azul, fontSize: 8, fontWeight: FontWeight.w800)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryPage())),
                      icon: const Icon(Icons.history_rounded, size: 16),
                      label: const Text('VER TODO EL HISTORIAL'),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              );
            },
          ),
          const SizedBox(height: 27),
          const SectionHeader(title: 'TENDENCIAS EN NEXORA', subtitle: 'Lo que no te puedes perder'),
          const SizedBox(height: 13),
          SizedBox(height: 205, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: trending.length, separatorBuilder: (_, __) => const SizedBox(width: 13), itemBuilder: (context, index) => MediaCard(media: trending[index]))),
          const SizedBox(height: 27),
          const SectionHeader(title: 'AVENTURAS PARA DESCUBRIR', subtitle: 'Historias que te llevan más lejos'),
          const SizedBox(height: 13),
          SizedBox(height: 205, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: adventures.length, separatorBuilder: (_, __) => const SizedBox(width: 13), itemBuilder: (context, index) => MediaCard(media: adventures[index]))),
          const SizedBox(height: 27),
          const SectionHeader(title: 'MÁS ALLÁ DEL UNIVERSO', subtitle: 'Explora ciencia ficción y mundos increíbles'),
          const SizedBox(height: 13),
          SizedBox(height: 205, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: sciFi.length, separatorBuilder: (_, __) => const SizedBox(width: 13), itemBuilder: (context, index) => MediaCard(media: sciFi[index]))),
          const SizedBox(height: 28),
          const SectionHeader(title: 'EXPLORA POR CATEGORÍA', subtitle: 'Elige lo que te apetece disfrutar'),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.55),
            itemBuilder: (context, index) {
              final item = categories[index];
              return InkWell(
                borderRadius: BorderRadius.circular(17),
                onTap: () {
                  if (item.name == 'Películas') {
                    openMovies(context);
                  } else if (item.name == 'Series') {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const SeriesPage()));
                  } else if (item.name == 'Anime') {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const AnimePage()));
                  } else if (item.name == 'TV en vivo') {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const LiveTvPage()));
                  } else if (item.name == 'Deportes') {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const SportsPage()));
                  } else {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => CategoryPage(title: item.name)));
                  }
                },
                child: Container(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(17), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF192C4B), Color(0xFF211A40)]), border: Border.all(color: azul.withOpacity(0.25))),
                  padding: const EdgeInsets.all(13),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Icon(item.icon, color: azul, size: 29), const SizedBox(height: 9), Text(item.name.toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11))]),
                ),
              );
            },
          ),
          const SizedBox(height: 25),
          Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), gradient: LinearGradient(colors: [azul.withOpacity(0.15), morado.withOpacity(0.15)]), border: Border.all(color: azul.withOpacity(0.25))), child: const Row(children: [Icon(Icons.auto_awesome, color: azul, size: 30), SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('EL UNIVERSO NEXORA', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)), SizedBox(height: 5), Text('Disfruta, explora y descubre nuevas experiencias.', style: TextStyle(color: Colors.white70, fontSize: 11))]))])),
        ],
      ),
    );
  }
}


// ANIME NEXORA - catálogo ampliado Kitsu: populares, tendencias, valorados y próximos.
class AnimeData {
  final int id;
  final String title;
  final String synopsis;
  final String image;
  final String score;
  final String episodes;
  final String year;
  final List<String> genres;
  const AnimeData({required this.id, required this.title, required this.synopsis, required this.image, required this.score, required this.episodes, required this.year, required this.genres});

  factory AnimeData.fromKitsu(Map<String, dynamic> item, Map<String, String> categoryNames) {
    final a = item['attributes'] is Map ? Map<String, dynamic>.from(item['attributes']) : <String, dynamic>{};
    final poster = a['posterImage'] is Map ? Map<String, dynamic>.from(a['posterImage']) : <String, dynamic>{};
    final rating = double.tryParse((a['averageRating'] ?? '').toString());
    final date = (a['startDate'] ?? '').toString();
    final rel = item['relationships'] is Map ? Map<String, dynamic>.from(item['relationships']) : <String, dynamic>{};
    final genreRel = rel['genres'] is Map ? Map<String, dynamic>.from(rel['genres']) : <String, dynamic>{};
    final genreData = genreRel['data'] is List ? genreRel['data'] as List : <dynamic>[];
    final names = genreData.whereType<Map>().map((x) => categoryNames[x['id']?.toString() ?? ''] ?? '').where((x) => x.isNotEmpty).toList();
    const genreMap = {'Action':'Acción','Adventure':'Aventura','Comedy':'Comedia','Drama':'Drama','Fantasy':'Fantasía','Romance':'Romance','Science Fiction':'Ciencia ficción','Horror':'Terror','Thriller':'Suspenso'};
    return AnimeData(
      id: int.tryParse(item['id']?.toString() ?? '') ?? 0,
      title: (a['canonicalTitle'] ?? a['titles']?['en'] ?? a['titles']?['en_jp'] ?? 'Anime sin título').toString(),
      synopsis: (a['synopsis'] ?? 'Sin sinopsis disponible.').toString(),
      image: (poster['large'] ?? poster['original'] ?? poster['medium'] ?? '').toString(),
      score: rating == null ? 'N/D' : (rating / 10).toStringAsFixed(1),
      episodes: (a['episodeCount'] ?? 'N/D').toString(),
      year: date.length >= 4 ? date.substring(0, 4) : 'Año N/D',
      genres: names.map((g) => genreMap[g] ?? g).toList(),
    );
  }
}

Future<List<AnimeData>> fetchNexoraAnime({String query = '', String catalog = 'Populares'}) async {
  final sort = catalog == 'Tendencias' || catalog == 'Próximos' ? '-startDate' : catalog == 'Mejor valorados' ? '-averageRating' : '-userCount';
  final params = <String, String>{
    if (query.trim().isNotEmpty) 'filter[text]': query.trim(),
    'page[limit]': '40',
    'sort': sort,
    'include': 'genres',
  };
  if (catalog == 'Próximos') params['filter[status]'] = 'upcoming';
  final uri = Uri.https('kitsu.io', '/api/edge/anime', params);
  final headers = {
    'Accept': 'application/vnd.api+json',
    'User-Agent': 'NEXORA-Android/1.0 (Flutter)',
  };
  var response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 25));
  // Respaldo: algunas respuestas de Kitsu fallan al solicitar relaciones incluidas.
  if (response.statusCode != 200) {
    final fallbackParams = <String, String>{
      if (query.trim().isNotEmpty) 'filter[text]': query.trim(),
      'page[limit]': '40',
      'sort': sort,
    };
    if (catalog == 'Próximos') fallbackParams['filter[status]'] = 'upcoming';
    final fallbackUri = Uri.https('kitsu.io', '/api/edge/anime', fallbackParams);
    response = await http.get(fallbackUri, headers: headers).timeout(const Duration(seconds: 25));
  }
  if (response.statusCode != 200) {
    throw Exception('Kitsu respondió ${response.statusCode}. Intenta de nuevo más tarde.');
  }
  final decoded = jsonDecode(response.body) as Map<String, dynamic>;
  final included = decoded['included'] is List ? decoded['included'] as List : <dynamic>[];
  final categoryNames = <String, String>{};
  for (final entry in included.whereType<Map>()) {
    if (entry['type'] == 'genres' || entry['type'] == 'categories') {
      final attrs = entry['attributes'] is Map ? entry['attributes'] as Map : {};
      categoryNames[entry['id']?.toString() ?? ''] = (attrs['title'] ?? '').toString();
    }
  }
  final data = decoded['data'] is List ? decoded['data'] as List : <dynamic>[];
  return data.whereType<Map>().map((e) => AnimeData.fromKitsu(Map<String, dynamic>.from(e), categoryNames)).toList();
}

class AnimePage extends StatefulWidget {
  const AnimePage({super.key});
  @override
  State<AnimePage> createState() => _AnimePageState();
}

class _AnimePageState extends State<AnimePage> {
  final TextEditingController _search = TextEditingController();
  List<AnimeData> _items = [];
  bool _loading = true;
  String? _error;
  String _genre = 'Todos';
  String _catalog = 'Populares';
  final List<String> _catalogs = const ['Populares', 'Tendencias', 'Mejor valorados', 'Próximos'];
  final List<String> _genres = const ['Todos', 'Acción', 'Aventura', 'Comedia', 'Drama', 'Fantasía', 'Romance', 'Ciencia ficción', 'Terror'];

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _search.dispose(); super.dispose(); }
  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final found = await fetchNexoraAnime(query: _search.text, catalog: _catalog);
      if (!mounted) return;
      setState(() { _items = found; _loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = 'No pudimos conectar con el catálogo de anime. Revisa tu conexión e intenta de nuevo. (${e.toString().replaceAll('Exception: ', '')})'; _loading = false; });
    }
  }

  void _details(AnimeData anime) {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: panel, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))), builder: (ctx) => SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (anime.image.isNotEmpty) ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.network(anime.image, height: 220, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox(height: 100, child: Icon(Icons.movie, size: 45)))),
      const SizedBox(height: 16), Text(anime.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      const SizedBox(height: 7), Text('${anime.year}  ·  ${anime.episodes} episodios  ·  ★ ${anime.score}', style: const TextStyle(color: azul, fontSize: 12)),
      const SizedBox(height: 8), Text(anime.genres.join(' · '), style: const TextStyle(color: Colors.white60, fontSize: 12)),
      const SizedBox(height: 15), const Text('SINOPSIS', style: TextStyle(color: azul, fontWeight: FontWeight.w900, letterSpacing: 1)),
      const SizedBox(height: 7), FutureBuilder<String>(future: translateNexoraText(anime.synopsis), builder: (_, snap) => Text(snap.data ?? 'Preparando sinopsis en español…', style: const TextStyle(height: 1.5, color: Colors.white70))),
      const SizedBox(height: 14),
      SizedBox(width: double.infinity, height: 46, child: OutlinedButton.icon(
        onPressed: () => saveNexoraFavorite(
          context: ctx, type: 'anime', id: anime.id.toString(),
          title: anime.title, category: anime.genres.join(' · '), year: anime.year,
          description: anime.synopsis, image: anime.image,
        ),
        icon: const Icon(Icons.bookmark_add_outlined),
        label: const Text('AGREGAR A MI LISTA'),
        style: OutlinedButton.styleFrom(foregroundColor: azul, side: const BorderSide(color: azul)),
      )),
      const SizedBox(height: 12),
      SizedBox(width: double.infinity, height: 48, child: ElevatedButton.icon(
        onPressed: () { Navigator.pop(ctx); Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlayerScreen(title: anime.title, type: 'anime', image: anime.image))); },
        icon: const Icon(Icons.play_arrow_rounded), label: const Text('BUSCAR SERVIDORES Y REPRODUCIR'),
        style: ElevatedButton.styleFrom(backgroundColor: azul, foregroundColor: fondo),
      )),
      const SizedBox(height: 10), const Text('El reproductor buscará las fuentes configuradas para este título en NEXORA.', style: TextStyle(color: Colors.white38, fontSize: 11)),
      const SizedBox(height: 12), SizedBox(width: double.infinity, child: OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('CERRAR'))),
    ]))));
  }

  @override
  Widget build(BuildContext context) {
    final visible = _genre == 'Todos'
        ? _items
        : _items.where((a) => a.genres.any(
            (g) => g.toLowerCase().contains(_genre.toLowerCase()),
          )).toList();

    Widget content;
    if (_loading) {
      content = const Center(child: CircularProgressIndicator(color: azul));
    } else if (_error != null) {
      content = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _load, child: const Text('REINTENTAR')),
          ],
        ),
      );
    } else if (visible.isEmpty) {
      content = const Center(
        child: Text('No encontramos anime en esta categoría.'),
      );
    } else {
      content = GridView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: visible.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: .60,
          crossAxisSpacing: 12,
          mainAxisSpacing: 14,
        ),
        itemBuilder: (context, index) {
          final anime = visible[index];
          return InkWell(
            onTap: () => _details(anime),
            borderRadius: BorderRadius.circular(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      width: double.infinity,
                      child: anime.image.isEmpty
                          ? Container(
                              color: panel,
                              child: const Icon(Icons.animation, size: 40, color: morado),
                            )
                          : Image.network(
                              anime.image,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stack) => Container(
                                color: panel,
                                child: const Icon(Icons.animation, size: 40, color: morado),
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  anime.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                ),
                Text(
                  '★ ${anime.score}  ·  ${anime.year}',
                  style: const TextStyle(color: azul, fontSize: 10),
                ),
              ],
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.animation_rounded, color: azul),
            SizedBox(width: 9),
            Text('ANIME NEXORA'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _load(),
                    decoration: InputDecoration(
                      hintText: 'Buscar anime…',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: panel,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(onPressed: _load, icon: const Icon(Icons.search)),
              ],
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _catalogs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, index) => ChoiceChip(
                label: Text(_catalogs[index]),
                selected: _catalog == _catalogs[index],
                onSelected: (_) { setState(() => _catalog = _catalogs[index]); _load(); },
                selectedColor: morado.withOpacity(.30),
              ),
            ),
          ),
          const SizedBox(height: 5),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _genres.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, index) => ChoiceChip(
                label: Text(_genres[index]),
                selected: _genre == _genres[index],
                onSelected: (_) => setState(() => _genre = _genres[index]),
                selectedColor: azul.withOpacity(.25),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: content),
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
              'CATÁLOGO ANIME · KITSU',
              style: TextStyle(color: Colors.white30, fontSize: 9),
            ),
          ),
        ],
      ),
    );
  }

}


// CATÁLOGO DE PELÍCULAS - TRAKT API
// Client ID público de la aplicación NEXORA (autenticación PKCE; no hay Client Secret).
const String traktClientId = 'ZADeKGYMPI9YP1IKaFnN1cJB236p3r6ESLOBD4YNvuc';

Future<List<MovieData>> loadTraktMovies({String query = '', String catalog = 'trending', int page = 1}) async {
  final headers = {
    'Content-Type': 'application/json',
    'trakt-api-version': '2',
    'trakt-api-key': traktClientId,
  };
  final safeCatalog = const {'trending', 'popular', 'anticipated', 'boxoffice'}.contains(catalog) ? catalog : 'trending';
  final endpoint = query.trim().isEmpty
      ? Uri.https('api.trakt.tv', '/movies/$safeCatalog', {'page': page.toString(), 'limit': '40', 'extended': 'full'})
      : Uri.https('api.trakt.tv', '/search/movie', {'query': query.trim(), 'page': page.toString(), 'limit': '40', 'extended': 'full'});
  final response = await http.get(endpoint, headers: headers).timeout(const Duration(seconds: 25));
  if (response.statusCode != 200) {
    throw Exception('Trakt respondió ${response.statusCode}.');
  }
  final decoded = jsonDecode(response.body);
  if (decoded is! List) return [];
  final entries = <Map<String, dynamic>>[];
  for (final item in decoded) {
    if (item is! Map) continue;
    final movie = item['movie'] is Map ? item['movie'] : item;
    if (movie is Map) entries.add(Map<String, dynamic>.from(movie));
  }

  // Las sinopsis se solicitan en español. Si no existe traducción, no mostramos inglés.
  final results = await Future.wait(entries.map((movie) async {
    final ids = movie['ids'] is Map ? Map<String, dynamic>.from(movie['ids']) : <String, dynamic>{};
    final traktId = ids['trakt'];
    String synopsis = 'Sin sinopsis disponible en español.';
    if (traktId != null) {
      try {
        final translationUri = Uri.https('api.trakt.tv', '/movies/$traktId/translations/es');
        final translationResponse = await http.get(translationUri, headers: headers).timeout(const Duration(seconds: 12));
        if (translationResponse.statusCode == 200) {
          final translations = jsonDecode(translationResponse.body);
          if (translations is List && translations.isNotEmpty && translations.first is Map) {
            final translated = (translations.first['overview'] ?? '').toString().trim();
            if (translated.isNotEmpty) synopsis = translated;
          }
        }
      } catch (_) {}
    }
    final images = movie['images'] is Map ? Map<String, dynamic>.from(movie['images']) : <String, dynamic>{};
    final posters = images['poster'];
    final poster = posters is List && posters.isNotEmpty ? posters.first.toString() : '';
    final imageUrl = poster.isEmpty ? '' : (poster.startsWith('http') ? poster : 'https://$poster');
    final runtime = movie['runtime'];
    final runtimeText = runtime is num && runtime > 0 ? '${runtime ~/ 60} h ${runtime % 60} min' : 'Duración no disponible';
    final genres = movie['genres'];
    const genreNames = <String, String>{
      'action': 'Acción', 'adventure': 'Aventura', 'animation': 'Animación',
      'comedy': 'Comedia', 'crime': 'Crimen', 'documentary': 'Documental',
      'drama': 'Drama', 'family': 'Familiar', 'fantasy': 'Fantasía',
      'history': 'Historia', 'horror': 'Terror', 'music': 'Música',
      'mystery': 'Misterio', 'romance': 'Romance', 'science-fiction': 'Ciencia ficción',
      'thriller': 'Suspenso', 'war': 'Bélica', 'western': 'Western',
    };
    final category = genres is List && genres.isNotEmpty
        ? genres.map((g) {
            final key = g.toString().toLowerCase();
            return genreNames[key] ?? key.replaceAll('-', ' ');
          }).join(' · ')
        : 'Película';
    return MovieData(
      title: (movie['title'] ?? 'Película sin título').toString(),
      category: category,
      year: (movie['year'] ?? 'Año no disponible').toString(),
      description: synopsis,
      duration: runtimeText,
      image: imageUrl,
    );
  }));
  return results;
}

// CATÁLOGO

class MoviesPage extends StatefulWidget {
  const MoviesPage({super.key});

  @override
  State<MoviesPage> createState() => _MoviesPageState();
}

class _MoviesPageState extends State<MoviesPage> {
  final searchController = TextEditingController();
  List<MovieData> archiveMovies = [];
  bool loading = true;
  String selectedGenre = 'Todas';
  String selectedCatalog = 'trending';
  String? loadError;
  int currentPage = 1;
  bool loadingMore = false;
  bool hasMoreMovies = true;
  String lastQuery = '';

  @override
  void initState() {
    super.initState();
    loadMovies();
  }

  Future<void> loadMovies({String query = ''}) async {
    if (mounted) {
      setState(() {
        loading = true;
        loadError = null;
        currentPage = 1;
        lastQuery = query;
        hasMoreMovies = true;
      });
    }
    try {
      final found = await loadTraktMovies(query: query, catalog: selectedCatalog, page: 1);
      if (!mounted) return;
      setState(() {
        archiveMovies = found;
        loading = false;
        hasMoreMovies = found.length >= 40;
        if (found.isEmpty) loadError = 'No encontramos películas. Prueba con otro título.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        loadError = 'No fue posible cargar el catálogo de Trakt. Revisa tu conexión e inténtalo de nuevo.';
      });
    }
  }

  Future<void> loadMoreMovies() async {
    if (loadingMore || loading || !hasMoreMovies) return;
    setState(() => loadingMore = true);
    final nextPage = currentPage + 1;
    try {
      final found = await loadTraktMovies(
        query: lastQuery, catalog: selectedCatalog, page: nextPage,
      );
      if (!mounted) return;
      final existing = archiveMovies
          .map((m) => '${m.title.toLowerCase()}|${m.year}')
          .toSet();
      final unique = <MovieData>[];
      for (final movie in found) {
        final key = '${movie.title.toLowerCase()}|${movie.year}';
        if (existing.add(key)) unique.add(movie);
      }
      setState(() {
        archiveMovies.addAll(unique);
        currentPage = nextPage;
        hasMoreMovies = found.length >= 40;
        loadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => loadingMore = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No pudimos cargar más películas. Inténtalo de nuevo.')),
      );
    }
  }

  List<MovieData> get filteredMovies {
    final query = searchController.text.toLowerCase().trim();
    return archiveMovies.where((movie) {
      final matchesText = movie.title.toLowerCase().contains(query) ||
          movie.description.toLowerCase().contains(query) ||
          movie.year.toLowerCase().contains(query);
      final matchesGenre = selectedGenre == 'Todas' ||
          movie.category.toLowerCase().contains(selectedGenre.toLowerCase());
      return matchesText && matchesGenre;
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = filteredMovies;
    final featured = results.isNotEmpty ? results.first : null;
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        backgroundColor: fondo,
        title: const Row(children: [
          Icon(Icons.movie_filter_rounded, color: azul, size: 23),
          SizedBox(width: 9),
          Text('CINE NEXORA', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.6)),
        ]),
        iconTheme: const IconThemeData(color: azul),
        actions: [IconButton(onPressed: loading ? null : loadMovies,
          icon: const Icon(Icons.refresh_rounded, color: azul), tooltip: 'Actualizar catálogo')],
      ),
      body: SafeArea(child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
        children: [
          const Text('PELÍCULAS PARA DESCUBRIR',
            style: TextStyle(fontSize: 22, height: 1.12, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          const Text('Descubre películas populares y tendencias del momento.',
            style: TextStyle(color: Color(0xFF9BAAC8), fontSize: 12)),
          const SizedBox(height: 16),
          TextField(
            controller: searchController,
            onSubmitted: (value) => loadMovies(query: value),
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Buscar película...', prefixIcon: const Icon(Icons.search, color: azul),
              suffixIcon: searchController.text.isEmpty ? null : IconButton(
                onPressed: () { searchController.clear(); setState(() {}); },
                icon: const Icon(Icons.close, color: Colors.white60)),
            ),
          ),
          const SizedBox(height: 12),
          const Text('EXPLORAR CATÁLOGO', style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                ('trending', 'Tendencias', Icons.local_fire_department_rounded),
                ('popular', 'Populares', Icons.star_rounded),
                ('anticipated', 'Próximos estrenos', Icons.upcoming_rounded),
                ('boxoffice', 'Taquilla', Icons.theater_comedy_rounded),
              ].map((item) {
                final selected = selectedCatalog == item.$1;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: Icon(item.$3, size: 15, color: selected ? fondo : azul),
                    label: Text(item.$2), selected: selected,
                    onSelected: (_) { setState(() { selectedCatalog = item.$1; selectedGenre = 'Todas'; }); loadMovies(); },
                    selectedColor: azul, backgroundColor: panel,
                    labelStyle: TextStyle(color: selected ? fondo : Colors.white70, fontSize: 10, fontWeight: FontWeight.w800),
                    side: BorderSide(color: selected ? azul : Colors.white12),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: movieGenres.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final genre = movieGenres[index];
                final selected = selectedGenre == genre;
                return ChoiceChip(
                  label: Text(genre),
                  selected: selected,
                  onSelected: (_) => setState(() => selectedGenre = genre),
                  selectedColor: azul,
                  backgroundColor: panel,
                  labelStyle: TextStyle(
                    color: selected ? fondo : Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                  side: BorderSide(color: selected ? azul : Colors.white12),
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          const Text('CATÁLOGO ACTUALIZADO · SINOPSIS EN ESPAÑOL',
            style: TextStyle(color: Colors.white38, fontSize: 9, letterSpacing: .5)),
          const SizedBox(height: 15),
          if (loading)
            const Padding(padding: EdgeInsets.symmetric(vertical: 65), child: Center(
              child: Column(children: [CircularProgressIndicator(color: azul), SizedBox(height: 14),
                Text('Cargando catálogo de películas...', style: TextStyle(color: Colors.white70))]))),
          if (!loading && loadError != null)
            Padding(padding: const EdgeInsets.symmetric(vertical: 35), child: Column(children: [
              const Icon(Icons.cloud_off_rounded, color: azul, size: 48),
              const SizedBox(height: 12), Text(loadError!, textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 15), ElevatedButton.icon(onPressed: loadMovies,
                icon: const Icon(Icons.refresh), label: const Text('REINTENTAR')),
            ])),
          if (!loading && loadError == null && featured != null) ...[
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => MovieDetailPage(movie: featured))),
              child: Container(height: 210, decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20), border: Border.all(color: azul.withOpacity(.4))),
                child: ClipRRect(borderRadius: BorderRadius.circular(20), child: Stack(fit: StackFit.expand, children: [
                  (featured.image.isEmpty ? Container(color: panel, child: const Icon(Icons.movie, color: azul, size: 55)) : CachedNetworkImage(imageUrl: featured.image, fit: BoxFit.cover, placeholder: (_, __) => Container(color: panel), errorWidget: (_, __, ___) => Container(color: panel, child: const Icon(Icons.movie, color: azul, size: 55)))),
                  const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xEE050817)]))),
                  Positioned(left: 15, right: 15, bottom: 15, child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('PELÍCULA DESTACADA', style: TextStyle(color: azul,
                        fontSize: 10, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 6), Text(featured.title, maxLines: 2,
                        overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
                      Text(featured.year, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                    ])),
                ]))),
            ),
            const SizedBox(height: 22),
            Row(children: [const Expanded(child: Text('PELÍCULAS DISPONIBLES',
              style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1, fontSize: 12))),
              Text('${results.length} títulos', style: const TextStyle(color: azul, fontSize: 11))]),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              itemCount: results.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 13, mainAxisSpacing: 18, childAspectRatio: .61),
              itemBuilder: (context, index) => MoviePoster(movie: results[index]),
            ),
            if (hasMoreMovies || loadingMore) ...[
              const SizedBox(height: 20),
              Center(
                child: OutlinedButton.icon(
                  onPressed: loadingMore ? null : loadMoreMovies,
                  icon: loadingMore
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: azul))
                      : const Icon(Icons.expand_more_rounded),
                  label: Text(loadingMore ? 'CARGANDO...' : 'VER MÁS PELÍCULAS'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: azul,
                    side: BorderSide(color: azul.withOpacity(.6)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
                  ),
                ),
              ),
            ],
          ],
          if (!loading && loadError == null && results.isEmpty)
            const Padding(padding: EdgeInsets.symmetric(vertical: 45), child: Text(
              'No hay resultados para esa búsqueda.', textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70))),
          const SizedBox(height: 18),
          const Text('NEXORA usa Trakt, pero no está respaldada ni certificada por Trakt. La disponibilidad y los derechos de reproducción dependen de cada película.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 10, height: 1.4)),
        ],
      )),
    );
  }
}

class MoviePoster extends StatelessWidget {
  final MovieData movie;

  const MoviePoster({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MovieDetailPage(movie: movie),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: azul.withOpacity(0.3)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    (movie.image.isEmpty ? Container(color: panel, child: const Icon(Icons.movie_outlined, color: azul, size: 45)) : CachedNetworkImage(
                      imageUrl: movie.image,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: panel),
                      errorWidget: (_, __, ___) {
                        return Container(
                          color: panel,
                          child: const Icon(
                            Icons.movie_outlined,
                            color: azul,
                            size: 45,
                          ),
                        );
                      },
                    )),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        height: 85,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              fondo.withOpacity(0.95),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Positioned(
                      right: 9,
                      top: 9,
                      child: Icon(
                        Icons.play_circle_fill,
                        color: Colors.white,
                        size: 29,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 9),
          Text(
            movie.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            '${movie.year} · ${movie.category}',
            style: const TextStyle(color: azul, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

// DETALLE DE PELÍCULA

class MovieDetailPage extends StatefulWidget {
  final MovieData movie;

  const MovieDetailPage({super.key, required this.movie});

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  bool saving = false;

  Future<void> toggleFavorite(bool currentlySaved) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inicia sesión para guardar favoritos.')),
      );
      return;
    }
    if (saving) return;

    setState(() => saving = true);
    final favoriteRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(widget.movie.title);

    try {
      if (currentlySaved) {
        await favoriteRef.delete();
      } else {
        await favoriteRef.set({
          'title': widget.movie.title,
          'category': widget.movie.category,
          'year': widget.movie.year,
          'description': widget.movie.description,
          'duration': widget.movie.duration,
          'image': widget.movie.image,
          'savedAt': FieldValue.serverTimestamp(),
        });
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              currentlySaved
                  ? 'Eliminada de tu lista.'
                  : 'Agregada a tu lista.',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo actualizar tu biblioteca.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void reproducirVideo() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerScreen(title: widget.movie.title, type: 'movie', image: widget.movie.image),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;

    return Scaffold(
      backgroundColor: fondo,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 330,
            pinned: true,
            backgroundColor: fondo,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  (movie.image.isEmpty ? Container(color: panel, child: const Icon(Icons.movie, color: azul, size: 70)) : CachedNetworkImage(
                    imageUrl: movie.image,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(color: panel),
                    errorWidget: (_, __, ___) {
                      return Container(
                        color: panel,
                        child: const Icon(
                          Icons.movie,
                          color: azul,
                          size: 70,
                        ),
                      );
                    },
                  )),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          fondo.withOpacity(0.4),
                          fondo,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 35),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: azul.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: azul.withOpacity(0.6)),
                    ),
                    child: Text(
                      movie.category.toUpperCase(),
                      style: const TextStyle(
                        color: azul,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    movie.title,
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded, color: azul, size: 15),
                      const SizedBox(width: 6),
                      Text(movie.year, style: const TextStyle(color: Colors.white70)),
                      const SizedBox(width: 13),
                      const Icon(
                        Icons.access_time_rounded,
                        color: azul,
                        size: 17,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        movie.duration,
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(width: 18),
                      const Icon(Icons.hd_rounded, color: azul, size: 21),
                      const SizedBox(width: 5),
                      const Text(
                        'Información del catálogo',
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'SINOPSIS',
                    style: TextStyle(
                      color: azul,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    movie.description,
                    style: const TextStyle(
                      color: Colors.white70,
                      height: 1.6,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: reproducirVideo,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text(
                        'BUSCAR SERVIDORES Y REPRODUCIR',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.3,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: azul,
                        foregroundColor: fondo,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 13),
                  Builder(
                    builder: (context) {
                      final user = FirebaseAuth.instance.currentUser;
                      if (user == null) {
                        return const SizedBox.shrink();
                      }
                      final favoriteRef = FirebaseFirestore.instance
                          .collection('users')
                          .doc(user.uid)
                          .collection('favorites')
                          .doc(movie.title);

                      return StreamBuilder<
                          DocumentSnapshot<Map<String, dynamic>>>(
                        stream: favoriteRef.snapshots(),
                        builder: (context, snapshot) {
                          final saved = snapshot.data?.exists ?? false;
                          final waiting =
                              snapshot.connectionState == ConnectionState.waiting;
                          return SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: OutlinedButton.icon(
                              onPressed: saving || waiting
                                  ? null
                                  : () => toggleFavorite(saved),
                              icon: saving || waiting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: azul,
                                      ),
                                    )
                                  : Icon(
                                      saved
                                          ? Icons.bookmark
                                          : Icons.bookmark_add_outlined,
                                    ),
                              label: Text(
                                saved
                                    ? 'AGREGADA A MI LISTA'
                                    : 'AGREGAR A MI LISTA',
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: azul,
                                side: const BorderSide(color: azul),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// REPRODUCTOR UNIVERSAL: busca fuentes registradas en Firestore.
// Colección: nexora_sources. Campos: active(bool), type(movie/series/anime/tv),
// title(string), url(string HLS .m3u8 o MP4), label(string opcional), priority(number opcional).
class PlayerScreen extends StatefulWidget {
  final String title;
  final String type;
  final String image;

  const PlayerScreen({
    super.key,
    required this.title,
    this.type = 'movie',
    this.image = '',
  });

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  VideoPlayerController? controller;
  WebViewController? webController;
  List<Map<String, dynamic>> sources = [];
  bool loadingSources = true;
  bool loadingVideo = false;
  bool hasError = false;
  bool initialized = false;
  bool usingWebView = false;
  String? selectedUrl;
  String? sourceError;
  final Set<String> _failedSourceUrls = <String>{};

  String _normalize(String value) => value
      .toLowerCase()
      .trim()
      .replaceAll(RegExp(r'[^a-z0-9áéíóúñ ]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ');

  // Compara títulos con pequeñas diferencias de escritura/idioma.
  // Ej.: Dune: Part Three = Duna: Parte Tres.
  Set<String> _titleKeys(String value) {
    final base = _normalize(value);
    final keys = <String>{base};
    var translated = base
        .replaceAll(RegExp(r'\bdune\b'), 'duna')
        .replaceAll(RegExp(r'\bpart\b'), 'parte')
        .replaceAll(RegExp(r'\bthree\b'), 'tres');
    keys.add(translated);
    keys.add(translated.replaceAll('  ', ' '));
    return keys.where((key) => key.isNotEmpty).toSet();
  }

  bool _sameMovieTitle(String first, String second) {
    return _titleKeys(first).intersection(_titleKeys(second)).isNotEmpty;
  }

  bool _isDirectVideo(Map<String, dynamic> source, String url) {
    final explicitMode = [
      source['mode'],
      source['format'],
      source['urlType'],
      source['typeUrl'],
    ].whereType<Object>().map((e) => e.toString().toLowerCase()).join(' ');
    if (source['direct'] == true ||
        explicitMode.contains('direct') ||
        explicitMode.contains('mp4') ||
        explicitMode.contains('m3u8') ||
        explicitMode.contains('hls')) {
      return true;
    }

    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    final path = uri.path.toLowerCase();
    return path.endsWith('.mp4') ||
        path.endsWith('.m3u8') ||
        path.endsWith('.webm') ||
        path.endsWith('.mov') ||
        path.endsWith('.m4v');
  }

  String _webPlaybackUrl(String rawUrl) {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null || uri.host != 'drive.google.com') return rawUrl;

    // Convierte enlaces compartidos de Drive a su reproductor de vista previa.
    String? fileId;
    final match = RegExp(r'/file/d/([^/]+)').firstMatch(uri.path);
    if (match != null) {
      fileId = match.group(1);
    } else {
      fileId = uri.queryParameters['id'];
    }
    if (fileId == null || fileId.isEmpty) return rawUrl;
    return Uri.https('drive.google.com', '/file/d/$fileId/preview').toString();
  }

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    saveNexoraHistory(
      title: widget.title,
      type: widget.type,
      image: widget.image,
    );
    _loadSources();
  }

  Future<void> _loadSources() async {
    if (mounted) {
      setState(() {
        loadingSources = true;
        sourceError = null;
        hasError = false;
      });
    }
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('nexora_sources')
          .where('active', isEqualTo: true)
          .get();
      final found = <Map<String, dynamic>>[];
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final sourceType = (data['type'] ?? '').toString().trim().toLowerCase();
        final wantedType = widget.type.trim().toLowerCase();
        if (sourceType != wantedType) continue;
        final names = <String>[
          (data['title'] ?? '').toString(),
          if (data['aliases'] is List)
            ...List<String>.from(
              data['aliases'].map((e) => e.toString()),
            ),
        ];
        if (!names.any((name) => _sameMovieTitle(name, widget.title))) continue;
        final rawUrl = (data['url'] ?? '').toString().trim();
        final uri = Uri.tryParse(rawUrl);
        if (uri == null ||
            !['http', 'https'].contains(uri.scheme) ||
            uri.host.isEmpty) {
          continue;
        }
        found.add({...data, 'url': rawUrl, 'id': doc.id});
      }
      found.sort(
        (a, b) => ((b['priority'] as num?)?.toInt() ?? 0)
            .compareTo((a['priority'] as num?)?.toInt() ?? 0),
      );
      if (!mounted) return;
      setState(() {
        sources = found;
        _failedSourceUrls.clear();
        loadingSources = false;
      });
      if (found.isNotEmpty) await _playSource(found.first);
    } on FirebaseException catch (e) {
      if (!mounted) return;
      final detail = (e.message ?? '').trim();
      setState(() {
        loadingSources = false;
        sourceError = 'Error de Firebase: ${e.code}' +
            (detail.isEmpty ? '' : '\n$detail');
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loadingSources = false;
        sourceError = 'Error al consultar Firestore: ${e.toString()}';
      });
    }
  }

  Future<void> _playSource(Map<String, dynamic> source) async {
    final url = (source['url'] ?? '').toString().trim();
    if (url.isEmpty) return;

    final direct = _isDirectVideo(source, url);
    _failedSourceUrls.remove(url);
    if (mounted) {
      setState(() {
        loadingVideo = true;
        initialized = false;
        hasError = false;
        selectedUrl = url;
        usingWebView = !direct;
        webController = null;
      });
    }

    final previous = controller;
    controller = null;
    await previous?.dispose();

    if (direct) {
      final next = VideoPlayerController.networkUrl(Uri.parse(url));
      controller = next;
      try {
        await next.initialize();
        if (!mounted || controller != next) {
          await next.dispose();
          return;
        }
        setState(() {
          initialized = true;
          loadingVideo = false;
        });
        await next.play();
      } catch (_) {
        if (!mounted || controller != next) return;
        await _playNextAvailableSource(url);
      }
      return;
    }

    try {
      final pageUrl = _webPlaybackUrl(url);
      final nextWeb = WebViewController();
      webController = nextWeb;
      await nextWeb.setJavaScriptMode(JavaScriptMode.unrestricted);
      await nextWeb.setBackgroundColor(Colors.black);
      await nextWeb.setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (!mounted || webController != nextWeb) return;
            setState(() {
              loadingVideo = true;
              hasError = false;
            });
          },
          onPageFinished: (pageUrl) {
            if (!mounted || webController != nextWeb) return;
            final page = pageUrl.toLowerCase();
            if (page.contains('accounts.google.com') ||
                page.contains('servicelogin') ||
                page.contains('signin')) {
              _playNextAvailableSource(url);
              return;
            }
            setState(() {
              initialized = true;
              loadingVideo = false;
              hasError = false;
            });
          },
          onWebResourceError: (error) {
            if (!mounted ||
                webController != nextWeb ||
                error.isForMainFrame != true) {
              return;
            }
            _playNextAvailableSource(url);
          },
        ),
      );
      await nextWeb.loadRequest(Uri.parse(pageUrl));
      if (!mounted || webController != nextWeb) return;
      // onPageFinished normally changes these values; this fallback avoids
      // leaving the screen in a loading state on pages with unusual callbacks.
      setState(() {
        loadingVideo = false;
        initialized = true;
      });
    } catch (_) {
      if (!mounted) return;
      await _playNextAvailableSource(url);
    }
  }

  Future<void> _playNextAvailableSource(String failedUrl) async {
    if (_failedSourceUrls.contains(failedUrl)) return;
    _failedSourceUrls.add(failedUrl);
    Map<String, dynamic>? next;
    for (final candidate in sources) {
      final candidateUrl = (candidate['url'] ?? '').toString();
      if (candidateUrl.isNotEmpty &&
          candidateUrl != failedUrl &&
          !_failedSourceUrls.contains(candidateUrl)) {
        next = candidate;
        break;
      }
    }
    if (next != null) {
      await _playSource(next);
      return;
    }
    if (!mounted) return;
    setState(() {
      hasError = true;
      initialized = false;
      loadingVideo = false;
    });
  }

  String formatTime(Duration duration) {
    final minutes =
        duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds =
        duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hours = duration.inHours;
    if (hours > 0) return '$hours:$minutes:$seconds';
    return '$minutes:$seconds';
  }

  void _tryAnotherSource() {
    if (sources.isEmpty) return;
    _failedSourceUrls.clear();
    final next = sources.firstWhere(
      (source) => source['url'] != selectedUrl,
      orElse: () => sources.first,
    );
    _playSource(next);
  }

  @override
  void dispose() {
    controller?.dispose();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = controller;
    final web = webController;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: isLandscape ? null : AppBar(
        backgroundColor: Colors.black,
        title: Text(widget.title, style: const TextStyle(fontSize: 16)),
        actions: [
          if (initialized && !usingWebView && current != null)
            IconButton(
              tooltip: 'Pantalla completa',
              icon: const Icon(Icons.fullscreen_rounded, color: azul),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => FullscreenPlayerView(
                    controller: current,
                    title: widget.title,
                    formatTime: formatTime,
                  ),
                ),
              ),
            ),
          if (initialized && usingWebView && web != null)
            IconButton(
              tooltip: 'Recargar página',
              icon: const Icon(Icons.refresh_rounded, color: azul),
              onPressed: () => web.reload(),
            ),
        ],
      ),
      body: SafeArea(
        top: !isLandscape,
        bottom: !isLandscape,
        child: loadingSources || loadingVideo
            ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: azul),
                    SizedBox(height: 14),
                    Text(
                      'BUSCANDO Y CONECTANDO SERVIDORES…',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
              )
            : sources.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(26),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.cloud_off_rounded,
                            color: azul,
                            size: 54,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            sourceError == null
                                ? 'TODAVÍA NO HAY SERVIDORES'
                                : 'NO SE PUDO CONSULTAR FIRESTORE',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            sourceError ??
                                'No hay una fuente registrada para “${widget.title}”.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white60,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: _loadSources,
                            icon: const Icon(Icons.refresh),
                            label: const Text('VOLVER A BUSCAR'),
                          ),
                        ],
                      ),
                    ),
                  )
                : hasError
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: azul,
                                size: 52,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'ESTE SERVIDOR NO RESPONDIÓ',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Comprueba que el enlace sea público y permita reproducir el vídeo.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.white60),
                              ),
                              const SizedBox(height: 14),
                              OutlinedButton.icon(
                                onPressed: () {
                                  final source = sources.firstWhere(
                                    (s) => s['url'] == selectedUrl,
                                    orElse: () => sources.first,
                                  );
                                  _playSource(source);
                                },
                                icon: const Icon(Icons.refresh),
                                label: const Text('REINTENTAR'),
                              ),
                              if (sources.length > 1)
                                TextButton.icon(
                                  onPressed: _tryAnotherSource,
                                  icon: const Icon(Icons.swap_horiz),
                                  label: const Text('PROBAR OTRO SERVIDOR'),
                                ),
                            ],
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          if (sources.length > 1 && !isLandscape)
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(14, 8, 14, 12),
                              child: DropdownButtonFormField<String>(
                                value: selectedUrl,
                                dropdownColor: panel,
                                decoration: const InputDecoration(
                                  labelText: 'SERVIDOR',
                                  border: OutlineInputBorder(),
                                ),
                                items: sources
                                    .map(
                                      (source) => DropdownMenuItem<String>(
                                        value: source['url'].toString(),
                                        child: Text(
                                          (source['label'] ??
                                                  'Servidor ${sources.indexOf(source) + 1}')
                                              .toString(),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (url) {
                                  if (url == null) return;
                                  final source = sources.firstWhere(
                                    (s) => s['url'] == url,
                                  );
                                  _playSource(source);
                                },
                              ),
                            ),
                          Expanded(
                            child: usingWebView && web != null
                                ? WebViewWidget(controller: web)
                                : current != null && initialized
                                    ? Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          AspectRatio(
                                            aspectRatio:
                                                current.value.aspectRatio,
                                            child: VideoPlayer(current),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                              18,
                                              15,
                                              18,
                                              5,
                                            ),
                                            child: VideoProgressIndicator(
                                              current,
                                              allowScrubbing: true,
                                              colors:
                                                  const VideoProgressColors(
                                                playedColor: azul,
                                                bufferedColor: Colors.white30,
                                                backgroundColor: Colors.white12,
                                              ),
                                            ),
                                          ),
                                          ValueListenableBuilder<
                                              VideoPlayerValue>(
                                            valueListenable: current,
                                            builder: (context, value, child) =>
                                                Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 18,
                                              ),
                                              child: Row(
                                                children: [
                                                  Text(
                                                    formatTime(value.position),
                                                    style: const TextStyle(
                                                      color: Colors.white70,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                  const Spacer(),
                                                  IconButton(
                                                    tooltip: value.volume > 0 ? 'Silenciar' : 'Activar sonido',
                                                    onPressed: () => current.setVolume(value.volume > 0 ? 0 : 1),
                                                    icon: Icon(value.volume > 0 ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: azul),
                                                  ),
                                                  IconButton(
                                                    onPressed: () async {
                                                      if (value.isPlaying) {
                                                        await current.pause();
                                                      } else {
                                                        if (value.isCompleted) {
                                                          await current.seekTo(Duration.zero);
                                                        }
                                                        await current.play();
                                                      }
                                                    },
                                                    icon: Icon(
                                                      value.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                                                      color: azul,
                                                      size: 55,
                                                    ),
                                                  ),
                                                  PopupMenuButton<double>(
                                                    tooltip: 'Velocidad',
                                                    initialValue: value.playbackSpeed,
                                                    onSelected: (speed) => current.setPlaybackSpeed(speed),
                                                    itemBuilder: (_) => const [
                                                      PopupMenuItem(value: .75, child: Text('0.75×')),
                                                      PopupMenuItem(value: 1, child: Text('Normal')),
                                                      PopupMenuItem(value: 1.25, child: Text('1.25×')),
                                                      PopupMenuItem(value: 1.5, child: Text('1.5×')),
                                                      PopupMenuItem(value: 2, child: Text('2×')),
                                                    ],
                                                    child: Padding(
                                                      padding: const EdgeInsets.all(10),
                                                      child: Text('${value.playbackSpeed}×', style: const TextStyle(color: azul, fontWeight: FontWeight.w800)),
                                                    ),
                                                  ),
                                                  const Spacer(),
                                                  Text(
                                                    formatTime(value.duration),
                                                    style: const TextStyle(
                                                      color: Colors.white70,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                    : const Center(
                                        child: Text(
                                          'No se pudo iniciar el reproductor.',
                                          style: TextStyle(
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ),
                          ),
                        ],
                      ),
      ),
    );
  }
}

class FullscreenPlayerView extends StatelessWidget {
  final VideoPlayerController controller;
  final String title;
  final String Function(Duration) formatTime;

  const FullscreenPlayerView({
    super.key,
    required this.controller,
    required this.title,
    required this.formatTime,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(title, style: const TextStyle(fontSize: 14)),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AspectRatio(
              aspectRatio: controller.value.aspectRatio,
              child: VideoPlayer(controller),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 4),
              child: VideoProgressIndicator(
                controller,
                allowScrubbing: true,
                colors: const VideoProgressColors(
                  playedColor: azul,
                  bufferedColor: Colors.white30,
                  backgroundColor: Colors.white12,
                ),
              ),
            ),
            ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: controller,
              builder: (context, value, child) => Row(
                children: [
                  const SizedBox(width: 18),
                  Text(formatTime(value.position),
                      style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  IconButton(
                    tooltip: value.volume > 0 ? 'Silenciar' : 'Activar sonido',
                    onPressed: () => controller.setVolume(value.volume > 0 ? 0 : 1),
                    icon: Icon(value.volume > 0 ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: azul),
                  ),
                  const Spacer(),
                  IconButton(
                    iconSize: 52,
                    color: azul,
                    onPressed: () async {
                      if (value.isPlaying) {
                        await controller.pause();
                      } else {
                        if (value.isCompleted) await controller.seekTo(Duration.zero);
                        await controller.play();
                      }
                    },
                    icon: Icon(value.isPlaying
                        ? Icons.pause_circle_filled_rounded
                        : Icons.play_circle_fill_rounded),
                  ),
                  const Spacer(),
                  PopupMenuButton<double>(
                    tooltip: 'Velocidad',
                    initialValue: value.playbackSpeed,
                    onSelected: (speed) => controller.setPlaybackSpeed(speed),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: .75, child: Text('0.75×')),
                      PopupMenuItem(value: 1, child: Text('Normal')),
                      PopupMenuItem(value: 1.25, child: Text('1.25×')),
                      PopupMenuItem(value: 1.5, child: Text('1.5×')),
                      PopupMenuItem(value: 2, child: Text('2×')),
                    ],
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text('${value.playbackSpeed}×', style: const TextStyle(color: azul, fontWeight: FontWeight.w800)),
                    ),
                  ),
                  Text(formatTime(value.duration),
                      style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(width: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// COMPONENTES GENERALES

class SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const SectionHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 3,
          height: 37,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [azul, morado]),
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 1)),
              const SizedBox(height: 5),
              Text(subtitle, style: const TextStyle(color: Color(0xFF8E9BB7), fontSize: 11)),
            ],
          ),
        ),
      ],
    );
  }
}

class MediaCard extends StatelessWidget {
  final MovieData media;

  const MediaCard({super.key, required this.media});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MovieDetailPage(movie: media),
          ),
        );
      },
      child: SizedBox(
        width: 132,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: azul.withOpacity(0.25)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: media.image,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: panel),
                        errorWidget: (_, __, ___) {
                          return Container(
                            color: panel,
                            child: const Icon(
                              Icons.movie_creation_outlined,
                              color: azul,
                              size: 45,
                            ),
                          );
                        },
                      ),
                      const Positioned(
                        right: 8,
                        top: 8,
                        child: Icon(
                          Icons.play_circle_fill,
                          color: Colors.white,
                          size: 27,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              media.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
            ),
            const SizedBox(height: 3),
            Text(
              media.category,
              style: const TextStyle(
                color: Color(0xFF8E9BB7),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// CENTRO DEPORTIVO NEXORA

class SportsPage extends StatefulWidget {
  const SportsPage({super.key});

  @override
  State<SportsPage> createState() => _SportsPageState();
}

class _SportsPageState extends State<SportsPage> {
  String selectedSport = 'Todos';
  bool loadingNews = true;
  String? newsError;
  List<Map<String, String>> news = [];
  bool loadingScores = true;
  String? scoresError;
  List<Map<String, String>> sportsScores = [];
  String selectedScoreSport = 'Todos';

  static const List<Map<String, dynamic>> sports = [
    {'name': 'Fútbol', 'icon': Icons.sports_soccer_rounded, 'color': Color(0xFF43D9A3), 'desc': 'El deporte rey'},
    {'name': 'Baloncesto', 'icon': Icons.sports_basketball_rounded, 'color': Color(0xFFFFA64D), 'desc': 'Cada segundo cuenta'},
    {'name': 'Tenis', 'icon': Icons.sports_tennis_rounded, 'color': Color(0xFFD6E85B), 'desc': 'Precisión y velocidad'},
    {'name': 'Béisbol', 'icon': Icons.sports_baseball_rounded, 'color': Color(0xFF8BC7FF), 'desc': 'Cada entrada cuenta'},
    {'name': 'Hockey', 'icon': Icons.sports_hockey_rounded, 'color': Color(0xFF73D8E8), 'desc': 'Velocidad sobre hielo'},
    {'name': 'Fútbol americano', 'icon': Icons.sports_football_rounded, 'color': Color(0xFFD9A16A), 'desc': 'Estrategia y potencia'},
    {'name': 'Fórmula 1', 'icon': Icons.sports_motorsports_rounded, 'color': Color(0xFFFF647C), 'desc': 'Velocidad al límite'},
    {'name': 'Ciclismo', 'icon': Icons.directions_bike_rounded, 'color': Color(0xFF55C9FF), 'desc': 'Rutas y resistencia'},
    {'name': 'Boxeo y MMA', 'icon': Icons.sports_mma_rounded, 'color': Color(0xFFB58CFF), 'desc': 'Fuerza y estrategia'},
  ];

  @override
  void initState() {
    super.initState();
    _loadSportsNews();
    _loadAllSportsScores();
  }

  static const Map<String, Map<String, String>> scoreLeagues = {
    'Fútbol': {
      'Liga colombiana': 'soccer/col.1',
      'Premier League': 'soccer/eng.1',
      'LaLiga': 'soccer/esp.1',
      'Champions League': 'soccer/uefa.champions',
    },
    'Baloncesto': {'NBA': 'basketball/nba'},
    'Béisbol': {'MLB': 'baseball/mlb'},
    'Fútbol americano': {'NFL': 'football/nfl'},
    'Hockey': {'NHL': 'hockey/nhl'},
    'Tenis': {'ATP': 'tennis/atp', 'WTA': 'tennis/wta'},
  };

  Future<void> _loadAllSportsScores() async {
    if (mounted) setState(() { loadingScores = true; scoresError = null; });
    final results = <Map<String, String>>[];
    final selected = selectedScoreSport == 'Todos'
        ? scoreLeagues.entries.toList()
        : scoreLeagues.entries.where((e) => e.key == selectedScoreSport).toList();
    for (final sport in selected) {
      for (final league in sport.value.entries) {
        try {
          final uri = Uri.https('site.api.espn.com', '/apis/site/v2/sports/${league.value}/scoreboard');
          final response = await http.get(uri, headers: {'Accept': 'application/json'}).timeout(const Duration(seconds: 12));
          if (response.statusCode != 200) continue;
          final decoded = jsonDecode(utf8.decode(response.bodyBytes));
          if (decoded is! Map || decoded['events'] is! List) continue;
          for (final event in decoded['events']) {
            if (event is! Map) continue;
            final competitions = event['competitions'];
            if (competitions is! List || competitions.isEmpty || competitions.first is! Map) continue;
            final competition = competitions.first as Map;
            final competitors = competition['competitors'];
            final status = event['status'] is Map && event['status']['type'] is Map
                ? event['status']['type'] as Map : <dynamic, dynamic>{};
            final state = (status['state'] ?? '').toString();
            final detail = (status['shortDetail'] ?? status['detail'] ?? 'Programado').toString();
            String teamName(dynamic value) {
              if (value is! Map) return 'Participante';
              final team = value['team'];
              if (team is Map) return (team['displayName'] ?? team['name'] ?? team['shortDisplayName'] ?? 'Participante').toString();
              return (value['athlete'] is Map ? value['athlete']['displayName'] : value['displayName'] ?? 'Participante').toString();
            }
            String score(dynamic value) => value is Map ? (value['score'] ?? '').toString() : '';
            String home = 'Participante 1', away = 'Participante 2', homeScore = '', awayScore = '';
            if (competitors is List && competitors.length >= 2) {
              final first = competitors[0];
              final second = competitors[1];
              final h = competitors.cast<dynamic>().firstWhere((c) => c is Map && c['homeAway'] == 'home', orElse: () => first);
              final a = competitors.cast<dynamic>().firstWhere((c) => c is Map && c['homeAway'] == 'away', orElse: () => second);
              home = teamName(h); away = teamName(a); homeScore = score(h); awayScore = score(a);
            }
            results.add({
              'sport': sport.key, 'league': league.key, 'home': home, 'away': away,
              'homeScore': homeScore, 'awayScore': awayScore,
              'status': state == 'in' ? 'EN VIVO · $detail' : detail,
              'live': state == 'in' ? '1' : '0', 'date': (event['date'] ?? '').toString(),
            });
          }
        } catch (_) { continue; }
      }
    }
    results.sort((a, b) {
      final liveCompare = (a['live'] == '1' ? 0 : 1).compareTo(b['live'] == '1' ? 0 : 1);
      if (liveCompare != 0) return liveCompare;
      return (a['date'] ?? '').compareTo(b['date'] ?? '');
    });
    if (!mounted) return;
    setState(() {
      sportsScores = results.take(40).toList();
      loadingScores = false;
      scoresError = sportsScores.isEmpty ? 'No hay encuentros disponibles para esta selección en este momento.' : null;
    });
  }

  String _cleanXml(String value) => value
      .replaceAll('<![CDATA[', '').replaceAll(']]>', '')
      .replaceAll('&amp;', '&').replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'").replaceAll('&apos;', "'")
      .replaceAll('&lt;', '<').replaceAll('&gt;', '>').trim();

  Future<void> _loadSportsNews() async {
    if (mounted) setState(() { loadingNews = true; newsError = null; });
    try {
      final sportQuery = selectedSport == 'Todos' ? 'deportes Colombia' : '${selectedSport == 'Fórmula 1' ? 'Formula 1' : selectedSport} deporte';
      final feeds = <Map<String, String>>[
        {
          'url': Uri.https('news.google.com', '/rss/search', {
            'q': '$sportQuery cuando:7d', 'hl': 'es-419', 'gl': 'CO', 'ceid': 'CO:es-419',
          }).toString(),
          'source': 'Noticias deportivas',
        },
        {
          'url': 'https://www.eltiempo.com/rss/deportes.xml',
          'source': 'El Tiempo',
        },
        {
          'url': 'https://www.lafm.com.co/rss/deportes.xml',
          'source': 'La FM',
        },
        {
          'url': 'https://feeds.elpais.com/mrss-s/pages/ep/site/elpais.com/section/deportes/portada',
          'source': 'EL PAÍS',
        },
        {
          'url': 'https://feeds.bbci.co.uk/sport/rss.xml?edition=us',
          'source': 'BBC Sport',
        },
      ];
      List<Map<String, String>> result = [];
      for (final feed in feeds) {
        try {
          final response = await http.get(Uri.parse(feed['url']!), headers: {
            'User-Agent': 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36',
            'Accept': 'application/rss+xml, application/xml, text/xml, */*',
          }).timeout(const Duration(seconds: 15));
          if (response.statusCode != 200) continue;
          final xml = utf8.decode(response.bodyBytes, allowMalformed: true);
          final items = <RegExpMatch>[
            ...RegExp(r'<item\b[^>]*>(.*?)</item>', caseSensitive: false, dotAll: true).allMatches(xml),
            ...RegExp(r'<entry\b[^>]*>(.*?)</entry>', caseSensitive: false, dotAll: true).allMatches(xml),
          ];
          for (final item in items.take(15)) {
            final body = item.group(1) ?? '';
            String tag(String name) {
              final match = RegExp('<(?:[a-zA-Z0-9_]+:)?$name\\b[^>]*>(.*?)</(?:[a-zA-Z0-9_]+:)?$name>', caseSensitive: false, dotAll: true).firstMatch(body);
              return match == null ? '' : _cleanXml((match.group(1) ?? '').replaceAll(RegExp(r'<[^>]+>'), ''));
            }
            final title = tag('title');
            var link = tag('link');
            if (link.isEmpty) link = tag('guid');
            if (link.isEmpty) {
              final linkMatch = RegExp(r'<link[^>]+href=["\x27]([^"\x27]+)', caseSensitive: false).firstMatch(body);
              link = linkMatch?.group(1) ?? '';
            }
            final source = tag('source');
            final date = tag('pubDate').isNotEmpty ? tag('pubDate') : tag('updated');
            if (title.isNotEmpty && link.startsWith('http')) {
              result.add({'title': title, 'link': link, 'source': source.isEmpty ? feed['source']! : source, 'date': date});
            }
          }
          if (result.isNotEmpty) break;
        } catch (_) {
          continue;
        }
      }
      if (result.isEmpty) throw Exception('No hay fuentes disponibles.');
      if (mounted) setState(() { news = result.take(12).toList(); loadingNews = false; newsError = null; });
    } catch (_) {
      if (mounted) setState(() { loadingNews = false; newsError = 'Las fuentes deportivas no están disponibles ahora. Intenta actualizar más tarde.'; });
    }
  }

  Future<void> _openNews(String link) async {
    final uri = Uri.tryParse(link);
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final visibleSports = selectedSport == 'Todos'
        ? sports
        : sports.where((sport) => sport['name'] == selectedSport).toList();
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        backgroundColor: fondo,
        title: const Row(children: [
          Icon(Icons.emoji_events_rounded, color: Color(0xFFFFB454)),
          SizedBox(width: 9),
          Text('DEPORTES NEXORA', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.1)),
        ]),
        actions: [IconButton(onPressed: () { _loadSportsNews(); _loadAllSportsScores(); }, icon: const Icon(Icons.refresh_rounded), tooltip: 'Actualizar deportes')],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
          children: [
            Container(
              height: 190, padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF49301B), Color(0xFF282044), Color(0xFF111A30)]),
                border: Border.all(color: const Color(0xFFFFB454).withOpacity(0.35)),
                boxShadow: [BoxShadow(color: const Color(0xFFFFB454).withOpacity(0.10), blurRadius: 24, offset: const Offset(0, 8))],
              ),
              child: Stack(children: [
                const Positioned(right: -8, bottom: -22, child: Icon(Icons.emoji_events_rounded, size: 145, color: Color(0x22FFFFFF))),
                Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: const Color(0x22FFB454), borderRadius: BorderRadius.circular(20)), child: const Text('VIVE LA PASIÓN', style: TextStyle(color: Color(0xFFFFC477), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.2))),
                  const SizedBox(height: 13),
                  const Text('El deporte\nnos une.', style: TextStyle(fontSize: 29, height: 1.05, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 9),
                  const Text('Noticias deportivas recientes, en español.', style: TextStyle(color: Colors.white70, fontSize: 11)),
                ]),
              ]),
            ),
            const SizedBox(height: 22),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('MARCADORES Y RESULTADOS', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: .5)),
              TextButton.icon(onPressed: _loadAllSportsScores, icon: const Icon(Icons.refresh_rounded, size: 15), label: const Text('Actualizar', style: TextStyle(fontSize: 10))),
            ]),
            const SizedBox(height: 8),
            SizedBox(height: 38, child: ListView(scrollDirection: Axis.horizontal, children: ['Todos', ...scoreLeagues.keys].map((name) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(label: Text(name), selected: selectedScoreSport == name,
                onSelected: (_) { setState(() => selectedScoreSport = name); _loadAllSportsScores(); },
                selectedColor: azul.withOpacity(.22), backgroundColor: panel,
                labelStyle: TextStyle(color: selectedScoreSport == name ? azul : Colors.white70, fontSize: 10, fontWeight: FontWeight.w700),
                side: BorderSide(color: selectedScoreSport == name ? azul.withOpacity(.55) : Colors.white10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            )).toList())),
            const SizedBox(height: 10),
            if (loadingScores)
              const Padding(padding: EdgeInsets.all(18), child: Center(child: CircularProgressIndicator(color: azul)))
            else if (scoresError != null)
              Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(15)), child: Text(scoresError!, style: const TextStyle(color: Colors.white60, fontSize: 11)))
            else
              ...sportsScores.map((match) => Container(
                margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(15), border: Border.all(color: match['live'] == '1' ? const Color(0xFF43D9A3).withOpacity(.45) : Colors.white10)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Flexible(child: Text('${match['sport']} · ${match['league']}', overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54, fontSize: 9, fontWeight: FontWeight.w700))),
                    const SizedBox(width: 8),
                    Text(match['status']!, style: TextStyle(color: match['live'] == '1' ? const Color(0xFF43D9A3) : Colors.white54, fontSize: 9, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: Text(match['home']!, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
                    Text(match['homeScore']!.isEmpty ? '—' : match['homeScore']!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                    const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text(':', style: TextStyle(color: Colors.white38))),
                    Text(match['awayScore']!.isEmpty ? '—' : match['awayScore']!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                    Expanded(child: Text(match['away']!, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.end, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
                  ]),
                ]),
              )),
            const SizedBox(height: 6),
            const Text('Marcadores y programación sujetos a la disponibilidad de cada competición en ESPN.', style: TextStyle(color: Colors.white38, fontSize: 10, height: 1.4)),
            const SizedBox(height: 25),
            const Text('EXPLORA POR DISCIPLINA', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
            const SizedBox(height: 5),
            const Text('Elige un deporte para filtrar sus noticias.', style: TextStyle(color: Colors.white54, fontSize: 11)),
            const SizedBox(height: 14),
            SizedBox(height: 38, child: ListView(scrollDirection: Axis.horizontal, children: ['Todos', ...sports.map((sport) => sport['name'] as String)].map((name) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(label: Text(name), selected: selectedSport == name,
                onSelected: (_) { setState(() => selectedSport = name); _loadSportsNews(); },
                selectedColor: azul.withOpacity(0.22), backgroundColor: panel,
                labelStyle: TextStyle(color: selectedSport == name ? azul : Colors.white70, fontSize: 10, fontWeight: FontWeight.w700),
                side: BorderSide(color: selectedSport == name ? azul.withOpacity(0.55) : Colors.white10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            )).toList())),
            const SizedBox(height: 22),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('NOTICIAS DEPORTIVAS', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: .5)),
              const Text('Últimos 7 días', style: TextStyle(color: Colors.white38, fontSize: 10)),
            ]),
            const SizedBox(height: 12),
            if (loadingNews) const Padding(padding: EdgeInsets.all(28), child: Center(child: CircularProgressIndicator(color: azul)))
            else if (newsError != null) Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16)), child: Column(children: [
              const Icon(Icons.wifi_off_rounded, color: Colors.white54, size: 30), const SizedBox(height: 8),
              Text(newsError!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 11)),
              const SizedBox(height: 10), TextButton.icon(onPressed: _loadSportsNews, icon: const Icon(Icons.refresh), label: const Text('Reintentar')),
            ]))
            else ...news.map((item) => Padding(padding: const EdgeInsets.only(bottom: 10), child: InkWell(
              borderRadius: BorderRadius.circular(16), onTap: () => _openNews(item['link']!),
              child: Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: azul.withOpacity(.13))),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.article_rounded, color: azul, size: 23), const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item['title']!, style: const TextStyle(fontSize: 12, height: 1.35, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 7), Text(item['source']!, style: const TextStyle(color: Colors.white54, fontSize: 10)),
                  ])), const SizedBox(width: 6), const Icon(Icons.open_in_new_rounded, color: Colors.white38, size: 16),
                ])),
            ))),
            const SizedBox(height: 12),
            const Text('Las noticias se consultan desde Google Noticias. Al seleccionar un titular, se abre la publicación original.', style: TextStyle(color: Colors.white38, fontSize: 10, height: 1.4)),
          ],
        ),
      ),
    );
  }
}

// EXPLORAR

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final options = [
      _ExploreOption('Películas', 'Historias para cada momento', Icons.movie_creation_rounded, azul, true),
      _ExploreOption('Series', 'Descubre historias y temporadas', Icons.live_tv_rounded, morado, true, series: true),
      _ExploreOption('Anime', 'Explora mundos y aventuras', Icons.animation_rounded, const Color(0xFFFF76B7), true, anime: true),
      _ExploreOption('TV en vivo', 'Canales públicos en directo', Icons.tv_rounded, const Color(0xFF45D6C5), true, liveTv: true),
      _ExploreOption('Deportes', 'Explora el universo deportivo', Icons.sports_soccer_rounded, const Color(0xFFFFB454), true, sports: true),
      _ExploreOption('Documentales', 'Muy pronto: descubre el mundo', Icons.public_rounded, const Color(0xFF65D6A5), false),
      _ExploreOption('Música', 'Muy pronto: siente el ritmo', Icons.headphones_rounded, const Color(0xFFFF76B7), false),
      _ExploreOption('Educación', 'Muy pronto: aprende más', Icons.school_rounded, const Color(0xFF9EABFF), false),
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('DESCUBRE NEXORA', style: TextStyle(color: azul, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2)),
                    SizedBox(height: 7),
                    Text('Explorar', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: -0.7)),
                  ],
                ),
              ),
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(color: azul.withOpacity(0.10), borderRadius: BorderRadius.circular(15), border: Border.all(color: azul.withOpacity(0.25))),
                child: const Icon(Icons.travel_explore_rounded, color: azul, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Encuentra tu próximo contenido favorito.', style: TextStyle(color: Colors.white60, fontSize: 13)),
          const SizedBox(height: 23),
          Container(
            height: 178,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF17446A), Color(0xFF30205D), Color(0xFF111A30)]),
              border: Border.all(color: azul.withOpacity(0.32)),
              boxShadow: [BoxShadow(color: azul.withOpacity(0.10), blurRadius: 25, offset: const Offset(0, 9))],
            ),
            child: Stack(
              children: [
                const Positioned(right: -8, bottom: -18, child: Icon(Icons.auto_awesome, size: 125, color: Color(0x2239D8FF))),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: azul.withOpacity(0.15), borderRadius: BorderRadius.circular(20)), child: const Text('TU UNIVERSO DE ENTRETENIMIENTO', style: TextStyle(color: azul, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.7))),
                    const SizedBox(height: 12),
                    const Text('Hay algo nuevo\npor descubrir.', style: TextStyle(fontSize: 23, height: 1.12, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 9),
                    const Text('Explora categorías y encuentra lo que te gusta.', style: TextStyle(color: Colors.white70, fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 27),
          Row(
            children: [
              const Expanded(child: Text('Explora por categoría', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900))),
              Text('${options.length} categorías', style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 13),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: options.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.12),
            itemBuilder: (context, index) => _ExploreTile(option: options[index]),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
            decoration: BoxDecoration(color: const Color(0xFF121D32), borderRadius: BorderRadius.circular(17), border: Border.all(color: Colors.white.withOpacity(0.06))),
            child: const Row(
              children: [
                Icon(Icons.rocket_launch_rounded, color: azul, size: 21),
                SizedBox(width: 11),
                Expanded(child: Text('NEXORA está creciendo. Pronto llegarán más experiencias.', style: TextStyle(color: Colors.white60, fontSize: 11, height: 1.4))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreOption {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool available;
  final bool series;
  final bool liveTv;
  final bool anime;
  final bool sports;

  const _ExploreOption(this.title, this.subtitle, this.icon, this.color, this.available, {this.series = false, this.liveTv = false, this.anime = false, this.sports = false});
}

class _ExploreTile extends StatelessWidget {
  final _ExploreOption option;

  const _ExploreTile({required this.option});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(21),
      onTap: () {
        if (option.sports) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const SportsPage()));
        } else if (option.liveTv) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const LiveTvPage()));
        } else if (option.available && option.series) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const SeriesPage()));
        } else if (option.available && option.anime) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const AnimePage()));
        } else if (option.available) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const MoviesPage()));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${option.title}: próximamente en NEXORA.')));
        }
      },
      child: Ink(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(21),
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [option.color.withOpacity(0.15), const Color(0xFF17223A), const Color(0xFF10182B)]),
          border: Border.all(color: option.color.withOpacity(0.30)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(width: 43, height: 43, decoration: BoxDecoration(color: option.color.withOpacity(0.16), borderRadius: BorderRadius.circular(14)), child: Icon(option.icon, color: option.color, size: 23)),
                if (option.available)
                  const Icon(Icons.arrow_outward_rounded, color: azul, size: 18)
                else
                  Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4), decoration: BoxDecoration(color: Colors.white.withOpacity(0.07), borderRadius: BorderRadius.circular(10)), child: const Text('PRONTO', style: TextStyle(color: Colors.white54, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 0.5))),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(option.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
                const SizedBox(height: 5),
                Text(option.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54, fontSize: 10, height: 1.25)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// BIBLIOTECA

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  Future<void> _deleteFavorite(
    BuildContext context,
    DocumentReference<Map<String, dynamic>> reference,
  ) async {
    try {
      await reference.delete();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Eliminada de tu biblioteca.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo eliminar este favorito.')),
        );
      }
    }
  }

  Widget _emptyLibrary() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: azul.withOpacity(0.10),
                border: Border.all(color: azul.withOpacity(0.35)),
              ),
              child: const Icon(Icons.bookmark_add_outlined, color: azul, size: 48),
            ),
            const SizedBox(height: 22),
            const Text(
              'TU COLECCIÓN TE ESPERA',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: 1),
            ),
            const SizedBox(height: 10),
            const Text(
              'Guarda tus películas, series y animes favoritos para encontrarlos aquí cuando quieras.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60, height: 1.5, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const SimplePage(
        icon: Icons.bookmark,
        title: 'MI BIBLIOTECA',
        message: 'Inicia sesión para ver tus favoritos.',
      );
    }

    final favoritesStream = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .orderBy('savedAt', descending: true)
        .snapshots();

    return SafeArea(
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: favoritesStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: azul));
          }
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: Text(
                  'No se pudo cargar tu biblioteca. Inténtalo nuevamente.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            );
          }

          final documents = snapshot.data?.docs ?? [];
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: LinearGradient(
                        colors: [azul.withOpacity(0.22), morado.withOpacity(0.16), panel],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(color: azul.withOpacity(0.24)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: azul.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.bookmarks_rounded, color: azul, size: 29),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'MI BIBLIOTECA',
                                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '${documents.length} ${documents.length == 1 ? 'título guardado' : 'títulos guardados'}',
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Ver historial',
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryPage())),
                          icon: const Icon(Icons.history_rounded, color: azul, size: 27),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (documents.isEmpty)
                SliverFillRemaining(hasScrollBody: false, child: _emptyLibrary())
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final document = documents[index];
                        final data = document.data();
                        final savedTitle = data['title'] as String? ?? document.id;
                        final savedCategory = data['category'] as String? ?? '';
                        final savedYear = data['year'] as String? ?? '';
                        final savedImage = data['image'] as String? ?? '';
                        final savedType = data['type'] as String? ?? 'movie';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 13),
                          decoration: BoxDecoration(
                            color: panel,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: azul.withOpacity(0.16)),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () {
                              if (savedType == 'movie') {
                                final movie = MovieData(
                                  title: savedTitle, category: savedCategory, year: savedYear,
                                  description: data['description'] as String? ?? '',
                                  duration: data['duration'] as String? ?? '', image: savedImage,
                                );
                                Navigator.push(context, MaterialPageRoute(builder: (_) => MovieDetailPage(movie: movie)));
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('$savedTitle está guardado en tu biblioteca.')),
                                );
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(13),
                                    child: SizedBox(
                                      width: 88,
                                      height: 116,
                                      child: savedImage.isEmpty
                                          ? Container(color: fondo, child: Icon(savedType == 'anime' ? Icons.animation_rounded : savedType == 'series' ? Icons.live_tv_rounded : Icons.movie_rounded, color: azul, size: 35))
                                          : CachedNetworkImage(
                                              imageUrl: savedImage,
                                              fit: BoxFit.cover,
                                              placeholder: (_, __) => Container(color: fondo),
                                              errorWidget: (_, __, ___) => Container(
                                                color: fondo,
                                                child: Icon(savedType == 'anime' ? Icons.animation_rounded : savedType == 'series' ? Icons.live_tv_rounded : Icons.movie_rounded, color: azul, size: 35),
                                              ),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          savedTitle,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
                                        ),
                                        const SizedBox(height: 9),
                                        if (savedCategory.isNotEmpty || savedType != 'movie')
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                                            decoration: BoxDecoration(
                                              color: azul.withOpacity(0.12),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: Text('${savedType == 'anime' ? 'ANIME' : savedType == 'series' ? 'SERIE' : 'PELÍCULA'}${savedCategory.isNotEmpty ? ' · $savedCategory' : ''}', style: const TextStyle(color: azul, fontSize: 10, fontWeight: FontWeight.w700)),
                                          ),
                                        const SizedBox(height: 8),
                                        Text(
                                          savedYear.isEmpty ? 'Disponible en tu colección' : savedYear,
                                          style: const TextStyle(color: Colors.white54, fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Eliminar de favoritos',
                                    onPressed: () => _deleteFavorite(context, document.reference),
                                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.white60),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      childCount: documents.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// HISTORIAL Y CONTINUAR VIENDO
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SimplePage(icon: Icons.history, title: 'HISTORIAL', message: 'Inicia sesión para ver tu historial.');
    final stream = FirebaseFirestore.instance.collection('users').doc(user.uid)
        .collection('watch_history').orderBy('watchedAt', descending: true).snapshots();
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(title: const Text('HISTORIAL')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: azul));
          if (snapshot.hasError) return const Center(child: Text('No se pudo cargar el historial.', style: TextStyle(color: Colors.white70)));
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) return const Center(child: Text('Todavía no has reproducido contenido.', style: TextStyle(color: Colors.white60)));
          return ListView.builder(
            padding: const EdgeInsets.all(16), itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index]; final data = doc.data();
              final title = data['title'] as String? ?? 'Contenido';
              final type = data['type'] as String? ?? 'movie';
              final image = data['image'] as String? ?? '';
              return Container(
                margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(15), border: Border.all(color: azul.withOpacity(.15))),
                child: Row(children: [
                  ClipRRect(borderRadius: BorderRadius.circular(10), child: SizedBox(width: 58, height: 76, child: image.isEmpty ? Container(color: fondo, child: Icon(type == 'tv' ? Icons.live_tv : Icons.movie, color: azul)) : CachedNetworkImage(imageUrl: image, fit: BoxFit.cover, errorWidget: (_, __, ___) => Container(color: fondo, child: const Icon(Icons.movie, color: azul)))),),
                  const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)), const SizedBox(height: 5), Text(type == 'tv' ? 'CANAL DE TV' : type == 'series' ? 'SERIE' : type == 'anime' ? 'ANIME' : 'PELÍCULA', style: const TextStyle(color: azul, fontSize: 10, fontWeight: FontWeight.w800))])),
                  IconButton(tooltip: 'Quitar del historial', onPressed: () => doc.reference.delete(), icon: const Icon(Icons.delete_outline, color: Colors.white54)),
                ]),
              );
            },
          );
        },
      ),
    );
  }
}

// CENTRO DE NOTIFICACIONES

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  CollectionReference<Map<String, dynamic>> get _notifications {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid ?? 'none')
        .collection('notifications');
  }

  Future<void> _markAllRead(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) async {
    final batch = FirebaseFirestore.instance.batch();
    for (final doc in docs) {
      if (doc.data()['read'] != true) {
        batch.update(doc.reference, {'read': true});
      }
    }
    await batch.commit();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        title: const Text('NOTIFICACIONES'),
        actions: [
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _notifications.orderBy('createdAt', descending: true).snapshots(),
            builder: (context, snapshot) {
              final docs = snapshot.data?.docs ?? [];
              if (!docs.any((d) => d.data()['read'] != true)) return const SizedBox.shrink();
              return TextButton(
                onPressed: () => _markAllRead(docs),
                child: const Text('LEER TODO', style: TextStyle(color: azul, fontSize: 10, fontWeight: FontWeight.w900)),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _notifications.orderBy('createdAt', descending: true).limit(50).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('No se pudieron cargar las notificaciones.', style: TextStyle(color: Colors.white60)));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: azul));
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 86, height: 86, decoration: BoxDecoration(color: azul.withOpacity(0.10), shape: BoxShape.circle),
                    child: const Icon(Icons.notifications_off_outlined, color: azul, size: 42)),
                  const SizedBox(height: 18),
                  const Text('TODO AL DÍA', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  const SizedBox(height: 8),
                  const Text('Aquí aparecerán las novedades y avisos de NEXORA.', textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white54, height: 1.5)),
                ]),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();
              final title = (data['title'] ?? 'Novedad de NEXORA').toString();
              final message = (data['message'] ?? '').toString();
              final read = data['read'] == true;
              final createdAt = data['createdAt'];
              final date = createdAt is Timestamp ? createdAt.toDate() : null;
              return InkWell(
                borderRadius: BorderRadius.circular(17),
                onTap: () { if (!read) doc.reference.update({'read': true}); },
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: panel,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: read ? Colors.white.withOpacity(0.06) : azul.withOpacity(0.35)),
                  ),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(width: 40, height: 40, decoration: BoxDecoration(color: azul.withOpacity(0.10), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.campaign_rounded, color: azul)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                      if (message.isNotEmpty) ...[const SizedBox(height: 5), Text(message, style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4))],
                      if (date != null) ...[const SizedBox(height: 7), Text('${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}', style: const TextStyle(color: Colors.white38, fontSize: 10))],
                    ])),
                    if (!read) Container(width: 8, height: 8, margin: const EdgeInsets.only(top: 5), decoration: const BoxDecoration(color: azul, shape: BoxShape.circle)),
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// PANEL DE ADMINISTRACIÓN DE FUENTES NEXORA
class NexoraAdminSourcesPage extends StatefulWidget {
  const NexoraAdminSourcesPage({super.key});

  @override
  State<NexoraAdminSourcesPage> createState() => _NexoraAdminSourcesPageState();
}

class _NexoraAdminSourcesPageState extends State<NexoraAdminSourcesPage> {
  final _collection = FirebaseFirestore.instance.collection('nexora_sources');
  bool _saving = false;

  bool get _isAdmin => FirebaseAuth.instance.currentUser?.uid == nexoraAdminUid;

  Future<void> _showSourceDialog({DocumentSnapshot<Map<String, dynamic>>? existing}) async {
    final data = existing?.data() ?? <String, dynamic>{};
    final titleController = TextEditingController(text: (data['title'] ?? '').toString());
    final urlController = TextEditingController(text: (data['url'] ?? '').toString());
    final labelController = TextEditingController(text: (data['label'] ?? '').toString());
    final aliasesController = TextEditingController(text: data['aliases'] is List ? (data['aliases'] as List).join(', ') : '');
    var type = (data['type'] ?? 'movie').toString();
    var active = data['active'] is bool ? data['active'] as bool : true;
    var priority = (data['priority'] ?? 0).toString();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(builder: (context, refresh) => AlertDialog(
        backgroundColor: panel,
        title: Text(existing == null ? 'REGISTRAR SERVIDOR' : 'EDITAR SERVIDOR', style: const TextStyle(fontWeight: FontWeight.w900)),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<String>(value: type, decoration: const InputDecoration(labelText: 'Tipo de contenido'), items: const [
            DropdownMenuItem(value: 'movie', child: Text('Película')),
            DropdownMenuItem(value: 'series', child: Text('Serie / episodio')),
            DropdownMenuItem(value: 'anime', child: Text('Anime')),
            DropdownMenuItem(value: 'tv', child: Text('TV en vivo')),
          ], onChanged: (v) => refresh(() => type = v ?? 'movie')),
          const SizedBox(height: 10),
          TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Título exacto en NEXORA')),
          const SizedBox(height: 10),
          TextField(controller: urlController, keyboardType: TextInputType.url, decoration: const InputDecoration(labelText: 'URL directa del video (MP4 / M3U8)')),
          const SizedBox(height: 10),
          TextField(controller: labelController, decoration: const InputDecoration(labelText: 'Nombre del servidor (opcional)')),
          const SizedBox(height: 10),
          TextField(controller: aliasesController, decoration: const InputDecoration(labelText: 'Alias separados por coma (opcional)')),
          const SizedBox(height: 10),
          TextField(controller: TextEditingController(text: priority), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Prioridad (número)'), onChanged: (v) => priority = v),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Servidor activo'), value: active, onChanged: (v) => refresh(() => active = v)),
          const Text('Usa únicamente enlaces directos a contenido que tengas derecho a distribuir. No sirven enlaces a páginas web ni enlaces de póster.', style: TextStyle(color: Colors.white54, fontSize: 11)),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('CANCELAR')),
          ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('GUARDAR')),
        ],
      )),
    );
    if (result != true) return;
    final title = titleController.text.trim();
    final rawUrl = urlController.text.trim();
    final uri = Uri.tryParse(rawUrl);
    if (title.isEmpty || uri == null || !['http', 'https'].contains(uri.scheme) || uri.host.isEmpty) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Escribe un título y una URL directa HTTP o HTTPS válida.')));
      return;
    }
    if (!_isAdmin) return;
    setState(() => _saving = true);
    try {
      final aliases = aliasesController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      final payload = <String, dynamic>{
        'type': type,
        'title': title,
        'url': rawUrl,
        'label': labelController.text.trim().isEmpty ? 'Servidor NEXORA' : labelController.text.trim(),
        'aliases': aliases,
        'active': active,
        'priority': int.tryParse(priority) ?? 0,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (existing == null) {
        payload['createdAt'] = FieldValue.serverTimestamp();
        payload['createdBy'] = nexoraAdminUid;
        await _collection.add(payload);
      } else {
        await _collection.doc(existing.id).update(payload);
      }
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Servidor guardado correctamente.')));
    } on FirebaseException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Firebase: ${e.code}. Revisa las reglas de administración.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('No se pudo guardar: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteSource(String id) async {
    final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: panel,
      title: const Text('Eliminar servidor'),
      content: const Text('¿Quieres eliminar esta fuente de reproducción?'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('CANCELAR')), ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('ELIMINAR'))],
    ));
    if (confirm != true || !_isAdmin) return;
    try {
      await _collection.doc(id).delete();
    } on FirebaseException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('No se pudo eliminar: ${e.code}. Revisa las reglas de administración.')));
    }
  }

  Future<void> _toggleActive(DocumentSnapshot<Map<String, dynamic>> doc, bool value) async {
    if (!_isAdmin) return;
    try {
      await _collection.doc(doc.id).update({'active': value, 'updatedAt': FieldValue.serverTimestamp()});
    } on FirebaseException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('No se pudo actualizar: ${e.code}. Revisa las reglas de administración.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAdmin) return const Scaffold(backgroundColor: fondo, body: Center(child: Text('ACCESO NO AUTORIZADO')));
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(title: const Text('ADMINISTRACIÓN NEXORA')),
      floatingActionButton: FloatingActionButton.extended(onPressed: _saving ? null : () => _showSourceDialog(), backgroundColor: azul, foregroundColor: fondo, icon: const Icon(Icons.add), label: const Text('AGREGAR FUENTE')),
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), child: Container(width: double.infinity, padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: azul.withOpacity(.25))), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('GESTOR DE SERVIDORES', style: TextStyle(color: azul, fontWeight: FontWeight.w900, letterSpacing: 1)),
          SizedBox(height: 6),
          Text('Registra y administra enlaces directos para películas, series, anime y TV. Los títulos deben coincidir con los del catálogo.', style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4)),
        ]))),
        if (_saving) const LinearProgressIndicator(color: azul),
        Expanded(child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _collection.orderBy('updatedAt', descending: true).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('No se pudieron cargar las fuentes: ${snapshot.error}', textAlign: TextAlign.center)));
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: azul));
            final docs = snapshot.data!.docs;
            if (docs.isEmpty) return const Center(child: Text('Todavía no has registrado servidores.', style: TextStyle(color: Colors.white60)));
            return ListView.builder(padding: const EdgeInsets.fromLTRB(14, 4, 14, 90), itemCount: docs.length, itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();
              final active = data['active'] == true;
              final type = (data['type'] ?? 'movie').toString();
              final typeName = {'movie': 'PELÍCULA', 'series': 'SERIE', 'anime': 'ANIME', 'tv': 'TV'}[type] ?? type.toUpperCase();
              return Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(15), border: Border.all(color: active ? azul.withOpacity(.25) : Colors.white10)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Expanded(child: Text((data['title'] ?? 'Sin título').toString(), style: const TextStyle(fontWeight: FontWeight.w900))), Text(typeName, style: const TextStyle(color: azul, fontSize: 9, fontWeight: FontWeight.w900))]),
                const SizedBox(height: 5),
                Text((data['label'] ?? 'Servidor NEXORA').toString(), style: const TextStyle(color: Colors.white60, fontSize: 11)),
                const SizedBox(height: 4),
                Text((data['url'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white38, fontSize: 10)),
                Row(children: [Expanded(child: Row(children: [Switch(value: active, activeColor: azul, onChanged: (v) => _toggleActive(doc, v)), Text(active ? 'ACTIVO' : 'INACTIVO', style: TextStyle(color: active ? azul : Colors.white54, fontSize: 10, fontWeight: FontWeight.bold))])), IconButton(tooltip: 'Editar', onPressed: () => _showSourceDialog(existing: doc), icon: const Icon(Icons.edit_outlined, color: azul)), IconButton(tooltip: 'Eliminar', onPressed: () => _deleteSource(doc.id), icon: const Icon(Icons.delete_outline, color: Colors.redAccent))]),
              ]));
            });
          },
        )),
      ])),
    );
  }
}

// PERFIL

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> cerrarSesion(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: panel,
        title: const Text('Cerrar sesión'),
        content: const Text('¿Seguro que deseas salir de tu cuenta?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('CANCELAR', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(backgroundColor: morado, foregroundColor: Colors.white),
            child: const Text('SALIR'),
          ),
        ],
      ),
    );
    if (confirmar == true) await FirebaseAuth.instance.signOut();
  }

  Future<void> abrirZona18(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) return;
    final controller = TextEditingController();
    final password = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: panel,
        title: const Text('ACCESO +18'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Confirma la contraseña de tu cuenta NEXORA para verificar tu identidad.'),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              obscureText: true,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Contraseña de tu cuenta'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('CANCELAR')),
          ElevatedButton(onPressed: () => Navigator.pop(dialogContext, controller.text), child: const Text('VERIFICAR')),
        ],
      ),
    );
    if (password == null || password.isEmpty) return;
    try {
      final credential = EmailAuthProvider.credential(email: user.email!, password: password);
      await user.reauthenticateWithCredential(credential);
      if (!context.mounted) return;
      Navigator.push(context, MaterialPageRoute(builder: (_) => const Zona18Page()));
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;
      final mensaje = e.code == 'wrong-password' || e.code == 'invalid-credential'
          ? 'La contraseña no es correcta.'
          : 'No se pudo verificar tu cuenta. Inténtalo nuevamente.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje)));
    }
  }

  void mostrarInfo(BuildContext context, String titulo, String mensaje, IconData icono) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: panel,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: [Icon(icono, color: azul), const SizedBox(width: 10), Expanded(child: Text(titulo))],
        ),
        content: Text(mensaje, style: const TextStyle(color: Colors.white70, height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('ENTENDIDO', style: TextStyle(color: azul, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Widget opcionPerfil({
    required BuildContext context,
    required IconData icono,
    required String titulo,
    required String subtitulo,
    required VoidCallback accion,
  }) {
    return InkWell(
      onTap: accion,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: Colors.white.withOpacity(0.07)),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: azul.withOpacity(0.10),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icono, color: azul, size: 21),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(subtitulo, style: const TextStyle(color: Colors.white54, fontSize: 11)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white38),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? 'Usuario NEXORA';
    final initial = email.isNotEmpty ? email[0].toUpperCase() : 'N';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 25, 20, 30),
        children: [
          const Text('MI PERFIL', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: 1.3)),
          const SizedBox(height: 7),
          const Text('Administra tu cuenta y disfruta NEXORA.', style: TextStyle(color: Colors.white60, fontSize: 13)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(23),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF17385D), Color(0xFF271B4B), Color(0xFF111A30)],
              ),
              border: Border.all(color: azul.withOpacity(0.38)),
              boxShadow: [BoxShadow(color: azul.withOpacity(0.12), blurRadius: 26, spreadRadius: 1)],
            ),
            child: Column(
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(colors: [azul, morado]),
                    border: Border.all(color: Colors.white.withOpacity(0.65), width: 2),
                    boxShadow: [BoxShadow(color: azul.withOpacity(0.30), blurRadius: 24)],
                  ),
                  child: Center(child: Text(initial, style: const TextStyle(color: fondo, fontSize: 36, fontWeight: FontWeight.w900))),
                ),
                const SizedBox(height: 17),
                const Text('BIENVENIDO A NEXORA', style: TextStyle(color: azul, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.6)),
                const SizedBox(height: 9),
                Text(email, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.09), borderRadius: BorderRadius.circular(20)),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified_rounded, color: azul, size: 14),
                      SizedBox(width: 6),
                      Text('CUENTA ACTIVA', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.7)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const Text('TU CUENTA', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
          const SizedBox(height: 12),
          opcionPerfil(
            context: context,
            icono: Icons.shield_outlined,
            titulo: 'Seguridad y acceso',
            subtitulo: 'Tu sesión está protegida por Firebase',
            accion: () => mostrarInfo(context, 'Seguridad y acceso', 'NEXORA utiliza Firebase Authentication para gestionar el inicio de sesión. Recuerda mantener segura la contraseña de tu cuenta.', Icons.shield_outlined),
          ),
          opcionPerfil(
            context: context,
            icono: Icons.favorite_outline_rounded,
            titulo: 'Tus favoritos',
            subtitulo: 'Guarda y consulta tu contenido preferido',
            accion: () => mostrarInfo(context, 'Tus favoritos', 'Los contenidos que marques como favoritos se guardan en tu Biblioteca vinculada a tu cuenta.', Icons.favorite_outline_rounded),
          ),
          opcionPerfil(
            context: context,
            icono: Icons.lock_rounded,
            titulo: 'Zona +18',
            subtitulo: 'Acceso restringido con verificación de contraseña',
            accion: () => abrirZona18(context),
          ),
          if (user?.uid == nexoraAdminUid) ...[
            const SizedBox(height: 5),
            opcionPerfil(
              context: context,
              icono: Icons.admin_panel_settings_rounded,
              titulo: 'Administración NEXORA',
              subtitulo: 'Gestiona servidores de películas, series y anime',
              accion: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NexoraAdminSourcesPage())),
            ),
          ],
          const SizedBox(height: 13),
          const Text('ACERCA DE NEXORA', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
          const SizedBox(height: 12),
          opcionPerfil(
            context: context,
            icono: Icons.info_outline_rounded,
            titulo: 'Sobre la aplicación',
            subtitulo: 'Conoce un poco más de NEXORA',
            accion: () => mostrarInfo(context, 'NEXORA', 'Tu mundo, tu entretenimiento. Estamos construyendo un espacio para descubrir películas, series, deportes y mucho más. Gracias por acompañarnos.', Icons.auto_awesome_rounded),
          ),
          const SizedBox(height: 15),
          SizedBox(
            height: 53,
            child: ElevatedButton.icon(
              onPressed: () => cerrarSesion(context),
              icon: const Icon(Icons.logout_rounded, size: 19),
              label: const Text('CERRAR SESIÓN', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0.8)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF291A43),
                foregroundColor: Colors.white,
                side: BorderSide(color: morado.withOpacity(0.55)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
          const SizedBox(height: 23),
          const Center(child: Text('NEXORA  •  TU MUNDO, TU ENTRETENIMIENTO', style: TextStyle(color: Colors.white30, fontSize: 9, letterSpacing: 0.8))),
        ],
      ),
    );
  }
}

// TELEVISIÓN EN VIVO INTERNACIONAL
// Catálogo público IPTV-org: se cargan canales con URL directa y se intenta
// reproducir dentro de NEXORA. La disponibilidad depende de cada emisor.
class LiveStreamSource {
  final String url;
  final Map<String, String> headers;

  const LiveStreamSource({required this.url, this.headers = const {}});
}

class LiveChannel {
  final String id;
  final String number;
  final String logoText;
  final String category;
  final String country;
  final String name;
  final String description;
  final String streamUrl;
  final String officialUrl;
  final String logoUrl;
  final IconData icon;
  final bool openExternal;
  final Map<String, String> headers;
  final List<LiveStreamSource> streamSources;

  bool get hasStream =>
      streamSources.isNotEmpty || streamUrl.trim().isNotEmpty;

  const LiveChannel({
    required this.id,
    required this.number,
    required this.logoText,
    required this.category,
    this.country = 'Colombia',
    required this.name,
    required this.description,
    required this.streamUrl,
    required this.officialUrl,
    this.logoUrl = '',
    required this.icon,
    this.openExternal = false,
    this.headers = const {},
    this.streamSources = const [],
  });
}

const List<LiveChannel> liveChannels = [
  // Canales prioritarios solicitados para NEXORA. Quedan visibles en Deportes
  // y abren el reproductor integrado; la fuente directa se configura aparte.
  LiveChannel(
    id: 'win_sports',
    number: '01',
    logoText: 'WIN',
    category: 'Deportes',
    country: 'Colombia',
    name: 'Win Sports',
    description: 'Fútbol y deportes colombianos.',
    streamUrl: '',
    officialUrl: '',
    icon: Icons.sports_soccer_rounded,
  ),
  LiveChannel(
    id: 'win_sports_plus',
    number: '02',
    logoText: 'WIN+',
    category: 'Deportes',
    country: 'Colombia',
    name: 'Win Sports+',
    description: 'Señal deportiva premium de Win Sports.',
    streamUrl: '',
    officialUrl: '',
    icon: Icons.sports_soccer_rounded,
  ),
  LiveChannel(
    id: 'senal_colombia', number: '01', logoText: 'SC',
    category: 'Cultura', country: 'Colombia',
    name: 'Señal Colombia',
    description: 'Cultura, documentales y entretenimiento colombiano',
    streamUrl: 'https://streaming.rtvc.gov.co/TV_Senal_Colombia_live/smil:live.smil/playlist.m3u8',
    officialUrl: 'https://www.senalcolombia.tv/senal-en-vivo',
    icon: Icons.public_rounded,
  ),
  LiveChannel(
    id: 'canal_institucional', number: '02', logoText: 'CI',
    category: 'Institucional', country: 'Colombia',
    name: 'Canal Institucional',
    description: 'Información pública y contenidos institucionales',
    streamUrl: 'https://streaming.rtvc.gov.co/TV_CanalInstitucional_live/smil:live.smil/playlist.m3u8',
    officialUrl: 'https://www.rtvcplay.co/en-vivo/canal-institucional',
    icon: Icons.account_balance_rounded,
  ),
  LiveChannel(
    id: 'telepacifico', number: '03', logoText: 'TP',
    category: 'Entretenimiento', country: 'Colombia',
    name: 'Telepacífico',
    description: 'Noticias, cultura y entretenimiento del Pacífico colombiano',
    streamUrl: 'https://play.cdn.enetres.net/6E5C615AA5FF4123ACAF0DAB57B7B8DC021/022/playlist.m3u8',
    officialUrl: 'https://telepacifico.com/livetv',
    icon: Icons.waves_rounded,
  ),
];

class LiveTvPage extends StatefulWidget {
  const LiveTvPage({super.key});

  @override
  State<LiveTvPage> createState() => _LiveTvPageState();
}

class _LiveTvPageState extends State<LiveTvPage> {
  final TextEditingController _searchController = TextEditingController();
  List<LiveChannel> _channels = List<LiveChannel>.from(liveChannels);
  List<String> _countries = ['Todos'];
  String _selectedCountry = 'Todos';
  String _selectedCategory = 'Todos';
  bool _loadingGlobal = true;
  String? _loadError;

  static const String _channelsApi = 'https://iptv-org.github.io/api/channels.json';
  static const String _streamsApi = 'https://iptv-org.github.io/api/streams.json';
  static const String _countriesApi = 'https://iptv-org.github.io/api/countries.json';

  CollectionReference<Map<String, dynamic>>? get _favoritesReference {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(user.uid).collection('live_favorites');
  }

  @override
  void initState() {
    super.initState();
    _loadInternationalCatalog();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _countryName(String code, Map<String, String> countryNames) {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return 'Internacional';
    return countryNames[normalized] ?? normalized;
  }

  String _categoryName(dynamic raw) {
    final value = raw is List && raw.isNotEmpty ? raw.first.toString() : 'General';
    final key = value.toLowerCase();
    if (key.contains('news')) return 'Noticias';
    if (key.contains('sport')) return 'Deportes';
    if (key.contains('music')) return 'Música';
    if (key.contains('kids') || key.contains('child')) return 'Infantil';
    if (key.contains('education')) return 'Educación';
    if (key.contains('culture')) return 'Cultura';
    if (key.contains('entertainment')) return 'Entretenimiento';
    return value.isEmpty ? 'General' : value[0].toUpperCase() + value.substring(1);
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Noticias': return Icons.newspaper_rounded;
      case 'Deportes': return Icons.sports_soccer_rounded;
      case 'Música': return Icons.music_note_rounded;
      case 'Infantil': return Icons.child_care_rounded;
      case 'Educación': return Icons.school_rounded;
      case 'Cultura': return Icons.museum_rounded;
      default: return Icons.live_tv_rounded;
    }
  }

  Future<void> _loadInternationalCatalog() async {
    if (mounted) setState(() { _loadingGlobal = true; _loadError = null; });
    try {
      final responses = await Future.wait([
        http.get(Uri.parse(_channelsApi)).timeout(const Duration(seconds: 35)),
        http.get(Uri.parse(_streamsApi)).timeout(const Duration(seconds: 35)),
        http.get(Uri.parse(_countriesApi)).timeout(const Duration(seconds: 25)),
      ]);
      if (responses.any((r) => r.statusCode != 200)) {
        throw Exception('No se pudo consultar el catálogo internacional.');
      }

      final channelData = jsonDecode(responses[0].body);
      final streamData = jsonDecode(responses[1].body);
      final countryData = jsonDecode(responses[2].body);
      if (channelData is! List || streamData is! List) {
        throw Exception('El catálogo respondió con un formato inesperado.');
      }

      final countryNames = <String, String>{};
      if (countryData is List) {
        for (final item in countryData.whereType<Map>()) {
          final code = (item['code'] ?? '').toString().toUpperCase();
          final name = (item['name'] ?? '').toString();
          if (code.isNotEmpty && name.isNotEmpty) countryNames[code] = name;
        }
      }

      final channelById = <String, Map<String, dynamic>>{};
      for (final item in channelData.whereType<Map>()) {
        final map = Map<String, dynamic>.from(item);
        final id = (map['id'] ?? '').toString();
        if (id.isNotEmpty && map['is_nsfw'] != true) channelById[id] = map;
      }

      final built = <String, LiveChannel>{};
      var number = 1;
      for (final item in streamData.whereType<Map>()) {
        final stream = Map<String, dynamic>.from(item);
        final channelId = (stream['channel'] ?? '').toString();
        final info = channelById[channelId];
        final url = (stream['url'] ?? '').toString().trim();
        if (info == null || !(url.startsWith('https://') || url.startsWith('http://'))) continue;
        final lowerUrl = url.toLowerCase();
        if (lowerUrl.contains('.mpd') || lowerUrl.contains('.m3u?') || lowerUrl.endsWith('.m3u')) continue;
        final rawCountry = (info['country'] ?? '').toString().split(';').first.trim();
        final country = _countryName(rawCountry, countryNames);
        final name = (info['name'] ?? channelId).toString().trim();
        if (name.isEmpty) continue;
        final category = _categoryName(info['categories']);
        final headers = <String, String>{};
        final referrer = (stream['http_referrer'] ?? stream['referrer'] ?? '').toString();
        final userAgent = (stream['user_agent'] ?? '').toString();
        if (referrer.isNotEmpty) headers['Referer'] = referrer;
        if (userAgent.isNotEmpty) headers['User-Agent'] = userAgent;
        final logo = (info['logo'] ?? '').toString();
        final initials = name.split(RegExp(r'\s+')).take(2).map((w) => w.isNotEmpty ? w[0] : '').join().toUpperCase();
        final source = LiveStreamSource(url: url, headers: headers);
        final existing = built[channelId];
        if (existing == null) {
          built[channelId] = LiveChannel(
            id: 'iptv_$channelId',
            number: (number++).toString().padLeft(3, '0'),
            logoText: initials.isEmpty ? 'TV' : initials,
            category: category,
            country: country,
            name: name,
            description: '$category · $country',
            streamUrl: url,
            officialUrl: (info['website'] ?? '').toString(),
            logoUrl: logo,
            icon: _categoryIcon(category),
            headers: headers,
            streamSources: [source],
          );
        } else if (!existing.streamSources.any((item) => item.url == url)) {
          built[channelId] = LiveChannel(
            id: existing.id,
            number: existing.number,
            logoText: existing.logoText,
            category: existing.category,
            country: existing.country,
            name: existing.name,
            description: existing.description,
            streamUrl: existing.streamUrl,
            officialUrl: existing.officialUrl,
            logoUrl: existing.logoUrl,
            icon: existing.icon,
            headers: existing.headers,
            streamSources: [...existing.streamSources, source],
          );
        }
      }

      final merged = <String, LiveChannel>{};
      for (final channel in liveChannels) {
        merged[channel.id] = channel;
      }
      for (final channel in built.values) {
        merged.putIfAbsent(channel.id, () => channel);
      }
      final countrySet = <String>{'Todos'};
      for (final channel in merged.values) {
        if (channel.country.isNotEmpty) countrySet.add(channel.country);
      }
      final sortedCountries = countrySet.toList()
        ..sort((a, b) => a == 'Todos' ? -1 : b == 'Todos' ? 1 : a.compareTo(b));

      if (!mounted) return;
      setState(() {
        _channels = merged.values.toList();
        _countries = sortedCountries;
        _loadingGlobal = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingGlobal = false;
        _loadError = 'No se pudo actualizar el catálogo mundial. Puedes reintentar.';
      });
    }
  }

  Future<void> _toggleFavorite(LiveChannel channel, Set<String> favoriteIds) async {
    final reference = _favoritesReference;
    if (reference == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Inicia sesión para guardar favoritos.')));
      return;
    }
    final favoriteRef = reference.doc(channel.id);
    try {
      if (favoriteIds.contains(channel.id)) {
        await favoriteRef.delete();
      } else {
        await favoriteRef.set({
          'channelId': channel.id,
          'name': channel.name,
          'number': channel.number,
          'category': channel.category,
          'country': channel.country,
          'savedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo actualizar tus canales favoritos.')),
      );
    }
  }

  void _openChannel(LiveChannel channel) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => LiveChannelPlayerPage(channel: channel)));
  }

  Widget _filterChip(String category) {
    final selected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(category),
        selected: selected,
        onSelected: (_) => setState(() => _selectedCategory = category),
        labelStyle: TextStyle(color: selected ? fondo : Colors.white70, fontSize: 11, fontWeight: FontWeight.w800),
        selectedColor: azul,
        backgroundColor: panel,
        side: BorderSide(color: selected ? azul : Colors.white12),
        showCheckmark: false,
      ),
    );
  }

  Widget _channelCard(LiveChannel channel, Set<String> favoriteIds) {
    final isFavorite = favoriteIds.contains(channel.id);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: azul.withOpacity(0.16)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _openChannel(channel),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
          child: Row(children: [
            Container(
              width: 58, height: 58,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                gradient: const LinearGradient(colors: [Color(0xFF164A70), Color(0xFF39215D)]),
                border: Border.all(color: azul.withOpacity(0.4)),
              ),
              alignment: Alignment.center,
              child: channel.logoUrl.trim().isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: CachedNetworkImage(
                        imageUrl: channel.logoUrl,
                        width: 58,
                        height: 58,
                        fit: BoxFit.contain,
                        placeholder: (_, __) => Center(child: Text(channel.logoText, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900))),
                        errorWidget: (_, __, ___) => Center(child: Text(channel.logoText, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900))),
                      ),
                    )
                  : Text(channel.logoText, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 11),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(channel.country.toUpperCase(), style: const TextStyle(color: azul, fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 1)),
              const SizedBox(height: 3),
              Text(channel.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text(channel.category, style: const TextStyle(color: Colors.white54, fontSize: 10)),
              const SizedBox(height: 5),
              Row(children: [
                Icon(Icons.circle,
                  color: channel.hasStream ? const Color(0xFFFF5C70) : Colors.amberAccent,
                  size: 7),
                const SizedBox(width: 5),
                Text(
                  channel.hasStream
                      ? 'SEÑAL REGISTRADA · TOCA PARA PROBAR'
                      : 'CANAL EN CATÁLOGO · FUENTE PENDIENTE',
                  style: TextStyle(
                    color: channel.hasStream ? const Color(0xFFFF8290) : Colors.amberAccent,
                    fontSize: 7,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ]),
            ])),
            IconButton(
              tooltip: isFavorite ? 'Quitar de favoritos' : 'Agregar a favoritos',
              onPressed: () => _toggleFavorite(channel, favoriteIds),
              icon: Icon(isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isFavorite ? const Color(0xFFFF5C87) : Colors.white54),
            ),
            const Icon(Icons.play_circle_fill_rounded, color: azul, size: 27),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favoritesReference = _favoritesReference;
    final categories = <String>{'Todos', 'Noticias', 'Deportes', 'Música', 'Entretenimiento', 'Cultura', 'Infantil', 'Educación', 'Institucional'};
    final favoritesStream = favoritesReference?.snapshots();

    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        title: const Row(children: [Icon(Icons.live_tv_rounded, color: azul), SizedBox(width: 9), Text('TV EN VIVO')]),
        actions: [
          IconButton(
            tooltip: 'Historial',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryPage()),
            ),
            icon: const Icon(Icons.history_rounded, color: azul),
          ),
          IconButton(tooltip: 'Actualizar canales', onPressed: _loadingGlobal ? null : _loadInternationalCatalog,
            icon: const Icon(Icons.refresh_rounded, color: azul)),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: favoritesStream,
        builder: (context, snapshot) {
          final favoriteIds = <String>{};
          for (final document in snapshot.data?.docs ?? []) {
            favoriteIds.add(document.id);
          }
          final query = _searchController.text.trim().toLowerCase();
          final visibleChannels = _channels.where((channel) {
            final countryMatches = _selectedCountry == 'Todos' || channel.country == _selectedCountry;
            final categoryMatches = _selectedCategory == 'Todos' ||
                (_selectedCategory == 'Favoritos' ? favoriteIds.contains(channel.id) : channel.category.toLowerCase() == _selectedCategory.toLowerCase());
            final searchMatches = query.isEmpty ||
                channel.name.toLowerCase().contains(query) ||
                channel.country.toLowerCase().contains(query) ||
                channel.category.toLowerCase().contains(query);
            return countryMatches && categoryMatches && searchMatches;
          }).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(21),
                  gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [Color(0xFF17446A), Color(0xFF30205D), panel]),
                  border: Border.all(color: azul.withOpacity(0.32)),
                ),
                child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [Icon(Icons.public_rounded, color: azul, size: 19), SizedBox(width: 8),
                    Text('TELEVISIÓN DE TODO EL MUNDO', style: TextStyle(color: azul, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1))]),
                  SizedBox(height: 10),
                  Text('Canales nacionales e internacionales en NEXORA.', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                  SizedBox(height: 6),
                  Text('Busca por nombre, país o categoría. Toca un canal para intentar reproducirlo aquí.',
                    style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.45)),
                ]),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Buscar canal, país o categoría',
                  prefixIcon: const Icon(Icons.search_rounded, color: azul),
                  suffixIcon: _searchController.text.isEmpty ? null : IconButton(
                    onPressed: () { _searchController.clear(); setState(() {}); },
                    icon: const Icon(Icons.close_rounded)),
                ),
              ),
              const SizedBox(height: 13),
              const Text('PAÍS', style: TextStyle(color: azul, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 13),
                decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white12)),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _countries.contains(_selectedCountry) ? _selectedCountry : 'Todos',
                    isExpanded: true,
                    dropdownColor: panel,
                    items: _countries.map((country) => DropdownMenuItem(value: country, child: Text(country, style: const TextStyle(fontSize: 12)))).toList(),
                    onChanged: (value) => setState(() => _selectedCountry = value ?? 'Todos'),
                  ),
                ),
              ),
              const SizedBox(height: 13),
              const Text('CATEGORÍAS', style: TextStyle(color: azul, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
              const SizedBox(height: 7),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  ...categories.map(_filterChip),
                  _filterChip('Favoritos'),
                ]),
              ),
              const SizedBox(height: 14),
              Row(children: [
                const Expanded(child: Text('CANALES', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1))),
                Text('${visibleChannels.length}', style: const TextStyle(color: azul, fontSize: 11, fontWeight: FontWeight.w900)),
              ]),
              const SizedBox(height: 10),
              if (_loadingGlobal)
                const Padding(padding: EdgeInsets.all(28), child: Column(children: [
                  CircularProgressIndicator(color: azul), SizedBox(height: 12),
                  Text('CARGANDO CANALES INTERNACIONALES...', textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60, fontSize: 9, fontWeight: FontWeight.w800)),
                ]))
              else if (_loadError != null && _channels.length <= liveChannels.length)
                Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16)),
                  child: Column(children: [
                    const Icon(Icons.cloud_off_rounded, color: Colors.amberAccent, size: 30),
                    const SizedBox(height: 8), Text(_loadError!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                    TextButton(onPressed: _loadInternationalCatalog, child: const Text('REINTENTAR')),
                  ]))
              else if (visibleChannels.isEmpty)
                Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16)),
                  child: const Column(children: [
                    Icon(Icons.search_off_rounded, color: azul, size: 34), SizedBox(height: 9),
                    Text('No encontramos canales con esos filtros.', textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ]))
              else
                ...visibleChannels.map((channel) => _channelCard(channel, favoriteIds)),
              const SizedBox(height: 8),
              const Text('El catálogo se actualiza desde una lista pública. La disponibilidad y reproducción dependen de cada emisora y pueden cambiar.',
                textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 9, height: 1.4)),
            ],
          );
        },
      ),
    );
  }
}

class LiveChannelPlayerPage extends StatefulWidget {
  final LiveChannel channel;
  const LiveChannelPlayerPage({super.key, required this.channel});
  @override
  State<LiveChannelPlayerPage> createState() => _LiveChannelPlayerPageState();
}

class _LiveChannelPlayerPageState extends State<LiveChannelPlayerPage> {
  VideoPlayerController? controller;
  bool loading = true;
  bool hasError = false;
  String playbackError = '';
  int attemptedSources = 0;

  @override
  void initState() {
    super.initState();
    _startStream();
  }

  Future<void> _startStream() async {
    if (!widget.channel.hasStream) {
      if (mounted) {
        setState(() {
          loading = false;
          hasError = true;
          attemptedSources = 0;
          playbackError = 'Este canal todavía no tiene una dirección de señal configurada.';
        });
      }
      return;
    }
    saveNexoraHistory(title: widget.channel.name, type: 'tv');
    final oldController = controller;
    controller = null;
    await oldController?.dispose();
    if (!mounted) return;
    setState(() {
      loading = true;
      hasError = false;
      playbackError = '';
      attemptedSources = 0;
    });

    final sources = widget.channel.streamSources.isNotEmpty
        ? widget.channel.streamSources
        : <LiveStreamSource>[
            LiveStreamSource(
              url: widget.channel.streamUrl,
              headers: widget.channel.headers,
            ),
          ];

    String lastFailure = 'No se pudo inicializar el reproductor.';
    for (final source in sources) {
      if (!mounted) return;
      attemptedSources++;
      VideoPlayerController? candidate;
      try {
        final uri = Uri.tryParse(source.url);
        if (uri == null ||
            (uri.scheme != 'https' && uri.scheme != 'http') ||
            uri.host.isEmpty) {
          lastFailure = 'La dirección de la señal no es una URL HTTP/HTTPS válida.';
          continue;
        }

        candidate = VideoPlayerController.networkUrl(
          uri,
          httpHeaders: source.headers,
        );
        controller = candidate;
        await candidate.initialize().timeout(const Duration(seconds: 25));
        if (!mounted || controller != candidate) {
          await candidate.dispose();
          return;
        }
        await candidate.setLooping(false);
        await candidate.play();
        if (mounted) {
          setState(() {
            loading = false;
            hasError = false;
            playbackError = '';
          });
        }
        return;
      } catch (error) {
        lastFailure = error is TimeoutException
            ? 'Tiempo de espera agotado al conectar con el servidor.'
            : error.toString();
        if (candidate != null) {
          if (controller == candidate) controller = null;
          await candidate.dispose();
        }
      }
    }

    if (!mounted) return;
    setState(() {
      loading = false;
      hasError = true;
      controller = null;
      playbackError = lastFailure;
    });
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentController = controller;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, title: Text(widget.channel.name, style: const TextStyle(fontSize: 15))),
      body: ListView(children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: Container(
            color: const Color(0xFF080D18),
            alignment: Alignment.center,
            child: loading
                ? const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    CircularProgressIndicator(color: azul), SizedBox(height: 12),
                    Text('CONECTANDO CON LA SEÑAL...', style: TextStyle(color: Colors.white70, fontSize: 9, letterSpacing: 1)),
                  ])
                : hasError || currentController == null
                    ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Icon(Icons.signal_wifi_connected_no_internet_4_rounded, color: Colors.white54, size: 42),
                        const SizedBox(height: 10),
                        Text(
                          widget.channel.hasStream
                              ? 'No fue posible reproducir esta señal.'
                              : 'El reproductor de ${widget.channel.name} está integrado, pero falta configurar una fuente de señal compatible.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 7),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            widget.channel.hasStream
                                ? 'Se intentaron $attemptedSources fuente(s). El canal puede estar fuera de servicio, restringido o usar un formato no compatible.'
                                : 'NEXORA todavía no tiene una fuente directa configurada para este canal.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white54, fontSize: 10, height: 1.4),
                          ),
                        ),
                        if (playbackError.isNotEmpty) ...[
                          const SizedBox(height: 9),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              'Diagnóstico: $playbackError',
                              textAlign: TextAlign.center,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.amberAccent, fontSize: 9, height: 1.35),
                            ),
                          ),
                        ],
                        const SizedBox(height: 5),
                        TextButton.icon(onPressed: _startStream, icon: const Icon(Icons.refresh_rounded), label: const Text('REINTENTAR')),
                      ])
                    : GestureDetector(
                        onTap: () {
                          if (currentController.value.isPlaying) {
                            currentController.pause();
                          } else {
                            currentController.play();
                          }
                          setState(() {});
                        },
                        child: Stack(alignment: Alignment.center, children: [
                          SizedBox.expand(child: FittedBox(fit: BoxFit.contain,
                            child: SizedBox(width: currentController.value.size.width,
                              height: currentController.value.size.height, child: VideoPlayer(currentController)))),
                          if (!currentController.value.isPlaying)
                            const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 58),
                        ]),
                      ),
          ),
        ),
        Padding(padding: const EdgeInsets.all(19), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.sensors_rounded, color: Color(0xFFFF5C70), size: 16),
            const SizedBox(width: 7),
            const Text('EN VIVO', style: TextStyle(color: Color(0xFFFF8290), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
            const Spacer(),
            IconButton(tooltip: 'Reintentar señal', onPressed: _startStream, icon: const Icon(Icons.refresh_rounded, color: azul)),
          ]),
          const SizedBox(height: 5),
          Text(widget.channel.name, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text('${widget.channel.country} · ${widget.channel.category}', style: const TextStyle(color: azul, fontSize: 10, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(widget.channel.description, style: const TextStyle(color: Colors.white60, fontSize: 11, height: 1.45)),
          const SizedBox(height: 14),
          const Text('Si la señal no carga, intenta nuevamente más tarde. No todos los emisores permiten reproducción desde aplicaciones externas.',
            style: TextStyle(color: Colors.white38, fontSize: 9, height: 1.5)),
        ])),
      ]),
    );
  }
}

// CATEGORÍAS

class CategoryPage extends StatelessWidget {
  final String title;

  const CategoryPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(backgroundColor: fondo, title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Text(
            'Próximamente encontrarás contenido de $title.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, color: Colors.white70),
          ),
        ),
      ),
    );
  }
}

class SimplePage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const SimplePage({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: azul, size: 65),
              const SizedBox(height: 20),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CategoryData {
  final String name;
  final IconData icon;

  const CategoryData(this.name, this.icon);
}

// FONDO ESTRELLADO

class StarPainter extends CustomPainter {
  const StarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(12);
    final paint = Paint();

    for (int i = 0; i < 150; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 1.6 + 0.3;

      paint.color = Colors.white.withOpacity(
        random.nextDouble() * 0.55 + 0.15,
      );

      canvas.drawCircle(Offset(x, y), radius, paint);
    }

    final linePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Colors.transparent, azul, morado, Colors.transparent],
      ).createShader(Rect.fromLTWH(0, size.height - 5, size.width, 5))
      ..strokeWidth = 2;

    canvas.drawLine(
      Offset(15, size.height - 5),
      Offset(size.width - 15, size.height - 5),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


class Zona18Page extends StatefulWidget {
  const Zona18Page({super.key});
  @override
  State<Zona18Page> createState() => _Zona18PageState();
}

class _Zona18PageState extends State<Zona18Page> {
  final TextEditingController _search = TextEditingController();
  String _filter = 'Todos';
  // El catálogo XXX se mostrará al conectar un proveedor adulto legal y autorizado.
  final List<Map<String, String>> _items = [];
  @override
  void dispose() { _search.dispose(); super.dispose(); }
  void _details(Map<String,String> item) {
    showModalBottomSheet<void>(context: context, backgroundColor: panel, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(padding: const EdgeInsets.fromLTRB(22,24,22,32), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [Icon(Icons.eighteen_up_rating_rounded,color:azul),SizedBox(width:8),Text('CONTENIDO XXX PARA ADULTOS',style:TextStyle(color:azul,fontWeight:FontWeight.w900))]),
        const SizedBox(height:16), Text(item['title']!,style:const TextStyle(fontSize:24,fontWeight:FontWeight.w900)),
        const SizedBox(height:6), Text('${item['year']} · ${item['genre']}',style:const TextStyle(color:Colors.white60)),
        const SizedBox(height:14), Text(item['overview']!,style:const TextStyle(color:Colors.white70,height:1.5)),
        const SizedBox(height:18), Container(width:double.infinity,padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:Colors.white.withOpacity(.06),borderRadius:BorderRadius.circular(12)),child:const Text('La reproducción requiere un proveedor de contenido adulto legal y autorizado.',style:TextStyle(color:Colors.white60,fontSize:12))),
      ])));
  }
  @override
  Widget build(BuildContext context) {
    const categories = ['Todos','Acción','Drama','Suspenso'];
    final q = _search.text.trim().toLowerCase();
    final shown = _items.where((e) => (_filter=='Todos'||e['category']==_filter) && (q.isEmpty||e['title']!.toLowerCase().contains(q)||e['genre']!.toLowerCase().contains(q))).toList();
    return Scaffold(appBar:AppBar(title:const Text('ZONA +18'),actions:[const Padding(padding:EdgeInsets.only(right:16),child:Icon(Icons.verified_user_rounded,color:azul))]),
      body:CustomScrollView(slivers:[
        SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.fromLTRB(18,12,18,8),child:Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(borderRadius:BorderRadius.circular(20),gradient:const LinearGradient(colors:[Color(0xFF172A4B),Color(0xFF291B48)]),border:Border.all(color:azul.withOpacity(.3))),child:const Row(children:[Icon(Icons.lock_open_rounded,color:azul,size:34),SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('TU ESPACIO PARA ADULTOS',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:.7)),SizedBox(height:5),Text('Catálogo +18 · Acceso verificado',style:TextStyle(color:Colors.white70,fontSize:12))]))])))),
        SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.fromLTRB(18,10,18,12),child:TextField(controller:_search,onChanged:(_)=>setState((){}),decoration:InputDecoration(hintText:'Buscar contenido XXX o categorías',prefixIcon:const Icon(Icons.search_rounded,color:azul),filled:true,fillColor:panel,border:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:BorderSide.none))))),
        SliverToBoxAdapter(child:SizedBox(height:46,child:ListView.separated(padding:const EdgeInsets.symmetric(horizontal:18),scrollDirection:Axis.horizontal,itemCount:categories.length,separatorBuilder:(_,__)=>const SizedBox(width:8),itemBuilder:(context,i){final c=categories[i];final active=c==_filter;return ChoiceChip(label:Text(c),selected:active,onSelected:(_)=>setState(()=>_filter=c),selectedColor:azul.withOpacity(.22),backgroundColor:panel,labelStyle:TextStyle(color:active?azul:Colors.white70,fontWeight:FontWeight.bold),side:BorderSide(color:active?azul:Colors.white12));}))),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
          sliver: shown.isEmpty
              ? const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: Text(
                        'El catálogo XXX estará disponible cuando conectemos una fuente adulta legal y autorizada.',
                        style: TextStyle(color: Colors.white60),
                      ),
                    ),
                  ),
                )
              : SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final item = shown[i];
                      return InkWell(
                        onTap: () => _details(item),
                        borderRadius: BorderRadius.circular(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: CachedNetworkImage(
                                      imageUrl:
                                          'https://image.tmdb.org/t/p/w500${item['image']}',
                                      fit: BoxFit.cover,
                                      placeholder: (_, __) => Container(
                                        color: panel,
                                        child: const Center(
                                          child: CircularProgressIndicator(
                                            color: azul,
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      ),
                                      errorWidget: (_, __, ___) => Container(
                                        color: panel,
                                        child: const Icon(
                                          Icons.movie_rounded,
                                          color: azul,
                                          size: 42,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: 8,
                                    top: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(.8),
                                        borderRadius: BorderRadius.circular(7),
                                      ),
                                      child: const Text(
                                        '+18',
                                        style: TextStyle(
                                          color: azul,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item['title']!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              "${item['year']} · ${item['category']}",
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    childCount: shown.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 18,
                    childAspectRatio: .62,
                  ),
                ),
        ),
      ]));
  }
}

