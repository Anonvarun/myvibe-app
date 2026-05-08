import 'package:hive/hive.dart';

part 'mood.g.dart';

@HiveType(typeId: 1)
class Mood extends HiveObject {
  @HiveField(0)
  late String name;
  
  @HiveField(1)
  String? emoji;
}
