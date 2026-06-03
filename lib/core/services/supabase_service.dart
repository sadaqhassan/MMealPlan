import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mmealplan/core/constants/app_constants.dart';

class SupabaseService extends GetxService {
  late final SupabaseClient client;

  Future<SupabaseService> init() async {
    try {
      await Supabase.initialize(
        url: AppConstants.supabaseUrl,
        anonKey: AppConstants.supabaseAnonKey,
      );
      client = Supabase.instance.client;
    } catch (e) {
      // Catch initialization errors (e.g. if the developer hasn't configured the keys yet)
      print('Supabase initialization failed: $e');
    }
    return this;
  }
}
