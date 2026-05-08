// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'song.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SongAdapter extends TypeAdapter<Song> {
  @override
  final int typeId = 0;

  @override
  Song read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Song()
      ..r2Key = fields[0] as String
      ..title = fields[1] as String
      ..artist = fields[2] as String
      ..duration = fields[3] as int
      ..size = fields[4] as int
      ..isFavourite = fields[5] as bool
      ..addedAt = fields[6] as DateTime?
      ..offlinePath = fields[7] as String?
      ..albumArtUrl = fields[8] as String?
      ..moods = (fields[9] as List).cast<String>();
  }

  @override
  void write(BinaryWriter writer, Song obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.r2Key)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.artist)
      ..writeByte(3)
      ..write(obj.duration)
      ..writeByte(4)
      ..write(obj.size)
      ..writeByte(5)
      ..write(obj.isFavourite)
      ..writeByte(6)
      ..write(obj.addedAt)
      ..writeByte(7)
      ..write(obj.offlinePath)
      ..writeByte(8)
      ..write(obj.albumArtUrl)
      ..writeByte(9)
      ..write(obj.moods);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SongAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
