part of 'interface.dart';

// Écrans 4 et 6 : l'accueil change selon le profil choisi.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, required this.profile});

  final Data profile;
  String get role => profile['role'] == 'teacher' ? 'Enseignant' : 'Étudiant';

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  int _tab = 0;

  String get _profileName => widget.profile['name'] ?? 'À renseigner';
  String get _profileEmail => account.currentUser?.email ?? 'À renseigner';
  List<String> get groups => List<String>.from(widget.profile['groups'] ?? []);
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
          account.signOut();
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
                      MaterialPageRoute(
                        builder: (_) => Teacher(groups: groups),
                      ),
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
                    onTap: () => setState(() => _tab = 1),
                  ),
                ] else ...[
                  _ActionTile(
                    icon: Icons.qr_code_scanner,
                    label: 'Scanner un QR de présence',
                    highlighted: true,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ScanQrScreen()),
                    ),
                  ),
                  const SizedBox(height: 62),
                  _StudentStats(onHistory: () => setState(() => _tab = 1)),

                  const SizedBox(height: 20),
                  const Text(
                    'Mes cours',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: navy,
                    ),
                  ),
                  if ((widget.profile['group'] ?? '') == '')
                    const Text(
                      'Demandez une affectation à votre administrateur.',
                    )
                  else
                    rows(
                      db
                          .collection('courses')
                          .where('group', isEqualTo: widget.profile['group']),
                      (items) {
                        final active = items.where(
                          (c) => c['archived'] == false,
                        );
                        if (active.isEmpty) {
                          return const Text('Aucun cours attribué.');
                        }
                        return Column(
                          children: [
                            for (final c in active)
                              Card(
                                child: ListTile(
                                  leading: const Icon(
                                    Icons.menu_book,
                                    color: orange,
                                  ),
                                  title: Text(c['module']),
                                  subtitle: Text(c['group']),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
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
        Expanded(
          child: _isTeacher
              ? Teacher(groups: groups, history: true)
              : const AttendanceHistoryScreen(),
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
          ),
        ),
      ],
    );
  }

  void _openDrawer() => _scaffoldKey.currentState?.openDrawer();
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

          rows(
            db.collection('attendance').where('student', isEqualTo: uid),
            (items) => items.isEmpty
                ? const Text('Aucune présence enregistrée.')
                : _StatBox(
                    count: items.length.toString(),
                    label: 'Présences',
                    color: const Color(0xFFE0F5DF),
                    numberColor: const Color(0xFF116019),
                    icon: Icons.check_circle_outline,
                  ),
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
