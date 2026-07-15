/// Repository layer for all Hive data operations.
///
/// [LogbookRepository] is the single source of truth for reading and writing
/// [UserProfile] and [LogbookEntry] objects to local Hive boxes.
/// It contains **no** business logic — validation and ID generation belong
/// in the service layer.
library;

import 'package:hive/hive.dart';

import 'package:logbook/core/constants.dart';
import 'package:logbook/data/models/logbook_entry.dart';
import 'package:logbook/data/models/user_profile.dart';

/// Provides CRUD operations against the local Hive database.
class LogbookRepository {
  // ---------------------------------------------------------------------------
  // Profile methods
  // ---------------------------------------------------------------------------

  /// Returns the Hive box that stores [UserProfile] objects.
  Box<UserProfile> get _profileBox =>
      Hive.box<UserProfile>(AppConstants.profileBox);

  /// Returns the Hive box that stores [LogbookEntry] objects.
  Box<LogbookEntry> get _entryBox =>
      Hive.box<LogbookEntry>(AppConstants.logbookBox);

  /// Persists a [UserProfile] using its [UserProfile.id] as the Hive key.
  ///
  /// If a profile with the same ID already exists it will be overwritten.
  Future<void> saveProfile(UserProfile profile) async {
    await _profileBox.put(profile.id, profile);
  }

  /// Returns the first (and typically only) [UserProfile] in the box,
  /// or `null` if no profile has been saved yet.
  UserProfile? getProfile() {
    if (_profileBox.isEmpty) return null;
    return _profileBox.values.first;
  }

  /// Deletes the [UserProfile] identified by [id].
  Future<void> deleteProfile(String id) async {
    await _profileBox.delete(id);
  }

  // ---------------------------------------------------------------------------
  // Logbook Entry methods
  // ---------------------------------------------------------------------------

  /// Adds a new [LogbookEntry] using its [LogbookEntry.id] as the Hive key.
  Future<void> addEntry(LogbookEntry entry) async {
    await _entryBox.put(entry.id, entry);
  }

  /// Replaces an existing [LogbookEntry] in-place.
  ///
  /// The entry is matched by [LogbookEntry.id]; if no entry with that ID
  /// exists a new one will be created.
  Future<void> updateEntry(LogbookEntry entry) async {
    await _entryBox.put(entry.id, entry);
  }

  /// Removes the [LogbookEntry] identified by [id] from the box.
  Future<void> deleteEntry(String id) async {
    await _entryBox.delete(id);
  }

  /// Retrieves a single [LogbookEntry] by [id], or `null` if not found.
  LogbookEntry? getEntry(String id) {
    return _entryBox.get(id);
  }

  /// Returns every [LogbookEntry] in the box, sorted by [LogbookEntry.nomor]
  /// in **ascending** order.
  List<LogbookEntry> getAllEntries() {
    final entries = _entryBox.values.toList();
    entries.sort((a, b) => a.nomor.compareTo(b.nomor));
    return entries;
  }

  /// Calculates the next sequential entry number.
  ///
  /// Returns `max(nomor) + 1` across all stored entries, or `1` when the box
  /// is empty.
  int getNextEntryNumber() {
    if (_entryBox.isEmpty) return 1;

    final maxNomor = _entryBox.values
        .map((e) => e.nomor)
        .reduce((a, b) => a > b ? a : b);

    return maxNomor + 1;
  }
}
