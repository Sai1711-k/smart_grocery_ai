import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:smart_grocery_ai/mobile/app/app.dart';
import 'package:smart_grocery_ai/web/app_web.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Connected to the same Supabase project used by the Web App
  await Supabase.initialize(
    url: 'https://wbfddgupkvjhniswhhxn.supabase.co',
    anonKey: 'sb_publishable_cIrPIok3rCMLF6VPfiQmmg_qtjms0eK',
  );

  if (kIsWeb) {
    runApp(const WebGroceryApp());
  } else {
    runApp(const SmartGroceryApp());
  }
}
