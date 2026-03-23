// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'powerup_inventory_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PowerupInventoryModelAdapter extends TypeAdapter<PowerupInventoryModel> {
  @override
  final int typeId = 2;

  @override
  PowerupInventoryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PowerupInventoryModel(
      powerupId: fields[0] as String,
      type: fields[1] as PowerupType,
      quantity: fields[2] as int,
      isUnlocked: fields[3] as bool,
      isSeasonal: fields[4] as bool,
      seasonExpiresAt: fields[5] as DateTime?,
      source: fields[6] as PowerupSource,
      lastUpdatedAt: fields[7] as DateTime,
      gemCostPerUnit: fields[8] as int,
      coinCostPerUnit: fields[9] as int,
    );
  }

  @override
  void write(BinaryWriter writer, PowerupInventoryModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.powerupId)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.quantity)
      ..writeByte(3)
      ..write(obj.isUnlocked)
      ..writeByte(4)
      ..write(obj.isSeasonal)
      ..writeByte(5)
      ..write(obj.seasonExpiresAt)
      ..writeByte(6)
      ..write(obj.source)
      ..writeByte(7)
      ..write(obj.lastUpdatedAt)
      ..writeByte(8)
      ..write(obj.gemCostPerUnit)
      ..writeByte(9)
      ..write(obj.coinCostPerUnit);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PowerupInventoryModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PowerupTypeAdapter extends TypeAdapter<PowerupType> {
  @override
  final int typeId = 10;

  @override
  PowerupType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return PowerupType.undo;
      case 1:
        return PowerupType.teleport;
      default:
        return PowerupType.undo;
    }
  }

  @override
  void write(BinaryWriter writer, PowerupType obj) {
    switch (obj) {
      case PowerupType.undo:
        writer.writeByte(0);
        break;
      case PowerupType.teleport:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PowerupTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PowerupSourceAdapter extends TypeAdapter<PowerupSource> {
  @override
  final int typeId = 11;

  @override
  PowerupSource read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return PowerupSource.purchased;
      case 1:
        return PowerupSource.rewardedAd;
      case 2:
        return PowerupSource.gifted;
      case 3:
        return PowerupSource.seasonal;
      default:
        return PowerupSource.purchased;
    }
  }

  @override
  void write(BinaryWriter writer, PowerupSource obj) {
    switch (obj) {
      case PowerupSource.purchased:
        writer.writeByte(0);
        break;
      case PowerupSource.rewardedAd:
        writer.writeByte(1);
        break;
      case PowerupSource.gifted:
        writer.writeByte(2);
        break;
      case PowerupSource.seasonal:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PowerupSourceAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
