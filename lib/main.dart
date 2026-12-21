import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'src/ui/chooser_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Full screen: the whole display is the play area.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const QuickChoiceApp());
}

class QuickChoiceApp extends StatelessWidget {
  const QuickChoiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuickChoice',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2EC4FF),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const ChooserScreen(),
    );
  }
}
