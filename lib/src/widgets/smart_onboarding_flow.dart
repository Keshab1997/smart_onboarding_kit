import 'package:flutter/material.dart';

import '../models/onboarding_models.dart';
import '../onboarding_controller.dart';

/// Full-screen Material 3 onboarding walkthrough with live English / বাংলা
/// language switching and smooth page indicators.
class SmartOnboardingFlow extends StatefulWidget {
  const SmartOnboardingFlow({
    super.key,
    required this.slides,
    required this.onCompleted,
    this.controller,
    this.initialBangla = false,
    this.showLanguageToggle = true,
    this.appVersion,
  }) : assert(slides.length > 0, 'Provide at least one OnboardingSlide');

  final List<OnboardingSlide> slides;
  final void Function(bool isBangla) onCompleted;
  final OnboardingController? controller;
  final bool initialBangla;
  final bool showLanguageToggle;
  final String? appVersion;

  @override
  State<SmartOnboardingFlow> createState() => _SmartOnboardingFlowState();
}

class _SmartOnboardingFlowState extends State<SmartOnboardingFlow> {
  late final PageController _pageController;
  late bool _isBangla;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _isBangla = widget.initialBangla;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final ctrl = widget.controller;
    if (ctrl != null) {
      await ctrl.markOnboardingCompleted(initialVersion: widget.appVersion);
    }
    widget.onCompleted(_isBangla);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLast = _index == widget.slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            children: [
              Row(
                children: [
                  if (widget.showLanguageToggle)
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment<bool>(value: false, label: Text('EN')),
                        ButtonSegment<bool>(value: true, label: Text('বাংলা')),
                      ],
                      selected: <bool>{_isBangla},
                      onSelectionChanged: (selection) {
                        setState(() => _isBangla = selection.first);
                      },
                      showSelectedIcon: false,
                    ),
                  const Spacer(),
                  if (!isLast)
                    TextButton(
                      onPressed: _finish,
                      child: Text(_isBangla ? 'এড়িয়ে যান' : 'Skip'),
                    ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: widget.slides.length,
                  onPageChanged: (value) => setState(() => _index = value),
                  itemBuilder: (context, i) {
                    final slide = widget.slides[i];
                    final accent =
                        slide.accentColor ?? theme.colorScheme.primary;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 112,
                            height: 112,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(slide.icon, size: 54, color: accent),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            slide.title(bangla: _isBangla),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            slide.body(bangla: _isBangla),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.slides.length, (i) {
                  final active = i == _index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: active ? 24 : 8,
                    decoration: BoxDecoration(
                      color: active
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (isLast) {
                      _finish();
                    } else {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                      );
                    }
                  },
                  child: Text(
                    isLast
                        ? (_isBangla ? 'শুরু করুন' : 'Get Started')
                        : (_isBangla ? 'পরবর্তী' : 'Next'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
