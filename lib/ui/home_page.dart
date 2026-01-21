
import 'package:flutter/material.dart';
import 'package:giphy_get/giphy_get.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  GiphyClient? _client;
  List<GiphyGif> _gifs = [];
  int _offset = 0;

  // init time method to initialize the API
  @override
  void initState() {
    super.initState();
    _client = GiphyClient(apiKey: "wAD8voVd01oA6UproAG1pWHNJVpBzLiy", randomId: '');
    _textController.addListener(() {
      _search();
    });
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _loadMore();
      }
    });
    _loadTrending();
  }

  // loading initial level content on the starting of the app
  Future<void> _loadTrending({int offset = 0}) async {
    if (_client == null) return;
    final gifs = await _client!.trending(offset: offset);
    setState(() {
      if (offset == 0) {
        _gifs = gifs.data;
      } else {
        _gifs.addAll(gifs.data);
      }
      _offset = offset + gifs.data.length;
    });
  }

  // performing the search operation
  Future<void> _search({int offset = 0}) async {
    if (_client == null || _textController.text.isEmpty) {
      _loadTrending(offset: offset);
      return;
    }
    final gifs = await _client!.search(_textController.text, offset: offset);
    setState(() {
      if (offset == 0) {
        _gifs = gifs.data;
      } else {
        _gifs.addAll(gifs.data);
      }
      _offset = offset + gifs.data.length;
    });
  }

  // load more
  Future<void> _loadMore() async {
    if (_textController.text.isEmpty) {
      await _loadTrending(offset: _offset);
    } else {
      await _search(offset: _offset);
    }
  }

  // Main Screen UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _textController,
          decoration: const InputDecoration(
            hintText: 'Search Giphy...',
            border: InputBorder.none,
          ),
        ),
      ),
      body: GridView.builder(
        controller: _scrollController,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 4.0,
          mainAxisSpacing: 4.0,
        ),
        itemCount: _gifs.length,
        itemBuilder: (context, index) {
          final gif = _gifs[index];
          final imageUrl = gif.images?.fixedWidth?.url;
          if (imageUrl == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return Image.network(
            imageUrl,
            fit: BoxFit.cover,
          );
        },
      ),
    );
  }
}
