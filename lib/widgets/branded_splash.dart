import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_controller.dart';

/// شاشة بداية واحدة فقط — خلفية كحلية سادة (نفس لون الـ Native)
/// شعار المجمع الأبيض بظهور بصري بسيط دون أي انتظار اصطناعي.
class BrandedSplash extends StatefulWidget {
  const BrandedSplash({super.key});

  @override
  State<BrandedSplash> createState() => _BrandedSplashState();
}

class _BrandedSplashState extends State<BrandedSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _fade = CurvedAnimation(
      parent: _c,
      curve: const Interval(0.0, 0.75, curve: Curves.easeOut),
    );
    _scale = Tween<double>(begin: 0.94, end: 1.0).animate(
      CurvedAnimation(
        parent: _c,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOutCubic),
      ),
    );
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final navy = app.brand.navy;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            systemNavigationBarColor: Color(0xFF0A2540),
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: navy,
              body: SafeArea(
                child: Center(
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (context, _) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Semantics(
                            label: 'المجمع',
                            image: true,
                            child: Opacity(
                              opacity: _fade.value.clamp(0.0, 1.0),
                              child: Transform.scale(
                                scale: _scale.value,
                                child: const Image(
                                  image: AssetImage(
                                    'assets/brand/al-majma-logo-white.png',
                                  ),
                                  width: 260,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.high,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Opacity(
                            opacity: _fade.value.clamp(0.0, 1.0),
                            child: Text(
                              app.brand.identity['tagline_ar'] ??
                                  'تطبيق مندوب التوصيل',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: app.brand.white.withValues(alpha: 0.7),
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
