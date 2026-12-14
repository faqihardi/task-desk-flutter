import '../user_model.dart';
import 'supabase_service.dart';
import '../../core/constants/app_constants.dart';

class ProfileService {
  final SupabaseService _supabase;
  ProfileService(this._supabase);

  Future<UserModel> byId(String id) async => UserModel.fromJson(
    await _supabase.client
        .from(AppConstants.tProfiles)
        .select()
        .eq('id', id)
        .single(),
  );

  Future<UserModel> update(String id, Map<String, dynamic> patch) async =>
      UserModel.fromJson(
        await _supabase.client
            .from(AppConstants.tProfiles)
            .update(patch)
            .eq('id', id)
            .select()
            .single(),
      );
}