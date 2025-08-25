import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {

  final supabase = Supabase.instance;
  Future<String?> signup(String email, String password)async {
    try {
        final response = await supabase.client.auth.signUp(email:email, password:password);
        if (response != null){
          return null;
        }
      return "an Unknown Error";
    } on AuthException catch (e) {
      return e.message;
      
    } catch (e) {
      return "Error $e";
    }
  }
  Future<String?> login(String email, String password)async {
    try {
        final response = await supabase.client.auth.signInWithPassword(email:email, password:password);
        if (response != null){
          return null;
        }
      return "an Unknown Error";
    } on AuthException catch (e) {
      return e.message;
      
    } catch (e) {
      return "Error $e";
    }
  }
  Future<String?> logout() async {
    try {
      await supabase.client.auth.signOut();
      return null;
    } on AuthException catch (e) {
      print(e.message);
      return e.message;
    } catch (e) {
      print(e);
      return e.toString();
      
    }
  }
}