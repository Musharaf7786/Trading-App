import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cherry_toast/cherry_toast.dart';

import '../../../../core/theme/app_colors.dart';

import '../../data/repositories/login_repository_impl.dart';
import '../login_bloc/login_bloc.dart';

import '../../../dashboard/presentation/dashboard_view/dashboard_screen.dart';
import '../../../sign_up/presentation/signup_view/signup_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginBloc(
        loginRepository: LoginRepositoryImpl(
          firebaseAuth: FirebaseAuth.instance,
        ),
      ),

      child: const LoginView(),
    );
  }
}

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailTextController = TextEditingController();

  final TextEditingController passwordTextController = TextEditingController();

  bool isPasswordVisible = false;

  // Email validation
  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email address.';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@'
      r'[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$',
    );

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address.';
    }

    return null;
  }

  // Password validation
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password.';
    }

    if (value.length < 6) {
      return 'Password must contain at least 6 characters.';
    }

    return null;
  }

  // Submit Login
  void login() {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    context.read<LoginBloc>().add(
      LoginSubmitted(
        email: emailTextController.text.trim(),
        password: passwordTextController.text,
      ),
    );
  }

  @override
  void dispose() {
    emailTextController.dispose();
    passwordTextController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginBloc, LoginState>(
      listener: (context, state) {
        if (state is LoginSuccess) {
          CherryToast.success(
            title: const Text('Login Successful'),
            description: const Text(
              'Welcome back! You have logged in successfully.',
            ),
          ).show(context);

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => DashboardScreen()),
            (route) => false,
          );
        } else if (state is LoginFailure) {
          CherryToast.error(
            title: const Text('Login Failed'),
            description: Text(state.message),
          ).show(context);
        }
      },

      child: Scaffold(
        backgroundColor: AppColors.background,

        body: Stack(
          children: [
            // Background Decoration
            Positioned(
              top: -100,
              right: -100,
              child: _buildBackgroundCircle(
                size: 250,
                color: AppColors.primary.withOpacity(0.08),
              ),
            ),

            Positioned(
              bottom: -120,
              left: -100,
              child: _buildBackgroundCircle(
                size: 280,
                color: AppColors.secondary.withOpacity(0.05),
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

                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 28,
                            vertical: 25,
                          ),

                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 450),

                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,

                              children: [
                                const SizedBox(height: 20),

                                // App Logo
                                _buildAppLogo(),

                                const SizedBox(height: 22),

                                // App Name
                                const Text(
                                  'TRADE X',

                                  style: TextStyle(
                                    color: AppColors.primaryText,
                                    fontSize: 27,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 3,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                const Text(
                                  'Trade Smart. Grow Wealth.',

                                  style: TextStyle(
                                    color: AppColors.secondaryText,
                                    fontSize: 13,
                                    letterSpacing: 0.5,
                                  ),
                                ),

                                const SizedBox(height: 50),

                                // Welcome Heading
                                const Align(
                                  alignment: Alignment.centerLeft,

                                  child: Text(
                                    'Welcome Back!',

                                    style: TextStyle(
                                      color: AppColors.primaryText,
                                      fontSize: 27,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 10),

                                const Align(
                                  alignment: Alignment.centerLeft,

                                  child: Text(
                                    'Sign in to continue your trading journey.',

                                    style: TextStyle(
                                      color: AppColors.secondaryText,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 35),

                                // Login Form
                                Form(
                                  key: _formKey,

                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    children: [
                                      // Email Label
                                      _buildFieldLabel('Email Address'),

                                      const SizedBox(height: 10),

                                      // Email Field
                                      _buildEmailField(),

                                      const SizedBox(height: 22),

                                      // Password Label
                                      _buildFieldLabel('Password'),

                                      const SizedBox(height: 10),

                                      // Password Field
                                      _buildPasswordField(),

                                      const SizedBox(height: 12),

                                      // Forgot Password
                                      Align(
                                        alignment: Alignment.centerRight,

                                        child: TextButton(
                                          onPressed: () {
                                            // Navigate to Forgot Password
                                          },

                                          child: const Text(
                                            'Forgot Password?',

                                            style: TextStyle(
                                              color: AppColors.primary,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 22),

                                      // Login Button
                                      _buildLoginButton(),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 30),

                                // Signup Navigation
                                _buildSignupOption(),

                                const SizedBox(height: 35),

                                // Bottom Text
                                _buildBottomText(),

                                const SizedBox(height: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // App Logo
  Widget _buildAppLogo() {
    return Container(
      height: 85,
      width: 85,

      decoration: BoxDecoration(
        color: AppColors.cardBackground,

        borderRadius: BorderRadius.circular(25),

        border: Border.all(
          color: AppColors.primary.withOpacity(0.4),
          width: 1.5,
        ),

        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.12),
            blurRadius: 30,
            spreadRadius: 4,
          ),
        ],
      ),

      child: const Icon(
        Icons.candlestick_chart_rounded,
        color: AppColors.primary,
        size: 50,
      ),
    );
  }

  // Email Label
  Widget _buildFieldLabel(String label) {
    return Text(
      label,

      style: const TextStyle(
        color: AppColors.primaryText,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  // Email TextField
  Widget _buildEmailField() {
    return TextFormField(
      controller: emailTextController,

      keyboardType: TextInputType.emailAddress,

      textInputAction: TextInputAction.next,

      autofillHints: const [AutofillHints.email],

      validator: validateEmail,

      style: const TextStyle(color: AppColors.primaryText, fontSize: 14),

      decoration: InputDecoration(
        hintText: 'Enter your email address',

        hintStyle: const TextStyle(
          color: AppColors.secondaryText,
          fontSize: 13,
        ),

        prefixIcon: const Icon(
          Icons.email_outlined,
          color: AppColors.secondaryText,
          size: 21,
        ),

        filled: true,

        fillColor: AppColors.cardBackground,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.divider),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
    );
  }

  // Password TextField
  Widget _buildPasswordField() {
    return TextFormField(
      controller: passwordTextController,

      obscureText: !isPasswordVisible,

      textInputAction: TextInputAction.done,

      autofillHints: const [AutofillHints.password],

      validator: validatePassword,

      onFieldSubmitted: (_) {
        login();
      },

      style: const TextStyle(color: AppColors.primaryText, fontSize: 14),

      decoration: InputDecoration(
        hintText: 'Enter your password',

        hintStyle: const TextStyle(
          color: AppColors.secondaryText,
          fontSize: 13,
        ),

        prefixIcon: const Icon(
          Icons.lock_outline_rounded,
          color: AppColors.secondaryText,
          size: 21,
        ),

        suffixIcon: IconButton(
          onPressed: () {
            setState(() {
              isPasswordVisible = !isPasswordVisible;
            });
          },

          icon: Icon(
            isPasswordVisible
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,

            color: AppColors.secondaryText,
            size: 21,
          ),
        ),

        filled: true,

        fillColor: AppColors.cardBackground,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.divider),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
    );
  }

  // Login Button
  Widget _buildLoginButton() {
    return BlocBuilder<LoginBloc, LoginState>(
      builder: (context, state) {
        final isLoading = state is LoginLoading;

        return SizedBox(
          width: double.infinity,
          height: 56,

          child: ElevatedButton(
            onPressed: isLoading ? null : login,

            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,

              disabledBackgroundColor: AppColors.primary.withOpacity(0.5),

              foregroundColor: AppColors.background,

              elevation: 0,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),

            child: isLoading
                ? const SizedBox(
                    height: 23,
                    width: 23,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.background,
                    ),
                  )
                : const Text(
                    'Login',

                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
          ),
        );
      },
    );
  }

  // Signup Navigation
  Widget _buildSignupOption() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,

      children: [
        const Text(
          "Don't have an account?",

          style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
        ),

        TextButton(
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const SignupScreen()),
            );
          },

          child: const Text(
            'Sign Up',

            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  // Bottom Text
  Widget _buildBottomText() {
    return const Text(
      'YOUR MARKET. YOUR OPPORTUNITY.',

      textAlign: TextAlign.center,

      style: TextStyle(
        color: AppColors.secondaryText,
        fontSize: 10,
        letterSpacing: 1.5,
      ),
    );
  }

  // Background Circle
  Widget _buildBackgroundCircle({required double size, required Color color}) {
    return Container(
      height: size,
      width: size,

      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
