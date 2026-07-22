/// Data model representing a single KKN logbook entry.
///
/// Stored locally using Hive with [typeId] = 1.
/// Each entry records one day's activity, its output/results,
/// and an optional photo attachment path.
library;

import 'package:hive/hive.dart';

part 'logbook_entry_adapter.dart';

/// A single logbook entry persisted via Hive.
///
/// Maps directly to one row in the PDF export table:
/// | No | Tanggal | Kegiatan | Output | Lampiran |
@HiveType(typeId: 1)
class LogbookEntry extends HiveObject {
  /// Unique identifier (UUID v4).
  @HiveField(0)
  final String id;

  /// Sequential entry number (nomor urut).
  @HiveField(1)
  final int nomor;

  /// Tanggal kegiatan (date the activity took place).
  @HiveField(2)
  final DateTime tanggal;

  /// Deskripsi kegiatan (activity description).
  @HiveField(3)
  final String kegiatan;

  /// Output atau hasil kegiatan (activity result / deliverable).
  @HiveField(4)
  final String output;

  /// Path ke file lampiran foto (optional photo attachment path).
  ///
  /// Null if no photo was attached. Stores the absolute or relative
  /// path to the image file on device storage.
  @HiveField(5)
  final String? lampiranPath;

  /// Timestamp when this entry was first created.
  @HiveField(6)
  final DateTime createdAt;

  /// Timestamp of the most recent update to this entry.
  @HiveField(7)
  final DateTime updatedAt;

  @HiveField(8, defaultValue: '')
  final String volume;

  @HiveField(9, defaultValue: '')
  final String satuan;

  /// Creates a new [LogbookEntry] instance.
  LogbookEntry({
    required this.id,
    required this.nomor,
    required this.tanggal,
    required this.kegiatan,
    required this.output,
    this.lampiranPath,
    required this.createdAt,
    required this.updatedAt,
    this.volume = '',
    this.satuan = '',
  });

  /// Whether this entry has a photo attachment.
  bool get hasLampiran => lampiranPath != null && lampiranPath!.isNotEmpty;

  /// Returns a copy of this entry with the given fields replaced.
  ///
  /// Automatically bumps [updatedAt] to [DateTime.now] unless explicitly
  /// overridden.
  ///
  /// ```dart
  /// final updated = entry.copyWith(kegiatan: 'Updated activity');
  /// ```
  LogbookEntry copyWith({
    String? id,
    int? nomor,
    DateTime? tanggal,
    String? kegiatan,
    String? output,
    String? lampiranPath,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool clearLampiran = false,
    String? volume,
    String? satuan,
  }) {
    return LogbookEntry(
      id: id ?? this.id,
      nomor: nomor ?? this.nomor,
      tanggal: tanggal ?? this.tanggal,
      kegiatan: kegiatan ?? this.kegiatan,
      output: output ?? this.output,
      lampiranPath:
          clearLampiran ? null : (lampiranPath ?? this.lampiranPath),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      volume: volume ?? this.volume,
      satuan: satuan ?? this.satuan,
    );
  }

  @override
  String toString() {
    return 'LogbookEntry(id: $id, nomor: $nomor, tanggal: $tanggal, '
        'kegiatan: $kegiatan, output: $output, '
        'lampiranPath: $lampiranPath, volume: $volume, satuan: $satuan)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LogbookEntry && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
