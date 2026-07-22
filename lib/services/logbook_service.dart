/// Business-logic layer for the Logbook KKN application.
///
/// [LogbookService] sits between the UI and [LogbookRepository]. It is
/// responsible for:
/// * **Validation** — ensuring required fields are present and non-empty.
/// * **ID generation** — assigning UUIDs to new entities.
/// * **Auto-numbering** — assigning sequential `nomor` values to entries.
///
/// All validation failures are reported via [LogbookException].
library;

import 'package:uuid/uuid.dart';

import 'package:logbook/data/models/logbook_entry.dart';
import 'package:logbook/data/models/user_profile.dart';
import 'package:logbook/data/repositories/logbook_repository.dart';

// ---------------------------------------------------------------------------
// Custom exception
// ---------------------------------------------------------------------------

/// Thrown when a business-rule validation fails inside [LogbookService].
class LogbookException implements Exception {
  /// Human-readable description of what went wrong.
  final String message;

  const LogbookException(this.message);

  @override
  String toString() => 'LogbookException: $message';
}

// ---------------------------------------------------------------------------
// Service
// ---------------------------------------------------------------------------

/// Orchestrates business logic for user profiles and logbook entries.
class LogbookService {
  /// Creates a [LogbookService] backed by the given [repository].
  LogbookService(this._repository);

  final LogbookRepository _repository;

  /// Shared UUID generator.
  static const _uuid = Uuid();

  // -------------------------------------------------------------------------
  // Profile
  // -------------------------------------------------------------------------

  /// Saves (creates or updates) the user profile after validating that every
  /// field is non-empty.
  ///
  /// If a profile already exists it will be updated in-place (preserving its
  /// original `id` and `createdAt`). Otherwise a brand-new profile is created.
  ///
  /// Throws [LogbookException] if any required field is blank.
  Future<void> saveProfile({
    required String nama,
    required String nim,
    required String kelompok,
    required String fakultas,
    required String programStudi,
    required String lokasiKkn,
    required String dosenPembimbing,
    String dusunRtRw = '',
    String desa = '',
    String kecamatan = '',
    String namaKetua = '',
    String nimKetua = '',
    String nipDpl = '',
  }) async {
    // --- Validation ---
    if (nama.trim().isEmpty) {
      throw const LogbookException('Nama tidak boleh kosong.');
    }
    if (nim.trim().isEmpty) {
      throw const LogbookException('NIM tidak boleh kosong.');
    }
    if (kelompok.trim().isEmpty) {
      throw const LogbookException('Kelompok tidak boleh kosong.');
    }
    if (fakultas.trim().isEmpty) {
      throw const LogbookException('Fakultas tidak boleh kosong.');
    }
    if (programStudi.trim().isEmpty) {
      throw const LogbookException('Program Studi tidak boleh kosong.');
    }
    if (lokasiKkn.trim().isEmpty) {
      throw const LogbookException('Lokasi KKN tidak boleh kosong.');
    }
    if (dosenPembimbing.trim().isEmpty) {
      throw const LogbookException('Dosen Pembimbing tidak boleh kosong.');
    }

    // --- Create or update ---
    final existing = _repository.getProfile();
    final now = DateTime.now();

    final profile = UserProfile(
      id: existing?.id ?? _uuid.v4(),
      nama: nama.trim(),
      nim: nim.trim(),
      kelompok: kelompok.trim(),
      fakultas: fakultas.trim(),
      programStudi: programStudi.trim(),
      lokasiKkn: lokasiKkn.trim(),
      dosenPembimbing: dosenPembimbing.trim(),
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
      dusunRtRw: dusunRtRw.trim(),
      desa: desa.trim(),
      kecamatan: kecamatan.trim(),
      namaKetua: namaKetua.trim(),
      nimKetua: nimKetua.trim(),
      nipDpl: nipDpl.trim(),
    );

    await _repository.saveProfile(profile);
  }

  /// Returns the currently stored [UserProfile], or `null` if none exists.
  UserProfile? getProfile() => _repository.getProfile();

  // -------------------------------------------------------------------------
  // Logbook entries
  // -------------------------------------------------------------------------

  /// Adds a new logbook entry after validation.
  ///
  /// The entry's `nomor` is auto-assigned using the repository's
  /// [LogbookRepository.getNextEntryNumber].
  ///
  /// Throws [LogbookException] when [kegiatan] or [output] is empty.
  Future<void> addEntry({
    required DateTime tanggal,
    required String kegiatan,
    required String output,
    String? lampiranPath,
    String volume = '',
    String satuan = '',
  }) async {
    _validateEntryFields(kegiatan: kegiatan, output: output);

    final now = DateTime.now();

    final entry = LogbookEntry(
      id: _uuid.v4(),
      nomor: _repository.getNextEntryNumber(),
      tanggal: tanggal,
      kegiatan: kegiatan.trim(),
      output: output.trim(),
      lampiranPath: lampiranPath,
      createdAt: now,
      updatedAt: now,
      volume: volume.trim(),
      satuan: satuan.trim(),
    );

    await _repository.addEntry(entry);
  }

  /// Updates an existing logbook entry identified by [id].
  ///
  /// All mutable fields ([tanggal], [kegiatan], [output], [lampiranPath]) are
  /// replaced while `id`, `nomor`, and `createdAt` are preserved.
  ///
  /// Throws [LogbookException] when [kegiatan] or [output] is empty, or when
  /// no entry with [id] exists.
  Future<void> updateEntry({
    required String id,
    required DateTime tanggal,
    required String kegiatan,
    required String output,
    String? lampiranPath,
    String volume = '',
    String satuan = '',
  }) async {
    _validateEntryFields(kegiatan: kegiatan, output: output);

    final existing = _repository.getEntry(id);
    if (existing == null) {
      throw LogbookException('Entry dengan ID "$id" tidak ditemukan.');
    }

    final updated = LogbookEntry(
      id: existing.id,
      nomor: existing.nomor,
      tanggal: tanggal,
      kegiatan: kegiatan.trim(),
      output: output.trim(),
      lampiranPath: lampiranPath,
      createdAt: existing.createdAt,
      updatedAt: DateTime.now(),
      volume: volume.trim(),
      satuan: satuan.trim(),
    );

    await _repository.updateEntry(updated);
  }

  /// Deletes the entry identified by [id].
  Future<void> deleteEntry(String id) async {
    await _repository.deleteEntry(id);
  }

  /// Returns all logbook entries sorted by `nomor` ascending.
  List<LogbookEntry> getAllEntries() => _repository.getAllEntries();

  /// Returns a single entry by [id], or `null` if not found.
  LogbookEntry? getEntry(String id) => _repository.getEntry(id);

  // -------------------------------------------------------------------------
  // Private helpers
  // -------------------------------------------------------------------------

  /// Validates that [kegiatan] and [output] are non-empty.
  void _validateEntryFields({
    required String kegiatan,
    required String output,
  }) {
    if (kegiatan.trim().isEmpty) {
      throw const LogbookException('Kegiatan tidak boleh kosong.');
    }
    if (output.trim().isEmpty) {
      throw const LogbookException('Output tidak boleh kosong.');
    }
  }
}
