import 'package:flutter/material.dart';

class VideoFeedPage extends StatefulWidget {
  final String? deepLinkVideoId;
  const VideoFeedPage({super.key, this.deepLinkVideoId});

  @override
  State<VideoFeedPage> createState() => _VideoFeedPageState();
}

class _VideoFeedPageState extends State<VideoFeedPage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold();
  }
}
