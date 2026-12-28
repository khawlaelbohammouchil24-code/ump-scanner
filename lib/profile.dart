part of 'interface.dart';

class _ProfilePanel extends StatefulWidget {
  const _ProfilePanel({
    required this.role,
    required this.name,
    required this.email,
  });

  final String role;
  final String name;
  final String email;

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
    _nameController.text = widget.name == 'À renseigner' ? '' : widget.name;
    _emailController.text = widget.email == 'À renseigner' ? '' : widget.email;
    setState(() => _editing = true);
  }

  bool saving = false;
  Future<void> _saveProfile() async {
    if (saving || !_formKey.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      await api('profile', {'name': _nameController.text.trim()});
      if (!mounted) return;
      setState(() => _editing = false);
      _message(context, 'Informations du profil mises à jour.');
    } catch (e) {
      if (mounted) notice(context, e);
    } finally {
      if (mounted) setState(() => saving = false);
    }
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
                  onPressed: () => _message(context, 'Photo indisponible.'),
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
            readOnly: true,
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
                  onPressed: saving ? null : _saveProfile,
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
                style: const TextStyle(color: Color(0xFF657385), fontSize: 12),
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
            value: false,
            activeThumbColor: orange,
            title: const Text('Notifications'),
            subtitle: const Text('Indisponibles'),
            secondary: const Icon(Icons.notifications_outlined, color: navy),
            onChanged: null,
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
