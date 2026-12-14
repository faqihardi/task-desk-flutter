import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/app_constants.dart';

class SessionService extends GetxService {
  static SessionService get to => Get.find();

  final userId = ''.obs;
  final role = 'requester'.obs;
  bool get isLoggedIn => userId.value.isNotEmpty;
  bool get isAdmin => role.value == 'admin';

  Future<void> load() async {
    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) {
      userId.value = '';
      role.value = 'requester';
      return;
    }
    userId.value = session.user.id;
    final row = await Supabase.instance.client
        .from(AppConstants.tProfiles)
        .select('role')
        .eq('id', session.user.id)
        .maybeSingle();
    role.value = (row?['role'] as String?) ?? 'requester';
  }

  void clear() {
    userId.value = '';
    role.value = 'requester';
  }
}