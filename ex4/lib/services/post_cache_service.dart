import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import '../models/post.dart';

class PostCacheService {
  Box<Post> get _box => Hive.box<Post>('posts');

  // TODO 1 — Return cached posts instantly (synchronous, no spinner needed)
  List<Post> getCachedPosts() => _box.values.toList();

  // TODO 2 — Fetch 30 posts from API and store each with box.put(post.id, post)
  //           Returns count of new/updated items
  Future<int> syncPosts() async {
    final response = await http.get(
      Uri.parse('https://jsonplaceholder.typicode.com/posts?_limit=30'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch posts: ${response.statusCode}');
    }

    final List<dynamic> data = jsonDecode(response.body);
    final posts = data
        .map((e) => Post.fromJson(e as Map<String, dynamic>))
        .toList();

    for (final post in posts) {
      await _box.put(post.id, post); // keyed by id — overwrites duplicates
    }

    return posts.length;
  }

  // TODO 3 — Wipe all cached posts
  Future<void> clearCache() => _box.clear();
}
