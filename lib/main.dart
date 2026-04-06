import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weekly_planner/app/app.dart';
import 'package:weekly_planner/app/config/env.dart';
import 'package:weekly_planner/core/services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Validate required environment variables (throws if missing).
  Env.validate();

  // Initialise Supabase with PKCE auth flow.
  await initSupabase();

  runApp(
    // ProviderScope is the root of the Riverpod dependency graph.
    const ProviderScope(child: App()),
  );
}
