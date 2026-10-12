import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';
import 'sign_in_or_up.dart';

const _lightStatusBar = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: Colors.transparent,
);

class _Slide {
  final String image;
  final String title;
  final String text;
  const _Slide(this.image, this.title, this.text);
}

const _slides = <_Slide>[
  _Slide(
    'assets/images/imagepoubeille.jpg',
    'Signalez les zones polluées de votre ville',
    "Partagez en quelques secondes la photo d'un dépôt sauvage ou d'un caniveau bouché, avec sa position.",
  ),
  _Slide(
    'assets/images/ordure.png',
    'Participez aux actions de nettoyage',
    'Recevez des notifications pour rejoindre les opérations de nettoyage près de chez vous.',
  ),
  _Slide(
    'assets/images/Winner.png',
    'Gagnez des récompenses',
    'Respectez les consignes de tri et soyez récompensé pour votre engagement citoyen.',
  ),
];

/// Présentation de l'application en trois écrans, avec indicateur de progression.
class OnboardingScreen extends StatefulWidget {
  final int initialPage;

  const OnboardingScreen({super.key, this.initialPage = 0});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _controller;
  late int _page;

  bool get _isLast => _page == _slides.length - 1;

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage;
    _controller = PageController(initialPage: _page);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_isLast) {
      _start();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _start() => Get.to(() => const SignInOrUp());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            flex: 11,
            child: PageView.builder(
              controller: _controller,
              itemCount: _slides.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) =>
                  AnnotatedRegion<SystemUiOverlayStyle>(
                    value: _lightStatusBar,
                    child: _SlideImage(slide: _slides[i]),
                  ),
            ),
          ),
          Expanded(
            flex: 9,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.lg,
                  AppSpacing.page,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        for (var i = 0; i < _slides.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.only(right: 6),
                            height: 6,
                            width: i == _page ? 28 : 6,
                            decoration: BoxDecoration(
                              color: i == _page
                                  ? scheme.primary
                                  : scheme.outlineVariant,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Expanded(
                      child: SingleChildScrollView(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          layoutBuilder: (current, previous) => Stack(
                            alignment: Alignment.topLeft,
                            children: [...previous, ?current],
                          ),
                          child: Column(
                            key: ValueKey(_page),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _slides[_page].title,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _slides[_page].text,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        if (!_isLast) ...[
                          TextButton(
                            onPressed: _start,
                            child: const Text('Passer'),
                          ),
                          const Spacer(),
                          SizedBox(
                            width: 168,
                            child: AppButton(
                              label: 'Suivant',
                              icon: Icons.arrow_forward_rounded,
                              onPressed: _next,
                            ),
                          ),
                        ] else
                          Expanded(
                            child: AppButton(
                              label: 'Commencer',
                              icon: Icons.arrow_forward_rounded,
                              onPressed: _next,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlideImage extends StatelessWidget {
  final _Slide slide;

  const _SlideImage({required this.slide});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(AppRadius.xl),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(slide.image, fit: BoxFit.cover),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.35),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.25),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.page),
              child: AppLogo(size: 52),
            ),
          ),
        ),
      ],
    );
  }
}
