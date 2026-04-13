class MockData {
  static List<Map<String, dynamic>> get videos => [
        {
          'id': 'v1',
          'url':
              'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
          // Stable red-toned thumbnail for @alex_travels
          'thumbnail': 'https://picsum.photos/id/10/400/700',
          'username': '@alex_travels',
          'caption': 'Sunset at the Himalayas 🏔️ #travel #nature #mountains',
          'likes': 12400,
          'comments': 342,
          'shares': 89,
          'isLiked': false,
          'tags': ['Travel', 'Nature'],
        },
        {
          'id': 'v2',
          'url':
              'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
          // Stable green-toned thumbnail for @foodie_raj
          'thumbnail': 'https://picsum.photos/id/20/400/700',
          'username': '@foodie_raj',
          'caption': 'Making the perfect biryani 🍛 #food #cooking #indian',
          'likes': 8900,
          'comments': 210,
          'shares': 55,
          'isLiked': false,
          'tags': ['Food'],
        },
        {
          'id': 'v3',
          'url':
              'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
          // Stable blue-toned thumbnail for @tech_insider
          'thumbnail': 'https://picsum.photos/id/30/400/700',
          'username': '@tech_insider',
          'caption': 'Flutter vs React Native in 2024 🤔 #tech #flutter #dev',
          'likes': 23100,
          'comments': 891,
          'shares': 340,
          'isLiked': true,
          'tags': ['Tech'],
        },
        {
          'id': 'v4',
          'url':
              'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
          // Stable orange thumbnail for @sports_world
          'thumbnail': 'https://picsum.photos/id/40/400/700',
          'username': '@sports_world',
          'caption': 'Epic basketball highlights! 🏀 #sport #basketball #nba',
          'likes': 45200,
          'comments': 1240,
          'shares': 780,
          'isLiked': false,
          'tags': ['Sport'],
        },
        {
          'id': 'v5',
          'url':
              'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
          // Stable purple thumbnail for @music_beats
          'thumbnail': 'https://picsum.photos/id/50/400/700',
          'username': '@music_beats',
          'caption': 'New beat dropped 🎵 #music #hiphop #vibes',
          'likes': 67800,
          'comments': 2100,
          'shares': 1200,
          'isLiked': false,
          'tags': ['Music'],
        },
      ];

  // ─────────────────────────────────────────────────────────────────────────
  // Images: Use /id/N/ format — each ID always returns the EXACT same image
  // ─────────────────────────────────────────────────────────────────────────
  static List<Map<String, dynamic>> get images => List.generate(
        20,
        (i) {
          // Stable IDs: 100, 101, 102... — each always returns the same photo
          final imageId = 100 + i;
          return {
            'id': 'img_$i',
            'url':
                'https://picsum.photos/id/$imageId/400/${400 + (i % 4) * 60}',
            'thumbnail': 'https://picsum.photos/id/$imageId/300/300',
            'username': '@photographer_${i % 5}',
            'caption': _imageCaptions[i % _imageCaptions.length],
            'likes': (i + 1) * 1230,
            'tags': [_imageTags[i % _imageTags.length]],
            'width': 400,
            'height': 400 + (i % 4) * 60,
          };
        },
      );

  static const _imageCaptions = [
    'Golden hour magic ✨ #photography',
    'City lights at dusk 🌆 #urban',
    'Monsoon vibes 🌧️ #india',
    'Street food culture 🍜 #food',
    'Adventure awaits 🏕️ #travel',
  ];

  static const _imageTags = [
    'Travel',
    'Food',
    'Tech',
    'Sport',
    'Music',
    'Nature',
  ];

  static List<String> get categories => [
        'All',
        'Travel',
        'Food',
        'Tech',
        'Sport',
        'Music',
        'Nature',
        'Fashion',
        'Comedy',
      ];

  static List<Map<String, dynamic>> get trending => [
        {'tag': '#MonsoonVibes', 'count': '2.1M'},
        {'tag': '#FlutterDev', 'count': '890K'},
        {'tag': '#StreetFood', 'count': '1.4M'},
        {'tag': '#GoldenHour', 'count': '3.2M'},
        {'tag': '#NightSky', 'count': '756K'},
      ];
}
