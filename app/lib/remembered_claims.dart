import 'package:shared_preferences/shared_preferences.dart';

/// The claim ids this phone remembers, in the order they were added. The list lives in
/// `shared_preferences`, and the old single `claim_id` becomes its first item on the first
/// read.
class RememberedClaims {
  static const _key = 'claim_ids';
  static const _oldKey = 'claim_id';

  /// The remembered ids, oldest first. The old single id becomes the first item, and the old
  /// key is removed.
  Future<List<String>> ids() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_key);
    if (ids != null) {
      await prefs.remove(_oldKey);
      return ids;
    }
    final old = prefs.getString(_oldKey);
    if (old == null) return const [];
    await prefs.setStringList(_key, [old]);
    await prefs.remove(_oldKey);
    return [old];
  }

  /// Adds [id] once, at the end of the list.
  Future<void> add(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = await this.ids();
    if (ids.contains(id)) return;
    await prefs.setStringList(_key, [...ids, id]);
  }

  /// Removes [id] and leaves the rest as they were.
  Future<void> remove(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = await this.ids();
    await prefs.setStringList(_key, [
      for (final remembered in ids)
        if (remembered != id) remembered,
    ]);
  }
}
