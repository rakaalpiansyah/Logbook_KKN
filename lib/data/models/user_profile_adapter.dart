/// Manual Hive [TypeAdapter] for [UserProfile].
///
/// Avoids reliance on `hive_generator` / `build_runner` by hand-writing
/// the serialization logic. Registered with [typeId] = 0.
// ignore_for_file: unnecessary_cast

part of 'user_profile.dart';

/// Serializes and deserializes [UserProfile] objects for Hive storage.
class UserProfileAdapter extends TypeAdapter<UserProfile> {
  @override
  final int typeId = 0;

  @override
  UserProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };

    return UserProfile(
      id: fields[0] as String,
      nama: fields[1] as String,
      nim: fields[2] as String,
      kelompok: fields[3] as String,
      fakultas: fields[4] as String,
      programStudi: fields[5] as String,
      lokasiKkn: fields[6] as String,
      dosenPembimbing: fields[7] as String,
      createdAt: fields[8] as DateTime,
      updatedAt: fields[9] as DateTime,
      dusunRtRw: fields[10] as String? ?? '',
      desa: fields[11] as String? ?? '',
      kecamatan: fields[12] as String? ?? '',
      namaKetua: fields[13] as String? ?? '',
      nimKetua: fields[14] as String? ?? '',
      nipDpl: fields[15] as String? ?? '',
    );
  }

  @override
  void write(BinaryWriter writer, UserProfile obj) {
    writer
      ..writeByte(16) // number of fields
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nama)
      ..writeByte(2)
      ..write(obj.nim)
      ..writeByte(3)
      ..write(obj.kelompok)
      ..writeByte(4)
      ..write(obj.fakultas)
      ..writeByte(5)
      ..write(obj.programStudi)
      ..writeByte(6)
      ..write(obj.lokasiKkn)
      ..writeByte(7)
      ..write(obj.dosenPembimbing)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.updatedAt)
      ..writeByte(10)
      ..write(obj.dusunRtRw)
      ..writeByte(11)
      ..write(obj.desa)
      ..writeByte(12)
      ..write(obj.kecamatan)
      ..writeByte(13)
      ..write(obj.namaKetua)
      ..writeByte(14)
      ..write(obj.nimKetua)
      ..writeByte(15)
      ..write(obj.nipDpl);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
