import 'package:material_ui/material_ui.dart';
import 'package:travel/app.dart';
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false,
      home:  EasyTravelApp(),);
  }
}
