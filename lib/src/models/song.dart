import 'package:hive/hive.dart';

part 'song.g.dart';

@HiveType(typeId: 0)
class Song extends HiveObject {
  @HiveField(0)
  late String r2Key;

  @HiveField(1)
  late String title;

  @HiveField(2)
  late String artist;

  @HiveField(3)
  late int duration; // in seconds

  @HiveField(4)
  late int size; // in bytes
  
  @HiveField(5)
  bool isFavourite = false;
  
  @HiveField(6)
  DateTime? addedAt;
  
  @HiveField(7)
  String? offlinePath;
  
  @HiveField(8)
  String? albumArtUrl;

  @HiveField(9)
  List<String> moods = [];
}
