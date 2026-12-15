import 'package:flutter/material.dart';

import 'album_page.dart';
import 'store.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final store = AlbumStore()..load();
  runApp(AlbumApp(store: store));
}

class AlbumApp extends StatelessWidget {
  const AlbumApp({super.key, required this.store});
  final AlbumStore store;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Album Targhe',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: AlbumPage(store: store),
      );
}
