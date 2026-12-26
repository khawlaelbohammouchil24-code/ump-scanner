import 'dart:async';

class QrSessionService {
  static const int qrValiditySeconds = 15;

  Timer? _timer;

  String? _sessionId;
  String? _currentToken;

  DateTime? _sessionStartedAt;
  DateTime? _qrGeneratedAt;

  bool get isActive => _sessionId != null;

  String? get currentToken => _currentToken;

  String? get sessionId => _sessionId;

  DateTime? get sessionStartedAt => _sessionStartedAt;

  DateTime? get qrGeneratedAt => _qrGeneratedAt;

  void startSession({required void Function(String token) onNewQr}) {
    endSession();

    _sessionId = DateTime.now().microsecondsSinceEpoch.toString();
    _sessionStartedAt = DateTime.now();

    _generateNewToken();
    onNewQr(_currentToken!);

    _timer = Timer.periodic(const Duration(seconds: qrValiditySeconds), (_) {
      if (!isActive) return;

      _generateNewToken();
      onNewQr(_currentToken!);
    });
  }

  void _generateNewToken() {
    final now = DateTime.now();

    _qrGeneratedAt = now;

    _currentToken = '$_sessionId:${now.microsecondsSinceEpoch}';
  }

  bool isTokenValid(String? token) {
    if (!isActive || token == null || token.isEmpty) {
      return false;
    }

    if (token != _currentToken) {
      return false;
    }

    final generatedAt = _qrGeneratedAt;

    if (generatedAt == null) return false;

    final age = DateTime.now().difference(generatedAt);

    return !age.isNegative && age.inMilliseconds < qrValiditySeconds * 1000;
  }

  void endSession() {
    _timer?.cancel();
    _timer = null;

    _sessionId = null;
    _currentToken = null;
    _sessionStartedAt = null;
    _qrGeneratedAt = null;
  }

  void dispose() {
    endSession();
  }
}
