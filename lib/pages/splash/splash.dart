import 'package:fluffychat/resource/image_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie_native/lottie_native.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!context.mounted) return;
      context.pushReplacement('/');
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = Theme.of(context).colorScheme.primary;

    return ColoredBox(
      color: Colors.white,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 🌊 Cercle décoratif bleu doux en arrière-plan
          Positioned(
            top: -120,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                color: primaryBlue.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // 🎬 Animation Lottie (focus principal)
          SizedBox(
            width: 180,
            height: 180,
            child: LottieView.fromAsset(
              filePath: ImagePaths.lottieChat,
              loop: false,
            ),
          ),

          // 🏷 Branding en bas
          Positioned(
            bottom: 36,
            child: SafeArea(
              child: Column(
                children: [
                  Image.asset(
                    ImagePaths.icBrandingPng,
                    width: 200,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Powered by Saratech',
                    style: TextStyle(
                      color: primaryBlue,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
