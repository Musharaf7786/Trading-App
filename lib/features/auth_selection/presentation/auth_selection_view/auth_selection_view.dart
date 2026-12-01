import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/common_custom_widgets/custom_toast_service.dart';
import '../../../../services/google_services.dart';

import '../../../dashboard/presentation/dashboard_view/dashboard_screen.dart';
import '../../../sign_up/presentation/signup_view/signup_screen.dart';
import '../../../login_page/presentation/login_view/login_screen.dart';

class AuthSelectionView extends StatefulWidget {
  const AuthSelectionView({super.key});

  @override
  State<AuthSelectionView> createState() => _AuthSelectionViewState();
}

class _AuthSelectionViewState extends State<AuthSelectionView> {
  bool isLoading = false;

  // Google Sign-In
  Future<void> signInWithGoogle() async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      final userCredentials = await GoogleSignInServices.signInWithGoogle();

      if (!mounted) return;

      if (userCredentials != null && userCredentials.user != null) {
        ToastService.showSuccess(context, "User logged in successfully!");

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DashboardScreen()),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ToastService.showError(
        context,
        "Google Sign-In failed. Please try again.",
      );

      debugPrint("Google Sign-In Error: $e");
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Navigate to Signup
  void navigateToSignup() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SignupScreen()),
    );
  }

  // Navigate to Login
  void navigateToLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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

          // Main Content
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
                              const SizedBox(height: 30),

                              // Application Logo
                              _buildAppLogo(),

                              const SizedBox(height: 28),

                              // Application Name
                              const Text(
                                "TRADE X",

                                style: TextStyle(
                                  color: AppColors.primaryText,
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 3,
                                ),
                              ),

                              const SizedBox(height: 10),

                              // Tagline
                              const Text(
                                "Trade Smart. Grow Wealth.",

                                style: TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 14,
                                  letterSpacing: 0.5,
                                ),
                              ),

                              const SizedBox(height: 65),

                              // Welcome Heading
                              const Align(
                                alignment: Alignment.centerLeft,

                                child: Text(
                                  "Welcome to Trade X",

                                  style: TextStyle(
                                    color: AppColors.primaryText,
                                    fontSize: 25,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 12),

                              // Description
                              const Align(
                                alignment: Alignment.centerLeft,

                                child: Text(
                                  "Your trading journey starts here. "
                                  "Sign in or create an account to "
                                  "explore new opportunities.",

                                  style: TextStyle(
                                    color: AppColors.secondaryText,
                                    fontSize: 14,
                                    height: 1.6,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 35),

                              // Google Sign-In Button
                              _buildGoogleButton(),

                              const SizedBox(height: 18),

                              // Divider
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      color: AppColors.divider,
                                      thickness: 1,
                                    ),
                                  ),

                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 15,
                                    ),

                                    child: Text(
                                      "OR",
                                      style: TextStyle(
                                        color: AppColors.secondaryText,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ),

                                  Expanded(
                                    child: Divider(
                                      color: AppColors.divider,
                                      thickness: 1,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 18),

                              // Sign Up Button
                              _buildSignupButton(),

                              const SizedBox(height: 25),

                              // Login Option
                              _buildLoginOption(),

                              const SizedBox(height: 40),

                              // Terms and Privacy Policy
                              _buildTermsAndPrivacy(),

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
    );
  }

  // Application Logo
  Widget _buildAppLogo() {
    return Container(
      height: 100,
      width: 100,

      decoration: BoxDecoration(
        color: AppColors.cardBackground,

        borderRadius: BorderRadius.circular(28),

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
        size: 58,
      ),
    );
  }

  // Google Button
  Widget _buildGoogleButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,

      child: OutlinedButton(
        onPressed: isLoading ? null : signInWithGoogle,

        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.cardBackground,

          foregroundColor: AppColors.primaryText,

          side: const BorderSide(color: AppColors.divider, width: 1.2),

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
                  color: AppColors.primary,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  Image.asset(
                    "assets/images/google_logo.png",
                    height: 22,
                    width: 22,
                  ),

                  const SizedBox(width: 14),

                  const Text(
                    "Continue with Google",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
      ),
    );
  }

  // Signup Button
  Widget _buildSignupButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,

      child: ElevatedButton(
        onPressed: isLoading ? null : navigateToSignup,

        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,

          foregroundColor: AppColors.background,

          disabledBackgroundColor: AppColors.primary.withOpacity(0.5),

          elevation: 0,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),

        child: const Text(
          "Create an Account",

          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }

  // Login Option
  Widget _buildLoginOption() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,

      children: [
        const Text(
          "Already have an account?",

          style: TextStyle(color: AppColors.secondaryText, fontSize: 14),
        ),

        TextButton(
          onPressed: isLoading ? null : navigateToLogin,

          style: TextButton.styleFrom(foregroundColor: AppColors.primary),

          child: const Text(
            "Login",

            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  // Terms and Privacy Policy
  Widget _buildTermsAndPrivacy() {
    return RichText(
      textAlign: TextAlign.center,

      text: const TextSpan(
        style: TextStyle(
          color: AppColors.secondaryText,
          fontSize: 11,
          height: 1.7,
        ),

        children: [
          TextSpan(text: "By continuing, you agree to our\n"),

          TextSpan(
            text: "Terms of Service",
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),

          TextSpan(text: " and "),

          TextSpan(
            text: "Privacy Policy",
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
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
