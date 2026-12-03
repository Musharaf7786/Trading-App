import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:trading_app/features/watch_list/presentation/watchlist_view/watchlist_screen.dart';

import '../../../../core/common_custom_widgets/custom_dialog.dart';
import '../../../../core/theme/app_colors.dart';

import '../../../../services/google_services.dart';
import '../../../auth_selection/presentation/auth_selection_view/auth_selection_view.dart';
import '../../../dashboard/presentation/dashboard_view/dashboard_screen.dart';
import '../../data/repositories/splash_repository_impl.dart';
import '../splash_bloc/splash_bloc.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SplashBloc(splashRepository: SplashRepositoryImpl(firebaseAuth: FirebaseAuth.instance))..add(SplashStarted()),

      child: const SplashView(),
    );
  }
}

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  Future<void> _showExitDialog(BuildContext context) async {
    CustomDialog.show(
      context: context,
      icon: Icons.login_outlined,
      title: "Exit Trade X",
      message: "Are you sure you want to exit the application?",
      primaryButtonText: "Exit",
      secondaryButtonText: "Cancel",


      onPrimaryTap: () {
        GoogleSignInServices.signOut();
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => AuthSelectionView()), (route) => false);
      },

      onSecondaryTap: () {
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashBloc, SplashState>(
      listener: (context, state) {
        if (state is SplashNavigateToAuth) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => DashboardScreen(
                onWatchlistTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const WatchlistScreen()));
                },
                onLogoutTap: () {
                  _showExitDialog(context);
                },
              ),
            ),
          );
        } else if (state is SplashNavigateToHome) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => DashboardScreen()));
        }
      },

      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,

          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF111C2E), Color(0xFF0B1220), Color(0xFF07101B)]),
          ),

          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,

              children: [
                const Spacer(),

                // App Logo
                Container(
                  height: 110,
                  width: 110,

                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),

                    border: Border.all(color: AppColors.primary.withOpacity(0.4), width: 1.5),

                    boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.15), blurRadius: 35, spreadRadius: 5)],
                  ),

                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28.5),
                    child: Image.asset('assets/images/trade-x-app-icon.png', fit: BoxFit.cover),
                  ),
                ),

                const SizedBox(height: 30),

                // Application Name
                const Text(
                  'TRADE X',

                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: 3, color: AppColors.primaryText),
                ),

                const SizedBox(height: 12),

                // Tagline
                const Text('Trade Smart. Grow Wealth.', style: TextStyle(fontSize: 15, letterSpacing: 0.8, color: AppColors.secondaryText)),

                const SizedBox(height: 50),

                // Loading Indicator
                const SizedBox(
                  height: 28,
                  width: 28,

                  child: CircularProgressIndicator(strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary)),
                ),

                const SizedBox(height: 18),

                const Text('Preparing your trading experience...', style: TextStyle(fontSize: 12, color: AppColors.secondaryText)),

                const Spacer(),

                // Bottom Text
                Padding(
                  padding: const EdgeInsets.only(bottom: 25),

                  child: Text(
                    'YOUR MARKET. YOUR OPPORTUNITY.',

                    style: TextStyle(fontSize: 10, letterSpacing: 2, color: AppColors.secondaryText.withOpacity(0.7)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
