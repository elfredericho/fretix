import 'dart:async';

import 'package:get/get.dart';

/// Hitung mundur sampai pesanan kedaluwarsa (dihitung dari expires_at server).
class OrderCountdown {
  final RxInt remainingSeconds = RxInt(0);
  final RxBool isExpired = RxBool(false);

  Timer? _timer;
  DateTime _expiresAt = DateTime.now();
  void Function()? _onExpired;

  bool get isTimeRunningOut => remainingSeconds.value <= 60 && !isExpired.value;

  /// 13:12
  String get label {
    final seconds = remainingSeconds.value;
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final restSeconds = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$restSeconds';
  }

  void start(DateTime expiresAt, {void Function()? onExpired}) {
    _expiresAt = expiresAt;
    _onExpired = onExpired;
    _timer?.cancel();
    _tick();
    if (!isExpired.value) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    }
  }

  void _tick() {
    final secondsLeft = _expiresAt.difference(DateTime.now()).inSeconds;
    if (secondsLeft <= 0) {
      remainingSeconds.value = 0;
      isExpired.value = true;
      _timer?.cancel();
      _onExpired?.call();
      return;
    }
    remainingSeconds.value = secondsLeft;
  }

  void dispose() => _timer?.cancel();
}
