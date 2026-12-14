import 'package:flutter/material.dart';

/// SEMENTARA: diganti view+binding asli pada fase terkait.
class PlaceholderView extends StatelessWidget {
  final String title;
  const PlaceholderView({super.key, required this.title});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: Center(child: Text('$title — placeholder (ganti di fase terkait)')),
  );
}
