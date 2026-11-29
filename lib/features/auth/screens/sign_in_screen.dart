import 'package:dsw60362/core/constants/app_colors.dart';
import 'package:dsw60362/core/constants/app_routes.dart';
import 'package:dsw60362/core/utils/validators.dart';
import 'package:dsw60362/data/services/auth_preferences_service.dart';
import 'package:dsw60362/features/auth/widgets/auth_primary_button.dart';
import 'package:dsw60362/features/auth/widgets/auth_text_field.dart';
import 'package:dsw60362/features/auth/widgets/password_lock_icon.dart';
import 'package:material_ui/material_ui.dart';

class SignInScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthPreferencesService _authPreferences = AuthPreferencesService();

  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    final emailError = Validators.validateEmail(_emailController.text);
    final passwordError = Validators.validatePassword(_passwordController.text);

    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
    });

    if (emailError != null || passwordError != null) {
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final emailExists = await _authPreferences.isKnownEmail(email);
    if (!emailExists) {
      setState(() {
        _emailError = 'Invalid email';
      });
      return;
    }

    final isValid = await _authPreferences.validateCredentials(
      email: email,
      password: password,
    );

    if (!isValid) {
      setState(() {
        _passwordError = 'Invalid password';
      });
      return;
    }

    await _authPreferences.setLoggedIn(value: true, email: email);
    if (!mounted) {
      return;
    }
    await Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.home,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const SizedBox(height: 24),
                      Center(
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 129,
                          height: 129,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 21),
                      const Text(
                        'Sign in',
                        style: TextStyle(
                          color: AppColors.primaryDark,
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 46),
                      AuthTextField(
                        controller: _emailController,
                        hintText: 'Email or User Name',
                        keyboardType: TextInputType.emailAddress,
                        errorText: _emailError,
                        prefixIcon: const Icon(
                          Icons.person_outline_rounded,
                          color: AppColors.primaryDark,
                          size: 28,
                        ),
                        onChanged: (_) {
                          if (_emailError != null) {
                            setState(() => _emailError = null);
                          }
                        },
                      ),
                      const SizedBox(height: 40),
                      AuthTextField(
                        controller: _passwordController,
                        hintText: 'Password',
                        isPassword: true,
                        textInputAction: TextInputAction.done,
                        errorText: _passwordError,
                        prefixIcon: const PasswordLockIcon(),
                        onChanged: (_) {
                          if (_passwordError != null) {
                            setState(() => _passwordError = null);
                          }
                        },
                      ),
                      const SizedBox(height: 40),
                      const Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Forget Password ?',
                          style: TextStyle(
                            color: AppColors.primaryDark,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      AuthPrimaryButton(
                        label: 'Sign in',
                        onPressed: _handleSignIn,
                      ),
                      const Spacer(),
                      const SizedBox(height: 32),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 36),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Text(
                                "Don't have account ? ",
                                style: TextStyle(
                                  color: AppColors.primaryDark,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.of(context).pushNamed(
                                    AppRoutes.signUp,
                                  );
                                },
                                child: const Text(
                                  'Sign Up',
                                  style: TextStyle(
                                    color: AppColors.primaryDark,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
