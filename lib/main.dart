import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/supabase_client.dart';

import 'package:flutter_web_plugins/url_strategy.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  await initSupabase();
  runApp(const FretixApp());
}
