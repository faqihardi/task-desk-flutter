import '../category_model.dart';
import 'supabase_service.dart';
import '../../core/constants/app_constants.dart';

class CategoryService {
  final SupabaseService _supabase;
  CategoryService(this._supabase);

  Future<List<CategoryModel>> active() async {
    final rows = await _supabase.client
        .from(AppConstants.tCategories)
        .select()
        .eq('is_active', true)
        .order('name');
    return rows.map((e) => CategoryModel.fromJson(e)).toList();
  }
}