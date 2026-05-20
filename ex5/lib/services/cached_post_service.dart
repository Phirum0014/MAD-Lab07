import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import '../models/post.dart';

class CachedPostService {
  final _box = Hive.box<Post>('paginated_posts');
  int _page = 1;
  bool hasMore = true;

  List<Post> getCached() => _box.values.toList();

  Future<void> loadNextPage() async {
    final response = await http.get(
      Uri.parse(
        'https://jsonplaceholder.typicode.com/posts'
        '?_page=$_page&_limit=10',
      ),
    );

    final List<dynamic> data = jsonDecode(response.body);

    if (data.isEmpty) {
      hasMore = false;
      return;
    }

    for (final e in data) {
      final post = Post.fromJson(e as Map<String, dynamic>);
      await _box.put(post.id, post);
    }

    _page++;
  }

  Future<void> clearAndReset() async {
    await _box.clear();
    _page = 1;
    hasMore = true;
  }
}
