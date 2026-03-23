import 'package:hive_flutter/hive_flutter.dart';

part 'player_model.g.dart';

@HiveType(typeId: 0)
class PlayerModel extends HiveObject {
  @HiveField(0)
  String uid;

  @HiveField(1)
  String displayName;

  @HiveField(2)
  int avatarIndex;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  DateTime lastActiveAt;

  @HiveField(5)
  int gems;

  @HiveField(6)
  int coins;

  @HiveField(7)
  int currentKeys;

  @HiveField(8)
  int keyCapacityUpgradeTier;

  @HiveField(9)
  int keyRefillUpgradeTier;

  @HiveField(10)
  DateTime lastKeyRefillAt;

  // Reserve 11–19 intentionally unused.
  // Next new field starts at 20.
  @HiveField(20)
  String? fcmToken;

  PlayerModel({
    required this.uid,
    required this.displayName,
    this.avatarIndex = 0,
    required this.createdAt,
    required this.lastActiveAt,
    this.gems = 20,
    this.coins = 0,
    this.currentKeys = 5,
    this.keyCapacityUpgradeTier = 0,
    this.keyRefillUpgradeTier = 0,
    required this.lastKeyRefillAt,
    this.fcmToken,
  });

  factory PlayerModel.newGuest({required String uid}) {
    final now = DateTime.now();
    return PlayerModel(
      uid: uid,
      displayName: 'Guest',
      createdAt: now,
      lastActiveAt: now,
      lastKeyRefillAt: now,
    );
  }
}
