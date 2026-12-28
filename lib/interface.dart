import 'package:material_ui/material_ui.dart';

import 'backend.dart' hide Row;
import 'brand.dart';
import 'teacher.dart';
import 'features/qr_code/services/qr_session_service.dart';
import 'features/attendance/screens/attendance_history_screen.dart';
import 'features/qr_code/screens/scan_qr_screen.dart';
import 'features/qr_code/screens/generate_qr_screen.dart';
part 'dashboard.dart';
part 'profile.dart';
part 'session_settings.dart';
part 'components.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _CampusBackdrop(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 52,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          const SizedBox(height: 12),
                          const _BrandMark(size: 142),
                          const SizedBox(height: 12),
                          RichText(
                            textAlign: TextAlign.center,
                            text: const TextSpan(
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 39,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1,
                              ),
                              children: [
                                TextSpan(
                                  text: 'UMP ',
                                  style: TextStyle(color: orange),
                                ),
                                TextSpan(
                                  text: 'SCANNER',
                                  style: TextStyle(color: navy),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Gestion de présence par QR Code\net géolocalisation',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: ink,
                              fontSize: 17,
                              height: 1.4,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 38),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _FeatureChip(
                                icon: Icons.qr_code,
                                label: 'QR Code',
                              ),
                              SizedBox(width: 7),
                              _FeatureChip(
                                icon: Icons.location_on_outlined,
                                label: 'Géolocalisation',
                                blue: true,
                              ),
                              SizedBox(width: 7),
                              _FeatureChip(
                                icon: Icons.groups_outlined,
                                label: 'Présences',
                              ),
                            ],
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 38, bottom: 4),
                        child: SizedBox(
                          width: double.infinity,
                          height: 76,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: navy,
                              foregroundColor: Colors.white,
                              shape: const StadiumBorder(),
                              textStyle: const TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 27,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RolePage(),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Commencer'),
                                SizedBox(width: 20),
                                Icon(Icons.arrow_forward_rounded),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Écran 2 : choix de profil.
class RolePage extends StatelessWidget {
  const RolePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _CampusBackdrop(),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 34),
                  const _BrandMark(size: 116),
                  const SizedBox(height: 28),
                  const Text(
                    'Qui êtes-vous ?',
                    style: TextStyle(
                      color: navy,
                      fontSize: 31,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 58),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        _RoleCard(
                          title: 'Étudiant',
                          description:
                              'Scanner un QR Code et\nmarquer votre présence',
                          icon: Icons.school_outlined,
                          onTap: () => _openLogin(context, 'Étudiant'),
                        ),
                        const SizedBox(height: 52),
                        _RoleCard(
                          title: 'Enseignant',
                          description: 'Générer un QR Code, gérer\nles présences et exporter',
                          icon: Icons.co_present_outlined,
                          onTap: () => _openLogin(context, 'Enseignant'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 8,
            left: 8,
            child: SafeArea(
              child: IconButton(
                tooltip: 'Retour',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, color: navy, size: 28),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openLogin(BuildContext context, String role) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LoginPage(role: role)),
    );
  }
}

// Écran 3 : connexion.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.role});

  final String role;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;

  bool busy = false;
  Future<void> submit({bool create = false, bool reset = false}) async {
    if (!reset && !_formKey.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      final email = _email.text.trim();
      if (reset) {
        await account.sendPasswordResetEmail(email: email);
        if (mounted) {
          _message(context, 'Si le compte existe, vérifiez votre messagerie.');
        }
        return;
      }
      if (create) {
        await account.createUserWithEmailAndPassword(
          email: email,
          password: _password.text,
        );
      } else {
        await account.signInWithEmailAndPassword(
          email: email,
          password: _password.text,
        );
      }
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) notice(context, e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _CampusBackdrop(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 120, 24, 32),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const Icon(
                      Icons.qr_code_2,
                      size: 82,
                      color: Color(0x33FF7900),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Connexion',
                      style: TextStyle(
                        color: ink,
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Accédez à votre compte',
                      style: TextStyle(color: Color(0xFF657385), fontSize: 17),
                    ),
                    const SizedBox(height: 26),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (email.isEmpty) {
                          return 'Saisissez votre adresse e-mail.';
                        }
                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                            .hasMatch(email)) {
                          return 'Saisissez une adresse e-mail valide.';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        hintText: 'Adresse e-mail universitaire',
                        prefixIcon: Icon(Icons.mail_outline),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: _password,
                      obscureText: _hidePassword,
                      validator: (value) => (value == null || value.isEmpty)
                          ? 'Saisissez votre mot de passe.'
                          : null,
                      decoration: InputDecoration(
                        hintText: 'Mot de passe',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          onPressed: () =>
                              setState(() => _hidePassword = !_hidePassword),
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ),
                    ),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      runSpacing: 0,
                      children: [
                        const Text('Session persistante'),
                        TextButton(
                          onPressed: busy ? null : () => submit(reset: true),
                          child: const Text(
                            'Mot de passe oublié ?',
                            style: TextStyle(color: orange, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: navy,
                          shape: const StadiumBorder(),
                        ),
                        onPressed: busy ? null : () => submit(),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Se connecter',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: 14),
                            Icon(Icons.arrow_forward_rounded),
                          ],
                        ),
                      ),
                    ),
                    if (busy) const LinearProgressIndicator(),
                    if (widget.role == 'Étudiant')
                      TextButton(
                        onPressed: busy ? null : () => submit(create: true),
                        child: const Text('Créer un compte étudiant'),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 8,
            left: 8,
            child: SafeArea(
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, color: navy, size: 28),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
