import '../../../../core/database/database_service.dart';
import '../../domain/entities/app_user.dart';

/// Persists the first Google account that signs in on this device, which then
/// becomes the only account allowed to use the app.
class DeviceOwnerLocalDataSource {
  const DeviceOwnerLocalDataSource(this._db);

  final DatabaseService _db;

  Future<String?> getOwnerEmail() async {
    final rows = await _db.query(DatabaseService.deviceOwnerTable, limit: 1);
    if (rows.isEmpty) return null;
    return rows.first['email'] as String;
  }

  Future<void> saveOwner(AppUser user) async {
    await _db.insert(DatabaseService.deviceOwnerTable, {
      'uid': user.uid,
      'email': user.email,
      'display_name': user.displayName,
      'photo_url': user.photoUrl,
      'registered_at': DateTime.now().toIso8601String(),
    });
  }
}
