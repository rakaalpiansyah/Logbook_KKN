/// Data model representing a KKN student's profile.
///
/// Stored locally using Hive with [typeId] = 0.
/// Contains all student identification and KKN placement information
/// needed for logbook entries and PDF export.
library;

import 'package:hive/hive.dart';

part 'user_profile_adapter.dart';

/// A student's KKN profile persisted via Hive.
///
/// Fields map directly to the PDF cover page:
/// - [nama] / [nim] → student identity
/// - [kelompok] / [fakultas] / [programStudi] → academic info
/// - [lokasiKkn] / [dosenPembimbing] → KKN placement details
@HiveType(typeId: 0)
class UserProfile extends HiveObject {
  /// Unique identifier (UUID v4).
  @HiveField(0)
  final String id;

  /// Nama lengkap mahasiswa (student's full name).
  @HiveField(1)
  final String nama;

  /// Nomor Induk Mahasiswa (student ID number).
  @HiveField(2)
  final String nim;

  /// Nomor kelompok KKN (KKN group number).
  @HiveField(3)
  final String kelompok;

  /// Fakultas (faculty name).
  @HiveField(4)
  final String fakultas;

  /// Program studi (study program / major).
  @HiveField(5)
  final String programStudi;

  /// Lokasi penempatan KKN (KKN location/village).
  @HiveField(6)
  final String lokasiKkn;

  /// Nama dosen pembimbing lapangan (field supervisor).
  @HiveField(7)
  final String dosenPembimbing;

  /// Timestamp when this profile was first created.
  @HiveField(8)
  final DateTime createdAt;

  /// Timestamp of the most recent update to this profile.
  @HiveField(9)
  final DateTime updatedAt;

  /// Creates a new [UserProfile] instance.
  UserProfile({
    required this.id,
    required this.nama,
    required this.nim,
    required this.kelompok,
    required this.fakultas,
    required this.programStudi,
    required this.lokasiKkn,
    required this.dosenPembimbing,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Returns a copy of this profile with the given fields replaced.
  ///
  /// Automatically bumps [updatedAt] to [DateTime.now] unless explicitly
  /// overridden.
  ///
  /// ```dart
  /// final updated = profile.copyWith(nama: 'New Name');
  /// ```
  UserProfile copyWith({
    String? id,
    String? nama,
    String? nim,
    String? kelompok,
    String? fakultas,
    String? programStudi,
    String? lokasiKkn,
    String? dosenPembimbing,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      nim: nim ?? this.nim,
      kelompok: kelompok ?? this.kelompok,
      fakultas: fakultas ?? this.fakultas,
      programStudi: programStudi ?? this.programStudi,
      lokasiKkn: lokasiKkn ?? this.lokasiKkn,
      dosenPembimbing: dosenPembimbing ?? this.dosenPembimbing,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'UserProfile(id: $id, nama: $nama, nim: $nim, '
        'kelompok: $kelompok, fakultas: $fakultas, '
        'programStudi: $programStudi, lokasiKkn: $lokasiKkn, '
        'dosenPembimbing: $dosenPembimbing)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserProfile && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
