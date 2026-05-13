import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final _supabase = Supabase.instance.client;

  // تسجيل دخول، خروج، إلخ سيتم إضافته لاحقاً
  User? get currentUser => _supabase.auth.currentUser;
}
