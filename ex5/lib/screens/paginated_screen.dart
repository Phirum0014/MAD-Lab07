import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/cached_post_service.dart';

class PaginatedScreen extends StatefulWidget {
  const PaginatedScreen({super.key});

  @override
  State<PaginatedScreen> createState() => _PaginatedScreenState();
}

class _PaginatedScreenState extends State<PaginatedScreen> {
  final _service = CachedPostService();
  final _scrollCtrl = ScrollController();

  List<Post> _posts = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();

    setState(() => _posts = _service.getCached());

    if (_posts.isEmpty) _loadMore();

    _scrollCtrl.addListener(() {
      final pos = _scrollCtrl.position;
      if (pos.pixels >= pos.maxScrollExtent - 200 &&
          !_loading &&
          _service.hasMore) {
        _loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadMore() async {
    setState(() => _loading = true);
    await _service.loadNextPage();
    setState(() {
      _posts = _service.getCached();
      _loading = false;
    });
  }

  Future<void> _reset() async {
    await _service.clearAndReset();
    setState(() => _posts = []);
    _loadMore();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Clear cache & reload',
            onPressed: _reset,
          ),
        ],
      ),
      body: ListView.builder(
        controller: _scrollCtrl,
        itemCount: _posts.length + 1,
        itemBuilder: (_, i) {
          if (i < _posts.length) {
            final post = _posts[i];
            return ListTile(
              leading: CircleAvatar(child: Text('${post.id}')),
              title: Text(
                post.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                post.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }

          if (_loading) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (!_service.hasMore) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No more posts',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
