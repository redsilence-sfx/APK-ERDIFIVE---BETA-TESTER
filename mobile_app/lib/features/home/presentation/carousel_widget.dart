import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class HomeHeroCarousel extends StatefulWidget {
  final int sendersActive;
  final int sendersTotal;
  final String remainingLabel;

  const HomeHeroCarousel({
    super.key,
    required this.sendersActive,
    required this.sendersTotal,
    required this.remainingLabel,
  });

  @override
  State<HomeHeroCarousel> createState() => _HomeHeroCarouselState();
}

class _HomeHeroCarouselState extends State<HomeHeroCarousel> {
  final _pageController = PageController();
  int _pageIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasOnline = widget.sendersActive > 0;
    final slides = [
      (
        badge: hasOnline ? 'erdifive Active' : 'Menunggu Sender',
        dotColor: hasOnline ? AppColors.statusSuccess : AppColors.statusDanger,
        title: hasOnline ? 'Koneksi Stabil' : 'Belum Ada Sender Online',
      ),
      (
        badge: '${widget.sendersActive}/${widget.sendersTotal} Terhubung',
        dotColor: hasOnline ? AppColors.statusSuccess : AppColors.statusWarning,
        title: 'Multi-Sender Siap Pakai',
      ),
      (
        badge: 'Masa Aktif: ${widget.remainingLabel}',
        dotColor: AppColors.statusSuccess,
        title: 'Pengiriman Terjadwal',
      ),
    ];

    return Column(
      children: [
        SizedBox(
          height: 152,
          child: PageView.builder(
            controller: _pageController,
            itemCount: slides.length,
            onPageChanged: (i) => setState(() => _pageIndex = i),
            itemBuilder: (context, index) {
              final slide = slides[index];
              return ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    border: Border.all(color: AppColors.borderHairline),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/carousel_card_1.png',
                        fit: BoxFit.cover,
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0.0, 0.52, 1.0],
                            colors: [
                              Color(0x470D0E10),
                              Color(0x7A0D0E10),
                              Color(0xEB0D0E10),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.bgCanvas.withValues(alpha: 0.72),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: AppColors.borderNav),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: slide.dotColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    slide.badge,
                                    style: AppTypography.bodyXs.copyWith(
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(slide.title, style: AppTypography.titleLg),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(slides.length, (i) {
            final active = i == _pageIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: active ? 16 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: active
                    ? AppColors.textPrimary
                    : AppColors.textSecondary.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(999),
              ),
            );
          }),
        ),
      ],
    );
  }
}
