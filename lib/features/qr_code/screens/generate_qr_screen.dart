import '../../../backend.dart';
import '../../attendance/screens/attendance_list_screen.dart';
import '../../attendance/services/attendance_service.dart';
import '../services/classroom_location_config.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../services/qr_session_service.dart';
import '../services/qr_session_manager.dart';

class GenerateQrScreen extends StatefulWidget {
  final String course;
  final String? session;
  const GenerateQrScreen({super.key, required this.course, this.session});

  @override
  State<GenerateQrScreen> createState() => _GenerateQrScreenState();
}

class _GenerateQrScreenState extends State<GenerateQrScreen> {
  final QrSessionService qrSessionService = QrSessionManager.instance;

  Timer? displayTimer;

  String? qrData;

  int remainingSeconds = 15;
  Duration sessionDuration = Duration.zero;

  String? session;
  int? minutes = 60, radius = ClassroomLocationConfig.allowedRadius;
  bool busy = false, refreshing = false;
  Timer? renewal;
  @override
  void initState() {
    super.initState();
    session = widget.session;
    if (session != null) refresh();
  }

  Future<void> startSession() async {
    setState(() => busy = true);
    try {
      session = await qrSessionService.startSession(
        widget.course,
        minutes,
        radius,
      );
      if (mounted) await refresh();
    } catch (e) {
      if (mounted) notice(context, e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> refresh() async {
    final id = session;
    if (!mounted || id == null || refreshing) return;
    refreshing = true;
    renewal?.cancel();
    displayTimer?.cancel();
    setState(() => qrData = null);
    final clock = Stopwatch()..start();
    try {
      final result = await qrSessionService.refresh(id);
      if (!mounted || session != id) return;
      final ttl = result['ttl'] as int;
      final age = result['elapsed'] as int;
      void tick() {
        setState(() {
          qrData = result['qr'];
          remainingSeconds = ((ttl - clock.elapsedMilliseconds) / 1000)
              .ceil()
              .clamp(0, 15);
          sessionDuration = Duration(
            milliseconds: age + clock.elapsedMilliseconds,
          );
        });
      }

      displayTimer?.cancel();
      tick();
      displayTimer = Timer.periodic(
        const Duration(milliseconds: 250),
        (_) => tick(),
      );
      renewal = Timer(
        Duration(
          milliseconds: (ttl - clock.elapsedMilliseconds ~/ 2).clamp(
            200,
            15000,
          ),
        ),
        () {
          displayTimer?.cancel();
          refresh();
        },
      );
    } catch (e) {
      if (mounted && session == id) notice(context, e);
    } finally {
      if (mounted) setState(() => refreshing = false);
    }
  }

  Future<void> endSession() async {
    setState(() => busy = true);
    try {
      await qrSessionService.endSession(session!);
      if (!mounted) return;
      renewal?.cancel();
      displayTimer?.cancel();
      setState(() {
        session = null;
        qrData = null;
      });
    } catch (e) {
      if (mounted) notice(context, e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String formatDuration(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');

    return hours == '00' ? '$minutes:$seconds' : '$hours:$minutes:$seconds';
  }

  @override
  void dispose() {
    displayTimer?.cancel();
    renewal?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('QR Attendance'), centerTitle: true),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.qr_code_2, size: 55, color: Colors.blue),
              const SizedBox(height: 12),
              const Text(
                'Teacher Session',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 25),

              if (busy) const LinearProgressIndicator(),
              if (session != null) ...[
                TextButton.icon(
                  icon: const Icon(Icons.people),
                  label: const Text('Attendance list & PDF'),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AttendanceListScreen(
                        sessionId: session!,
                        attendanceService: AttendanceService(),
                      ),
                    ),
                  ),
                ),
                if (qrData == null)
                  TextButton(
                    onPressed: busy || refreshing ? null : refresh,
                    child: Text(refreshing ? 'Loading…' : 'Reload QR'),
                  )
                else ...[
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Column(
                      children: [
                        QrImageView(
                          data: qrData!,
                          version: QrVersions.auto,
                          size: 220,
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          'Scan this QR code to register attendance',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'New QR code in: $remainingSeconds seconds',
                          style: const TextStyle(
                            color: Colors.blue,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    'Session duration: ${formatDuration(sessionDuration)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 25),
                ],
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: busy ? null : endSession,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16),
                    ),
                    child: const Text('End Session'),
                  ),
                ),
              ] else ...[
                const Text(
                  'Your current GPS location will be the classroom centre.',
                ),
                TextFormField(
                  initialValue: minutes?.toString(),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Duration (1–240 minutes)',
                  ),
                  onChanged: (v) => minutes = int.tryParse(v),
                ),
                TextFormField(
                  initialValue: radius?.toString(),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Radius (5–500 m)',
                  ),
                  onChanged: (v) => radius = int.tryParse(v),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: busy ? null : startSession,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Start Session'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
