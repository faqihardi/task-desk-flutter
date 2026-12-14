import '../models/user_model.dart';
import '../providers/supabase_db_provider.dart';
import '../../core/constants/app_constants.dart';

class ProfileRepository {
  final SupabaseDbProvider _db;
  ProfileRepository(this._db);

  Future<UserModel> byId(String id) async => UserModel.fromJson(
    await _db.client
        .from(AppConstants.tProfiles)
        .select()
        .eq('id', id)
        .single(),
  );

  Future<UserModel> update(String id, Map<String, dynamic> patch) async =>
      UserModel.fromJson(
        await _db.client
            .from(AppConstants.tProfiles)
            .update(patch)
            .eq('id', id)
            .select()
            .single(),
      );
}
