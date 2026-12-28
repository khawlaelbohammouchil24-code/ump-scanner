import 'package:material_ui/material_ui.dart';

const navy = Color(0xFF1B2C49);
const orange = Color(0xFFFF7900);
const peach = Color(0xFFFFB991);
const palePeach = Color(0xFFFFF0E6);
const ink = Color(0xFF132B49);

void main() => runApp(const UmpScannerApp());

class UmpScannerApp extends StatelessWidget {
  const UmpScannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UMP Scanner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: navy)
            .copyWith(primary: navy, secondary: orange, surface: Colors.white),
        fontFamily: 'Roboto',
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.92),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 17,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Color(0xFFE7E9EC)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Color(0xFFE7E9EC)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: orange, width: 1.5),
          ),
        ),
      ),
      home: const WelcomePage(),
    );
  }
}

// Écran 1 : accueil de l'application.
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

// Écran 3 : connexion, à relier ensuite au backend Firebase.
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
  bool _rememberMe = false;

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
                      if (email.isEmpty) return 'Saisissez votre adresse e-mail.';
                      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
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
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: _rememberMe,
                            activeColor: orange,
                            onChanged: (value) =>
                                setState(() => _rememberMe = value ?? false),
                          ),
                          const Text('Se souvenir de moi'),
                        ],
                      ),
                      TextButton(
                        onPressed: () => _message(
                          context,
                          'La récupération sera activée avec le backend.',
                        ),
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
                      onPressed: () {
                        if (!_formKey.currentState!.validate()) return;
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DashboardPage(role: widget.role),
                          ),
                        );
                      },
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

// Écrans 4 et 6 : l'accueil change selon le profil choisi.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, required this.role});

  final String role;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  int _tab = 0;
  String _profileName = 'À renseigner';
  String _profileEmail = 'À renseigner';

  bool get _isTeacher => widget.role == 'Enseignant';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: _AppDrawer(
        role: widget.role,
        selectedIndex: _tab,
        onSelect: (index) {
          _scaffoldKey.currentState?.closeDrawer();
          setState(() => _tab = index);
        },
        onSettings: () {
          _scaffoldKey.currentState?.closeDrawer();
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => SettingsPage(role: widget.role)),
          );
        },
        onLogout: () {
          _scaffoldKey.currentState?.closeDrawer();
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      ),
      body: Stack(
        children: [
          const _CampusBackdrop(),
          SafeArea(
            child: _tab == 0
                ? _homeContent(context)
                : _tab == 1
                ? _historyContent()
                : _profileContent(context),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFFFF0E6),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(
              _isTeacher ? Icons.calendar_month_outlined : Icons.history,
            ),
            selectedIcon: Icon(
              _isTeacher ? Icons.calendar_month : Icons.history,
            ),
            label: _isTeacher ? 'Historique' : 'Présence',
          ),
          const NavigationDestination(
            icon: Icon(Icons.account_circle_outlined),
            selectedIcon: Icon(Icons.account_circle),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _homeContent(BuildContext context) {
    final greetingName = _profileName == 'À renseigner'
        ? (_isTeacher ? 'Professeur' : 'Étudiant')
        : _profileName;
    return Column(
      children: [
        _TopBar(onMenu: _openDrawer),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 46, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bonjour, $greetingName 👋',
                            style: const TextStyle(
                              color: ink,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isTeacher
                                ? 'Bienvenue sur votre espace enseignant'
                                : 'Bienvenue sur votre espace étudiant',
                            style: const TextStyle(color: ink, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    const CircleAvatar(
                      radius: 23,
                      backgroundColor: peach,
                      child: Icon(Icons.person, color: Colors.white, size: 30),
                    ),
                  ],
                ),
                const SizedBox(height: 52),
                if (_isTeacher) ...[
                  _ActionTile(
                    icon: Icons.qr_code,
                    label: 'Générer un QR de présence',
                    highlighted: true,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const QrSettingsPage()),
                    ),
                  ),
                  const SizedBox(height: 52),
                  _ActionTile(
                    icon: Icons.access_time,
                    label: 'Historique des présences',
                    onTap: () => setState(() => _tab = 1),
                  ),
                  const SizedBox(height: 44),
                  _ActionTile(
                    icon: Icons.file_download_outlined,
                    label: 'Exporter (PDF)',
                    onTap: () => _message(
                      context,
                      'L’export PDF sera connecté à votre équipe backend.',
                    ),
                  ),
                ] else ...[
                  _ActionTile(
                    icon: Icons.qr_code_scanner,
                    label: 'Scanner un QR de présence',
                    highlighted: true,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ScannerPage()),
                    ),
                  ),
                  const SizedBox(height: 62),
                  _StudentStats(onHistory: () => setState(() => _tab = 1)),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _historyContent() {
    return Column(
      children: [
        _TopBar(onMenu: _openDrawer),
        const Expanded(
          child: Center(
            child: _InfoCard(
              icon: Icons.history,
              title: 'Historique des présences',
              message: 'Les données de présence apparaîtront ici après la connexion au backend.',
            ),
          ),
        ),
      ],
    );
  }

  Widget _profileContent(BuildContext context) {
    return Column(
      children: [
        _TopBar(onMenu: _openDrawer),
        Expanded(
          child: _ProfilePanel(
            role: widget.role,
            name: _profileName,
            email: _profileEmail,
            onSave: (name, email) => setState(() {
              _profileName = name;
              _profileEmail = email;
            }),
          ),
        ),
      ],
    );
  }

  void _openDrawer() => _scaffoldKey.currentState?.openDrawer();
}

class _ProfilePanel extends StatefulWidget {
  const _ProfilePanel({
    required this.role,
    required this.name,
    required this.email,
    required this.onSave,
  });

  final String role;
  final String name;
  final String email;
  final void Function(String name, String email) onSave;

  @override
  State<_ProfilePanel> createState() => _ProfilePanelState();
}

class _ProfilePanelState extends State<_ProfilePanel> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  bool _editing = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _startEditing() {
    _nameController.text =
        widget.name == 'À renseigner' ? '' : widget.name;
    _emailController.text =
        widget.email == 'À renseigner' ? '' : widget.email;
    setState(() => _editing = true);
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSave(_nameController.text.trim(), _emailController.text.trim());
    setState(() => _editing = false);
    _message(context, 'Informations du profil mises à jour.');
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE9EAED)),
            ),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: palePeach,
                      child: Icon(Icons.person, size: 52, color: navy),
                    ),
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: orange,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.camera_alt_outlined,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () => _message(
                    context,
                    'Le choix d’une photo sera activé avec le module image.',
                  ),
                  icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                  label: const Text('Ajouter une photo'),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.role,
                  style: const TextStyle(color: Color(0xFF657385)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE9EAED)),
            ),
            child: _editing ? _editForm() : _informationView(),
          ),
        ],
      ),
    );
  }

  Widget _informationView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Informations personnelles',
                style: TextStyle(
                  color: ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Modifier le profil',
              onPressed: _startEditing,
              icon: const Icon(Icons.edit_outlined, color: orange),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _ProfileInfoRow(
          icon: Icons.person_outline,
          label: 'Nom complet',
          value: widget.name,
        ),
        const SizedBox(height: 14),
        _ProfileInfoRow(
          icon: Icons.email_outlined,
          label: 'Adresse e-mail',
          value: widget.email,
        ),
        const SizedBox(height: 14),
        _ProfileInfoRow(
          icon: Icons.badge_outlined,
          label: 'Rôle',
          value: widget.role,
        ),
      ],
    );
  }

  Widget _editForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Modifier mes informations',
            style: TextStyle(
              color: ink,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nom complet',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (value) => (value == null || value.trim().isEmpty)
                ? 'Saisissez votre nom.'
                : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Adresse e-mail',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: (value) {
              final email = value?.trim() ?? '';
              if (email.isEmpty) return null;
              return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
                  ? null
                  : 'Saisissez une adresse e-mail valide.';
            },
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => _editing = false),
                  child: const Text('Annuler'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _saveProfile,
                  icon: const Icon(Icons.check),
                  label: const Text('Enregistrer'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: orange, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF657385),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 3),
              Text(value, style: const TextStyle(color: ink, fontSize: 15)),
            ],
          ),
        ),
      ],
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer({
    required this.role,
    required this.selectedIndex,
    required this.onSelect,
    required this.onSettings,
    required this.onLogout,
  });

  final String role;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onSettings;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/ump_logo.png',
                      width: 58,
                      height: 58,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'UMP Scanner',
                      style: TextStyle(
                        color: navy,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Espace $role',
                style: const TextStyle(color: Color(0xFF738091), fontSize: 13),
              ),
            ),
            const SizedBox(height: 12),
            _DrawerItem(
              icon: Icons.home_outlined,
              label: 'Accueil',
              selected: selectedIndex == 0,
              onTap: () => onSelect(0),
            ),
            _DrawerItem(
              icon: Icons.history,
              label: role == 'Enseignant'
                  ? 'Historique des présences'
                  : 'Mes présences',
              selected: selectedIndex == 1,
              onTap: () => onSelect(1),
            ),
            _DrawerItem(
              icon: Icons.account_circle_outlined,
              label: 'Mon profil',
              selected: selectedIndex == 2,
              onTap: () => onSelect(2),
            ),
            const Divider(height: 28, indent: 18, endIndent: 18),
            _DrawerItem(
              icon: Icons.settings_outlined,
              label: 'Paramètres',
              onTap: onSettings,
            ),
            const Spacer(),
            const Divider(height: 1),
            _DrawerItem(
              icon: Icons.logout,
              label: 'Se déconnecter',
              destructive: true,
              onTap: onLogout,
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? const Color(0xFFB42318) : navy;
    return ListTile(
      selected: selected,
      selectedTileColor: palePeach,
      leading: Icon(icon, color: selected ? orange : color),
      title: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.role});

  final String role;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Paramètres'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Préférences',
            style: TextStyle(
              color: ink,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.language, color: navy),
            title: Text('Langue'),
            subtitle: Text('Français'),
          ),
          const SizedBox(height: 18),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _notificationsEnabled,
            activeThumbColor: orange,
            title: const Text('Notifications'),
            subtitle: const Text('Recevoir des rappels et mises à jour'),
            secondary: const Icon(Icons.notifications_outlined, color: navy),
            onChanged: (value) => setState(() => _notificationsEnabled = value),
          ),
          const SizedBox(height: 12),
          Text(
            'Connecté comme ${widget.role.toLowerCase()}',
            style: const TextStyle(color: Color(0xFF738091)),
          ),
        ],
      ),
    );
  }
}

// Écran 5 : formulaire de préparation du QR pour l'enseignant.
class QrSettingsPage extends StatefulWidget {
  const QrSettingsPage({super.key});

  @override
  State<QrSettingsPage> createState() => _QrSettingsPageState();
}

class _QrSettingsPageState extends State<QrSettingsPage> {
  final _session = TextEditingController(text: 'Informatique L2');
  String _radius = '50 mètres';
  String _duration = '15 minutes';

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _CampusBackdrop(),
          SafeArea(
            child: Column(
              children: [
                _BackBar(onBack: () => Navigator.pop(context)),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Center(
                          child: Text(
                            'Générer un QR',
                            style: TextStyle(
                              color: ink,
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 48),
                        TextField(
                          controller: _session,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(
                              Icons.menu_book_outlined,
                              color: orange,
                            ),
                            labelText: 'Titre de la séance',
                          ),
                        ),
                        const SizedBox(height: 20),
                        const _LocationRow(),
                        const SizedBox(height: 20),
                        _ChoiceRow(
                          icon: Icons.access_time,
                          title: 'Rayon autorisé',
                          value: _radius,
                          options: const [
                            '25 mètres',
                            '50 mètres',
                            '100 mètres',
                          ],
                          onChanged: (value) => setState(() => _radius = value),
                        ),
                        const SizedBox(height: 20),
                        _ChoiceRow(
                          icon: Icons.timer_outlined,
                          title: 'Durée de validité',
                          value: _duration,
                          options: const [
                            '5 minutes',
                            '15 minutes',
                            '30 minutes',
                          ],
                          onChanged: (value) =>
                              setState(() => _duration = value),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF061D3B),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QrPreviewPage(session: _session.text),
                        ),
                      ),
                      icon: const Icon(Icons.qr_code_2),
                      label: const Text('Générer le QR'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class QrPreviewPage extends StatelessWidget {
  const QrPreviewPage({super.key, required this.session});

  final String session;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('QR de présence'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE6E9ED)),
              ),
              child: const Icon(Icons.qr_code_2, size: 190, color: navy),
            ),
            const SizedBox(height: 22),
            Text(
              session.isEmpty ? 'Séance' : session,
              style: const TextStyle(
                color: ink,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Aperçu visuel uniquement. Le QR dynamique sera fourni par le backend.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF657385)),
            ),
          ],
        ),
      ),
    );
  }
}

class ScannerPage extends StatelessWidget {
  const ScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Scanner un QR'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 270,
              height: 270,
              decoration: BoxDecoration(
                border: Border.all(color: orange, width: 4),
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(Icons.qr_code_scanner, size: 120, color: navy),
            ),
            const SizedBox(height: 24),
            const Text(
              'Placez le QR Code dans le cadre',
              style: TextStyle(
                color: ink,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'La caméra et la vérification GPS seront activées avec le module de scan.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF657385)),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onMenu});

  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 62,
      child: Row(
        children: [
          IconButton(
            onPressed: onMenu,
            icon: const Icon(Icons.menu, color: navy, size: 30),
          ),
          const Spacer(),
          RichText(
            text: const TextSpan(
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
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
          const Spacer(),
          IconButton(
            onPressed: () => _message(context, 'Aucune nouvelle notification.'),
            icon: const Icon(Icons.notifications_none, color: navy, size: 29),
          ),
        ],
      ),
    );
  }
}

class _BackBar extends StatelessWidget {
  const _BackBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Align(
        alignment: Alignment.centerLeft,
        child: IconButton(
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back, color: navy, size: 29),
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/ump_logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({
    required this.icon,
    required this.label,
    this.blue = false,
  });

  final IconData icon;
  final String label;
  final bool blue;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: label == 'Géolocalisation' ? 94 : 75,
      height: 72,
      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
      decoration: BoxDecoration(
        color: blue ? const Color(0xFFEFF1F7) : palePeach,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: orange, size: 32),
          FittedBox(
            child: Text(
              label,
              style: const TextStyle(
                color: ink,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: peach,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: onTap,
        child: SizedBox(
          height: 122,
          child: Row(
            children: [
              const SizedBox(width: 10),
              CircleAvatar(
                radius: 38,
                backgroundColor: const Color(0xFFFFCDAF),
                child: Icon(icon, color: navy, size: 44),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 14,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: navy, size: 32),
              const SizedBox(width: 9),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlighted ? palePeach : Colors.white.withValues(alpha: 0.93),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 68,
          padding: const EdgeInsets.symmetric(horizontal: 17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE9EAED)),
          ),
          child: Row(
            children: [
              Icon(icon, color: orange, size: 31),
              const SizedBox(width: 18),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: orange, size: 29),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudentStats extends StatelessWidget {
  const _StudentStats({required this.onHistory});

  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE9EAED)),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(Icons.access_time, color: orange, size: 29),
              SizedBox(width: 10),
              Text(
                'Mes présences',
                style: TextStyle(
                  color: ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Row(
            children: [
              Expanded(
                child: _StatBox(
                  count: '18',
                  label: 'Présences',
                  color: Color(0xFFE0F5DF),
                  numberColor: Color(0xFF116019),
                  icon: Icons.check_circle_outline,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _StatBox(
                  count: '2',
                  label: 'Absences',
                  color: Color(0xFFFBE0E0),
                  numberColor: Color(0xFFC91818),
                  icon: Icons.cancel_outlined,
                ),
              ),
            ],
          ),
          TextButton.icon(
            onPressed: onHistory,
            iconAlignment: IconAlignment.end,
            label: const Text("Consulter tout l'historique"),
            icon: const Icon(Icons.arrow_forward, size: 17),
            style: TextButton.styleFrom(foregroundColor: orange),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.count,
    required this.label,
    required this.color,
    required this.numberColor,
    required this.icon,
  });

  final String count;
  final String label;
  final Color color;
  final Color numberColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count,
                  style: TextStyle(color: numberColor, fontSize: 27, height: 1),
                ),
                Text(label, style: TextStyle(color: numberColor, fontSize: 13)),
              ],
            ),
          ),
          Icon(icon, color: numberColor, size: 24),
        ],
      ),
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 17),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.93),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE7E9EC)),
      ),
      child: const Row(
        children: [
          Icon(Icons.location_on_outlined, color: orange, size: 30),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lieu (GPS)',
                  style: TextStyle(color: Color(0xFF687383), fontSize: 13),
                ),
                SizedBox(height: 4),
                Text(
                  'Position actuelle',
                  style: TextStyle(color: ink, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Icon(Icons.my_location_outlined, color: orange),
        ],
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 15, right: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.93),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE7E9EC)),
      ),
      child: Row(
        children: [
          Icon(icon, color: orange, size: 29),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 11),
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF687383),
                    fontSize: 13,
                  ),
                ),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: value,
                    isExpanded: true,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    items: options
                        .map(
                          (option) => DropdownMenuItem(
                            value: option,
                            child: Text(option),
                          ),
                        )
                        .toList(),
                    onChanged: (option) {
                      if (option != null) onChanged(option);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE9EAED)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: orange),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: ink,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF657385)),
          ),
        ],
      ),
    );
  }
}

class _CampusBackdrop extends StatelessWidget {
  const _CampusBackdrop();

  @override
  Widget build(BuildContext context) {
    return const Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: 290,
      child: IgnorePointer(child: CustomPaint(painter: _CampusPainter())),
    );
  }
}

// Petite illustration vectorielle pour rappeler le campus de la maquette.
class _CampusPainter extends CustomPainter {
  const _CampusPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()..style = PaintingStyle.fill;

    paint.color = const Color(0xFFFFE6D8);
    final hill = Path()
      ..moveTo(0, h * 0.58)
      ..quadraticBezierTo(w * 0.27, h * 0.72, w * 0.54, h * 0.36)
      ..quadraticBezierTo(w * 0.78, h * 0.08, w, h * 0.25)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(hill, paint);

    paint.color = const Color(0xFFFFC3A2).withValues(alpha: 0.72);
    canvas.drawOval(
      Rect.fromLTWH(-w * 0.12, h * 0.70, w * 1.28, h * 0.55),
      paint,
    );

    final buildingX = w * 0.39;
    final buildingY = h * 0.38;
    paint.color = const Color(0xFFFFC3CB).withValues(alpha: 0.76);
    canvas.drawRect(
      Rect.fromLTWH(buildingX, buildingY, w * 0.48, h * 0.34),
      paint,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        buildingX + w * 0.12,
        buildingY - h * 0.18,
        w * 0.23,
        h * 0.52,
      ),
      paint,
    );
    paint.color = const Color(0xFFFFE9E9).withValues(alpha: 0.9);
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 5; col++) {
        canvas.drawRect(
          Rect.fromLTWH(
            buildingX + w * 0.04 + col * w * 0.083,
            buildingY + h * 0.055 + row * h * 0.085,
            w * 0.035,
            h * 0.045,
          ),
          paint,
        );
      }
    }
    for (var col = 0; col < 3; col++) {
      canvas.drawRect(
        Rect.fromLTWH(
          buildingX + w * 0.16 + col * w * 0.065,
          buildingY - h * 0.12,
          w * 0.035,
          h * 0.09,
        ),
        paint,
      );
    }

    // Quelques silhouettes simples d'arbres et d'étudiants.
    for (final x in [w * 0.16, w * 0.32, w * 0.91]) {
      paint.color = const Color(0xFFE7AA91).withValues(alpha: 0.75);
      canvas.drawRect(Rect.fromLTWH(x, h * 0.61, 5, h * 0.23), paint);
      canvas.drawCircle(Offset(x + 2, h * 0.60), 17, paint);
    }
    paint.color = const Color(0xFFD69B85).withValues(alpha: 0.8);
    for (final x in [w * 0.26, w * 0.47, w * 0.71, w * 0.83]) {
      canvas.drawCircle(Offset(x, h * 0.78), 4, paint);
      canvas.drawLine(
        Offset(x, h * 0.79),
        Offset(x, h * 0.87),
        paint..strokeWidth = 3,
      );
      canvas.drawLine(Offset(x, h * 0.82), Offset(x - 6, h * 0.85), paint);
      canvas.drawLine(Offset(x, h * 0.82), Offset(x + 6, h * 0.85), paint);
      canvas.drawLine(Offset(x, h * 0.87), Offset(x - 5, h * 0.92), paint);
      canvas.drawLine(Offset(x, h * 0.87), Offset(x + 5, h * 0.92), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

void _message(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
