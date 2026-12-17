import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:fretix/core/supabase_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthState;
class AuthRefresh extends ChangeNotifier {
  AuthRefresh() {
    _subscription = supabase.auth.onAuthStateChange.listen(
      (_) => notifyListeners(),
    );
  }

  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
