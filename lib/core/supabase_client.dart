import 'package:supabase_flutter/supabase_flutter.dart';

const _supabaseUrl = 'https://kdclgyghgeisbyxxowzz.supabase.co';
const _supabasePublishableKey = 'sb_publishable_cPKjO_oK4IC8eVoMC9u4bw_HmQrO19z';

Future<void> initSupabase() async {
  await Supabase.initialize(
    url: _supabaseUrl,
    publishableKey: _supabasePublishableKey,
  );
}

SupabaseClient get supabase => Supabase.instance.client;