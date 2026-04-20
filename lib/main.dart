import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'home.dart';
import 'create_room.dart';
import 'lobby_screen.dart';
import 'join_room.dart';
import 'waiting_screen.dart';
import 'finish_screen.dart';
import 'game_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stack Battle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.pink,
        textTheme: GoogleFonts.pressStart2pTextTheme(),
      ),
      initialRoute: '/home',
      routes: {
        '/home': (context) => const HomeScreen(),
        '/create-room': (context) => const CreateRoomScreen(),
        '/lobby': (context) => const LobbyScreen(),
        '/join-room': (context) => const JoinRoomScreen(),
        '/waiting': (context) => const WaitingScreen(),
        '/game': (context) => const GameScreen(),
        '/finish': (context) => const FinishScreen(),
      },
    );
  }
}