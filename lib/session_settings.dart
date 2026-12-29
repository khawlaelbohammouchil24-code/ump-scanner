part of 'interface.dart';

class QrSettingsPage extends StatefulWidget {
  const QrSettingsPage({super.key, required this.course, required this.title});

  final String course, title;
  @override
  State<QrSettingsPage> createState() => _QrSettingsPageState();
}

class _QrSettingsPageState extends State<QrSettingsPage> {
  bool busy = false;
  Future<void> start() async {
    setState(() => busy = true);
    try {
      final id = await QrSessionService().startSession(
        widget.course,
        int.parse(_duration.split(' ').first),
        int.parse(_radius.split(' ').first),
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => GenerateQrScreen(course: widget.course, session: id),
        ),
      );
    } catch (e) {
      if (mounted) notice(context, e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String _radius = '50 mètres';
  String _duration = '15 minutes';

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
                          readOnly: true, // course selected on previous page
                          decoration: InputDecoration(
                            prefixIcon: Icon(
                              Icons.menu_book_outlined,
                              color: orange,
                            ),
                            labelText: widget.title,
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
                          title: 'Durée de séance',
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
                      onPressed: busy ? null : start,
                      icon: const Icon(Icons.qr_code_2),
                      label: Text(busy ? 'Localisation…' : 'Générer le QR'),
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
