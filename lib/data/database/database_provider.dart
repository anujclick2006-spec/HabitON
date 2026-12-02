import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:habit_on/data/database/app_database.dart';

/// Singleton [AppDatabase] provider backed by persistent local SQLite storage.
final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>((
  Ref ref,
) {
  final AppDatabase db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
