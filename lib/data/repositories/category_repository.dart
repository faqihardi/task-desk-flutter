import '../models/category_model.dart';
import '../providers/supabase_db_provider.dart';
import '../../core/constants/app_constants.dart';

class CategoryRepository {
  final SupabaseDbProvider _db;
  CategoryRepository(this._db);
  Future<List<CategoryModel>> active() async {
    final rows = await _db.client
        .from(AppConstants.tCategories)
        .select()
        .eq('is_active', true)
        .order('name');
    return rows.map((e) => CategoryModel.fromJson(e)).toList();
  }
}
