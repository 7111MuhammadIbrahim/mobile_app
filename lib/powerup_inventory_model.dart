import 'package:hive_flutter/hive_flutter.dart';

part 'powerup_inventory_model.g.dart';

@HiveType(typeId: 10)
enum PowerupType {
  @HiveField(0)
  undo,

  @HiveField(1)
  teleport,
}

@HiveType(typeId: 11)
enum PowerupSource {
  @HiveField(0)
  purchased,

  @HiveField(1)
  rewardedAd,

  @HiveField(2)
  gifted,

  @HiveField(3)
  seasonal,
}

@HiveType(typeId: 2)
class PowerupInventoryModel extends HiveObject {
  @HiveField(0)
  String powerupId;

  @HiveField(1)
  PowerupType type;

  @HiveField(2)
  int quantity;

  @HiveField(3)
  bool isUnlocked;

  @HiveField(4)
  bool isSeasonal;

  @HiveField(5)
  DateTime? seasonExpiresAt;

  @HiveField(6)
  PowerupSource source;

  @HiveField(7)
  DateTime lastUpdatedAt;

  @HiveField(8)
  int gemCostPerUnit;

  @HiveField(9)
  int coinCostPerUnit;

  // Next new field starts at 20.

  PowerupInventoryModel({
    required this.powerupId,
    required this.type,
    this.quantity = 0,
    this.isUnlocked = true,
    this.isSeasonal = false,
    this.seasonExpiresAt,
    this.source = PowerupSource.purchased,
    required this.lastUpdatedAt,
    this.gemCostPerUnit = 0,
    this.coinCostPerUnit = 0,
  });

  bool get isAvailable {
    if (!isUnlocked || quantity <= 0) return false;
    if (isSeasonal && seasonExpiresAt != null) {
      return DateTime.now().isBefore(seasonExpiresAt!);
    }
    return true;
  }

  /// Creates a copy of this model with specified fields replaced by new values.
  PowerupInventoryModel copyWith({
    String? powerupId,
    PowerupType? type,
    int? quantity,
    bool? isUnlocked,
    bool? isSeasonal,
    DateTime? seasonExpiresAt,
    PowerupSource? source,
    DateTime? lastUpdatedAt,
    int? gemCostPerUnit,
    int? coinCostPerUnit,
  }) {
    return PowerupInventoryModel(
      powerupId: powerupId ?? this.powerupId,
      type: type ?? this.type,
      quantity: quantity ?? this.quantity,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      isSeasonal: isSeasonal ?? this.isSeasonal,
      seasonExpiresAt: seasonExpiresAt ?? this.seasonExpiresAt,
      source: source ?? this.source,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
      gemCostPerUnit: gemCostPerUnit ?? this.gemCostPerUnit,
      coinCostPerUnit: coinCostPerUnit ?? this.coinCostPerUnit,
    );
  }
}
