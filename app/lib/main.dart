import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'ads/ad_service.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  runApp(const MyanmarAIGirlfriendApp());
}

class MyanmarAIGirlfriendApp extends StatelessWidget {
  const MyanmarAIGirlfriendApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Myanmar AI Girlfriend',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.pink, useMaterial3: true),
    home: const HomeScreen(),
  );
}
