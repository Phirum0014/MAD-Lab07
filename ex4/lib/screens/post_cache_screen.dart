import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/post_cache_service.dart';

class PostCacheScreen extends StatefulWidget {
  const PostCacheScreen({super.key});

  @override
  State<PostCacheScreen> createState() => _PostCacheScreenState();
}

class _PostCacheScreenState extends State<PostCacheScreen> {
  final _service = PostCacheService();

  List<Post> _posts   = [];
  bool       _syncing = false;
  String     _syncInfo = '';

  @override
  void initState() {
    super.initState();

    // TODO 4a — Show cached posts immediately, no waiting
    setState(() => _posts = _service.getCachedPosts());

    // TODO 4b — Sync in background; show badge while running, update after
    _doSync();
  }

  Future<void> _doSync() async {
    setState(() {
      _syncing  = true;
      _syncInfo = 'Syncing…';
    });

    try {
      final count = await _service.syncPosts();
      setState(() {
        _posts    = _service.getCachedPosts(); // refresh list from box
        _syncInfo = 'Synced $count posts';
      });
    } catch (e) {
      setState(() => _syncInfo = 'Sync failed');
    } finally {
      setState(() => _syncing = false);
    }
  }

  // TODO 5 — Pull-to-refresh calls _doSync() again
  Future<void> _onRefresh() => _doSync();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts'),
        actions: [
          // Spinner while syncing
          if (_syncing)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          // Badge after sync completes
          else if (_syncInfo.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Chip(
                  label: Text(
                    _syncInfo,
                    style: const TextStyle(fontSize: 11),
                  ),
                  backgroundColor: Colors.green.shade100,
                ),
              ),
            ),
        ],
      ),
      // TODO 5 — RefreshIndicator wraps the scrollable content
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: _posts.isEmpty
            ? const Center(
                child: Text('No posts cached yet — pull to refresh'),
              )
            : ListView.builder(
                itemCount: _posts.length,
                itemBuilder: (_, i) {
                  final post = _posts[i];
                  return ListTile(
                    leading: CircleAvatar(
                      child: Text('${post.id}'),
                    ),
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
                },
              ),
      ),
    );
  }
}
