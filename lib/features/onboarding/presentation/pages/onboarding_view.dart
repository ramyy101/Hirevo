import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routes/app_router.dart';
import '../../data/onboarding_data.dart';
import '../controller/onboarding_cubit.dart';
import '../controller/onboarding_state.dart';

class OnboardingView extends StatelessWidget {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OnboardingCubit(),
      child: const _OnboardingViewBody(),
    );
  }
}

class _OnboardingViewBody extends StatelessWidget {
  const _OnboardingViewBody();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OnboardingCubit>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: cubit.pageController,
                itemCount: OnboardingData.pages.length,
                onPageChanged: cubit.changePage,
                itemBuilder: (context, index) {
                  final page = OnboardingData.pages[index];

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 5,
                          child: Center(
                            child: Image.asset(page.image, fit: BoxFit.contain),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Expanded(
                          flex: 3,
                          child: Column(
                            children: [
                              Text(
                                page.title,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                page.subtitle,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            BlocBuilder<OnboardingCubit, OnboardingState>(
              builder: (context, state) {
                final currentIndex = context
                    .read<OnboardingCubit>()
                    .currentIndex;

                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(OnboardingData.pages.length, (index) {
                    final isActive = index == currentIndex;

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8,
                      width: isActive ? 24 : 8,
                      decoration: BoxDecoration(
                        color: isActive
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    );
                  }),
                );
              },
            ),

            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: BlocBuilder<OnboardingCubit, OnboardingState>(
                builder: (context, state) {
                  final currentIndex = context
                      .read<OnboardingCubit>()
                      .currentIndex;

                  final isLastPage =
                      currentIndex == OnboardingData.pages.length - 1;

                  return Row(
                    children: [
                      if (!isLastPage)
                        TextButton(
                          onPressed: () {
                            context.go(AppRouter.login);
                          },
                          child: const Text('Skip'),
                        ),

                      const Spacer(),

                      FilledButton(
                        onPressed: () {
                          if (isLastPage) {
                            context.go(AppRouter.login);
                          } else {
                            cubit.nextPage();
                          }
                        },
                        child: Text(isLastPage ? 'Get Started' : 'Next'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
