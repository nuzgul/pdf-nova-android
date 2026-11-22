import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart' show openAfterOnboarding, routerProvider;
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pages = PageController();
  int _index = 0;

  Future<void> _finish() async {
    await ref.read(settingsProvider.notifier).update((s) => s.copyWith(onboardingDone: true));
    if (!mounted) return;
    context.go('/home');
    // A file opened from another app before onboarding ends is shown now.
    final pending = openAfterOnboarding;
    openAfterOnboarding = null;
    if (pending != null) unawaited(ref.read(routerProvider).push('/viewer?doc=$pending'));
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final slides = [
      (Icons.phonelink_lock_outlined, c.success, l.onbPrivacyTitle, l.onbPrivacyBody),
      (Icons.document_scanner_outlined, c.brand, l.onbScanTitle, l.onbScanBody),
      (Icons.auto_awesome, c.iris, l.onbAiTitle, l.onbAiBody),
    ];
    final last = _index == slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(PSpace.margin, PSpace.sm, PSpace.sm, 0),
              child: Row(
                children: [
                  const PdfNovaLogo(height: 34),
                  const Spacer(),
                  if (!last) TextButton(onPressed: _finish, child: Text(l.onbSkip)),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) {
                  final (icon, color, title, body) = slides[i];
                  return Padding(
                    padding: const EdgeInsets.all(PSpace.xl),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(colors: [color.withValues(alpha: .22), color.withValues(alpha: .02)]),
                          ),
                          child: Center(
                            child: Container(
                              width: 112,
                              height: 112,
                              decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(32), boxShadow: PShadow.modal(c)),
                              child: Icon(icon, size: 56, color: color),
                            ),
                          ),
                        ),
                        const SizedBox(height: PSpace.xl),
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            style: PType.displayLg.copyWith(color: c.textPrimary, fontSize: 28),
                          ),
                        ),
                        const SizedBox(height: PSpace.md),
                        Text(
                          body,
                          textAlign: TextAlign.center,
                          style: PType.bodyLg.copyWith(color: c.textSecondary),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < slides.length; i++)
                  AnimatedContainer(
                    duration: PMotion.of(context, PMotion.base),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(color: i == _index ? c.brand : c.containerHigh, borderRadius: BorderRadius.circular(PRadius.pill)),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(PSpace.margin),
              child: PdfNovaPrimaryButton(
                label: last ? l.onbGetStarted : l.commonNext,
                trailing: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                onPressed: last ? _finish : () => MediaQuery.disableAnimationsOf(context) ? _pages.jumpToPage(_index + 1) : _pages.nextPage(duration: PMotion.slow, curve: PMotion.curve),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
