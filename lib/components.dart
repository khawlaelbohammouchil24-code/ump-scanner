part of 'interface.dart';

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
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 20,
                fontWeight: FontWeight.w800,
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
          const Spacer(),
          IconButton(
            onPressed: () => _message(context, 'Notifications indisponibles.'),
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
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 122),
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
