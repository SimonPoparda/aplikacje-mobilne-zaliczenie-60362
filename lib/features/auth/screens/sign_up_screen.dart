import 'package:dsw60362/core/constants/app_colors.dart';
import 'package:dsw60362/core/constants/app_routes.dart';
import 'package:dsw60362/core/utils/validators.dart';
import 'package:dsw60362/data/services/auth_preferences_service.dart';
import 'package:dsw60362/features/auth/widgets/auth_primary_button.dart';
import 'package:dsw60362/features/auth/widgets/auth_text_field.dart';
import 'package:dsw60362/features/auth/widgets/password_lock_icon.dart';
import 'package:material_ui/material_ui.dart';

class SignUpScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final AuthPreferencesService _authPreferences = AuthPreferencesService();

  String? _fullNameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _navigateToSignIn() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed(AppRoutes.signIn);
    }
  }

  Future<void> _handleSignUp() async {
    final fullNameError = Validators.validateRequired(
      _fullNameController.text,
      'Full Name',
    );
    final emailError = Validators.validateEmail(_emailController.text);
    final passwordError = Validators.validatePassword(_passwordController.text);
    final confirmPasswordError = Validators.validateConfirmPassword(
      _confirmPasswordController.text,
      _passwordController.text,
    );

    setState(() {
      _fullNameError = fullNameError;
      _emailError = emailError;
      _passwordError = passwordError;
      _confirmPasswordError = confirmPasswordError;
    });

    if (fullNameError != null ||
        emailError != null ||
        passwordError != null ||
        confirmPasswordError != null) {
      return;
    }

    await _authPreferences.registerUser(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Account registered. Please sign in.'),
      ),
    );
    _navigateToSignIn();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: <Widget>[
          Positioned(
            top: -72,
            right: -8,
            child: IgnorePointer(
              child: Container(
                width: 128,
                height: 128,
                decoration: const BoxDecoration(
                  color: AppColors.primaryDark,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Positioned(
            top: -32,
            right: -90,
            child: IgnorePointer(
              child: Container(
                width: 142,
                height: 142,
                decoration: const BoxDecoration(
                  color: AppColors.primaryButton,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.only(top: 16, left: 12),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _navigateToSignIn,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Icon(
                                      Icons.chevron_left_rounded,
                                      color: AppColors.primaryDark,
                                      size: 22,
                                    ),
                                    Text(
                                      'Back',
                                      style: TextStyle(
                                        color: AppColors.primaryDark,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const SizedBox(height: 86),
                                  const Text(
                                    'Sign Up',
                                    style: TextStyle(
                                      color: AppColors.primaryDark,
                                      fontSize: 30,
                                      fontWeight: FontWeight.w700,
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 46),
                                  AuthTextField(
                                    controller: _fullNameController,
                                    hintText: 'Full Name',
                                    errorText: _fullNameError,
                                    prefixIcon: const Icon(
                                      Icons.person_outline_rounded,
                                      color: AppColors.primaryDark,
                                      size: 28,
                                    ),
                                    onChanged: (_) {
                                      if (_fullNameError != null) {
                                        setState(() => _fullNameError = null);
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 40),
                                  AuthTextField(
                                    controller: _emailController,
                                    hintText: 'Email',
                                    keyboardType: TextInputType.emailAddress,
                                    errorText: _emailError,
                                    prefixIcon: const Icon(
                                      Icons.email_outlined,
                                      color: AppColors.primaryDark,
                                      size: 26,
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
                                    errorText: _passwordError,
                                    prefixIcon: const PasswordLockIcon(),
                                    onChanged: (_) {
                                      if (_passwordError != null) {
                                        setState(() => _passwordError = null);
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 40),
                                  AuthTextField(
                                    controller: _confirmPasswordController,
                                    hintText: 'Confirm Password',
                                    isPassword: true,
                                    textInputAction: TextInputAction.done,
                                    errorText: _confirmPasswordError,
                                    prefixIcon: const PasswordLockIcon(),
                                    onChanged: (_) {
                                      if (_confirmPasswordError != null) {
                                        setState(
                                          () => _confirmPasswordError = null,
                                        );
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 80),
                                  AuthPrimaryButton(
                                    label: 'Sign Up',
                                    onPressed: _handleSignUp,
                                  ),
                                  const Spacer(),
                                  const SizedBox(height: 32),
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 36,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          const Text(
                                            'Already have an account ? ',
                                            style: TextStyle(
                                              color: AppColors.primaryDark,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: _navigateToSignIn,
                                            child: const Text(
                                              'Sign In',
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
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
