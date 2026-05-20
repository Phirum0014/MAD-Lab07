import 'package:hive/hive.dart';

part 'post.g.dart'; // generated — run: dart run build_runner build --delete-conflicting-outputs

@HiveType(typeId: 0)
class Post extends HiveObject {
  @HiveField(0) late int    id;
  @HiveField(1) late String title;
  @HiveField(2) late String body;

  Post();

  factory Post.fromJson(Map<String, dynamic> json) => Post()
    ..id    = json['id']    as int
    ..title = json['title'] as String
    ..body  = json['body']  as String;
}
