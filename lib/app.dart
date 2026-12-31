import 'package:material_ui/material_ui.dart';
import 'core/constants/app_strings.dart';
import 'core/routes/app_routes.dart';
import 'core/state/auth_controller.dart';
import 'core/theme/app_theme.dart';

class EasyTravelApp extends StatelessWidget {
  const EasyTravelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AuthController.instance.startRoute,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
