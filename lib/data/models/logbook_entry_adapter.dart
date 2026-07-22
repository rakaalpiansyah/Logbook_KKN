/// Manual Hive [TypeAdapter] for [LogbookEntry].
///
/// Avoids reliance on `hive_generator` / `build_runner` by hand-writing
/// the serialization logic. Registered with [typeId] = 1.
// ignore_for_file: unnecessary_cast

part of 'logbook_entry.dart';

/// Serializes and deserializes [LogbookEntry] objects for Hive storage.
class LogbookEntryAdapter extends TypeAdapter<LogbookEntry> {
  @override
  final int typeId = 1;

  @override
  LogbookEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };

    return LogbookEntry(
      id: fields[0] as String,
      nomor: fields[1] as int,
      tanggal: fields[2] as DateTime,
      kegiatan: fields[3] as String,
      output: fields[4] as String,
      lampiranPath: fields[5] as String?,
      createdAt: fields[6] as DateTime,
      updatedAt: fields[7] as DateTime,
      volume: fields[8] as String? ?? '',
      satuan: fields[9] as String? ?? '',
    );
  }

  @override
  void write(BinaryWriter writer, LogbookEntry obj) {
    writer
      ..writeByte(10) // number of fields
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nomor)
      ..writeByte(2)
      ..write(obj.tanggal)
      ..writeByte(3)
      ..write(obj.kegiatan)
      ..writeByte(4)
      ..write(obj.output)
      ..writeByte(5)
      ..write(obj.lampiranPath)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.updatedAt)
      ..writeByte(8)
      ..write(obj.volume)
      ..writeByte(9)
      ..write(obj.satuan);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LogbookEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
