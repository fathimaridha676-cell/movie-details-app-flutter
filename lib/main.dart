import 'package:flutter/material.dart';
import 'package:noname/database/database.dart';
import 'package:noname/providers/account_provider.dart';
import 'package:noname/providers/provider.dart';
import 'package:noname/screens/home_page.dart';
import 'package:noname/screens/login_page.dart';
import 'package:noname/screens/movie.dart';
import 'package:noname/screens/search_page.dart';
import 'package:noname/screens/signup_page.dart';
import 'package:noname/screens/view_page.dart';
import 'package:noname/screens/welcome_page.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await database.initialize();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MovieProvider()),
        ChangeNotifierProvider(create: (_) => AccountProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: MoviePage());
  }
}
