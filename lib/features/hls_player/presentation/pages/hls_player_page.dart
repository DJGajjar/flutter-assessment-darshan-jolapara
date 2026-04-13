import 'dart:async';
import 'package:flutter/material.dart';

class HlsPlayerPage extends StatefulWidget {
  final String streamUrl;
  final String title;

  const HlsPlayerPage({
    super.key,
    required this.streamUrl,
    required this.title,
  });

  @override
  State<HlsPlayerPage> createState() => _HlsPlayerPageState();
}

class _HlsPlayerPageState extends State<HlsPlayerPage>
    with WidgetsBindingObserver {
  @override
  Widget build(BuildContext context) {
    return Scaffold();
  }
}
