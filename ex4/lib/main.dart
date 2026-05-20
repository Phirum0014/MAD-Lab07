import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/post.dart';
import 'screens/post_cache_screen.dart';

void main() async {
  await Hive.initFlutter();
  Hive.registerAdapter(PostAdapter()); // PostAdapter is auto-generated
  await Hive.openBox<Post>('posts');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offline-First Posts',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
      ),
      home: const PostCacheScreen(),
    );
  }
}
