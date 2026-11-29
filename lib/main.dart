import 'package:dsw60362/core/constants/app_colors.dart';
import 'package:dsw60362/core/constants/app_routes.dart';
import 'package:dsw60362/data/services/auth_preferences_service.dart';
import 'package:dsw60362/features/auth/screens/sign_in_screen.dart';
import 'package:dsw60362/features/auth/screens/sign_up_screen.dart';
import 'package:dsw60362/features/home/screens/home_screen.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final isLoggedIn = await AuthPreferencesService().isLoggedIn();
  runApp(MyApp(isInitiallyLoggedIn: isLoggedIn));
}

class MyApp extends StatelessWidget {
  const new({
    super.key,
    this.isInitiallyLoggedIn = false,
  });

  final bool isInitiallyLoggedIn;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mobile Login System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryDark,
          surface: AppColors.background,
        ),
      ),
      initialRoute: isInitiallyLoggedIn ? AppRoutes.home : AppRoutes.signIn,
      routes: <String, WidgetBuilder>{
        AppRoutes.signIn: (_) => const SignInScreen(),
        AppRoutes.signUp: (_) => const SignUpScreen(),
        AppRoutes.home: (_) => const HomeScreen(),
      },
    );
  }
}
