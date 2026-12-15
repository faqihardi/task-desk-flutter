import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/app_constants.dart';

class SessionService extends GetxService {
  static SessionService get to => Get.find();

  final userId = ''.obs;
  final role = 'requester'.obs;
  final fullName = ''.obs;
  bool get isLoggedIn => userId.value.isNotEmpty;
  bool get isAdmin => role.value == 'admin';
  String get displayName =>
      fullName.value.trim().isEmpty ? 'user' : fullName.value.trim();

  @override
  void onInit() {
    super.onInit();
    // Sesi kedaluwarsa / sign-out dari perangkat lain → bersihkan state lokal.
    Supabase.instance.client.auth.onAuthStateChange.listen((state) {
      if (state.event == AuthChangeEvent.signedOut) clear();
    });
  }

  Future<void> load() async {
    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) {
      userId.value = '';
      role.value = 'requester';
      fullName.value = '';
      return;
    }
    userId.value = session.user.id;
    final row = await Supabase.instance.client
        .from(AppConstants.tProfiles)
        .select('role, full_name')
        .eq('id', session.user.id)
        .maybeSingle();
    role.value = (row?['role'] as String?) ?? 'requester';
    final profileName = (row?['full_name'] as String?)?.trim() ?? '';
    final metaName =
        (session.user.userMetadata?['full_name'] as String?)?.trim() ?? '';
    fullName.value = profileName.isNotEmpty ? profileName : metaName;
  }

  void clear() {
    userId.value = '';
    role.value = 'requester';
    fullName.value = '';
  }
}