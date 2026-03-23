// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PlayerModelAdapter extends TypeAdapter<PlayerModel> {
  @override
  final int typeId = 0;

  @override
  PlayerModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PlayerModel(
      uid: fields[0] as String,
      displayName: fields[1] as String,
      avatarIndex: fields[2] as int,
      createdAt: fields[3] as DateTime,
      lastActiveAt: fields[4] as DateTime,
      gems: fields[5] as int,
      coins: fields[6] as int,
      currentKeys: fields[7] as int,
      keyCapacityUpgradeTier: fields[8] as int,
      keyRefillUpgradeTier: fields[9] as int,
      lastKeyRefillAt: fields[10] as DateTime,
      fcmToken: fields[20] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, PlayerModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.uid)
      ..writeByte(1)
      ..write(obj.displayName)
      ..writeByte(2)
      ..write(obj.avatarIndex)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.lastActiveAt)
      ..writeByte(5)
      ..write(obj.gems)
      ..writeByte(6)
      ..write(obj.coins)
      ..writeByte(7)
      ..write(obj.currentKeys)
      ..writeByte(8)
      ..write(obj.keyCapacityUpgradeTier)
      ..writeByte(9)
      ..write(obj.keyRefillUpgradeTier)
      ..writeByte(10)
      ..write(obj.lastKeyRefillAt)
      ..writeByte(20)
      ..write(obj.fcmToken);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlayerModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
