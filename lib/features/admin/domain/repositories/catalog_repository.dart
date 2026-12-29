import 'package:vow/core/result/result.dart';
import 'package:vow/features/admin/domain/entities/catalog.dart';

/// Categories and badges, those that are switched off included (BR-22). Streams
/// are live and fail with a `Failure`.
abstract interface class CatalogRepository {
  Stream<List<CategoryDraft>> watchCategories();

  Stream<List<BadgeDraft>> watchBadges();

  /// Fails with a `ConflictFailure` if [isNew] and the slug is taken.
  Future<Result<void>> saveCategory(CategoryDraft draft, {required bool isNew});

  /// The same; the condition of an existing one is left as it is (BR-23).
  Future<Result<void>> saveBadge(BadgeDraft draft, {required bool isNew});
}
