import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/services.dart';
import 'core/constants/supabase_constants.dart';
import 'core/theme/app_theme.dart';
import 'views/home/attendance_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Font Verification Check
  try {
    await rootBundle.load('assets/fonts/Amiri-Regular.ttf');
    debugPrint('✅ Font Loaded Successfully: assets/fonts/Amiri-Regular.ttf');
  } catch (e) {
    debugPrint('❌ Font Load Failed: $e');
  }

  // Initialize Supabase with constants
  await Supabase.initialize(
    url: SupabaseConstants.url,
    anonKey: SupabaseConstants.anonKey,
  );

  runApp(const PetraApp());
}

class PetraApp extends StatelessWidget {
  const PetraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Petra Attendance',

      // Professional Theme Configuration
      theme: AppTheme.lightTheme,

      // Right-to-Left Arabic Support
      builder: (context, child) {
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },

      // Entry Screen
      home: const AttendanceScreen(),
    );
  }
}
