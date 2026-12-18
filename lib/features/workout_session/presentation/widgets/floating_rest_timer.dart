import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../providers/rest_timer_provider.dart';

/// Bir set tamamlandığında ekranın alt köşesinde/altında beliren,
/// UI'ı dondurmadan geri sayan yüzer (floating) dinlenme zamanlayıcısı.
class FloatingRestTimer extends ConsumerWidget {
  const FloatingRestTimer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(restTimerProvider);
    final notifier = ref.read(restTimerProvider.notifier);

    if (!timerState.isRunning) {
      return const SizedBox.shrink();
    }

    final screenWidth = MediaQuery.sizeOf(context).width;
    final isDesktop = screenWidth >= AppSizes.mobileBreakpoint;

    return Positioned(
      left: isDesktop ? null : AppSizes.p16,
      right: AppSizes.p16,
      bottom: AppSizes.p16,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isDesktop ? 460 : (screenWidth - (AppSizes.p16 * 2)),
        ),
        child: Material(
            color: Colors.transparent,
            elevation: 12,
            borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            child: Container(
              key: const Key('floating_rest_timer_banner'),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.p16,
                vertical: AppSizes.p12,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.6),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.45),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Dairesel İlerleme ve Duraklat/Devam Et İkonu
                  SizedBox(
                    width: 42,
                    height: 42,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: timerState.progress,
                          strokeWidth: 3.5,
                          backgroundColor: AppColors.surfaceVariant,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          iconSize: 20,
                          tooltip:
                              timerState.isPaused ? 'Devam Et' : 'Duraklat',
                          onPressed: notifier.togglePause,
                          icon: Icon(
                            timerState.isPaused
                                ? Icons.play_arrow_rounded
                                : Icons.pause_rounded,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSizes.p12),

                  // Geri Sayım Metni
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'DİNLENME SÜRESİ',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          timerState.formattedTime,
                          key: const Key('rest_timer_countdown_text'),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // -15 sn Butonu
                  TextButton(
                    key: const Key('rest_timer_minus_15_button'),
                    onPressed: () => notifier.adjustTime(-15),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(40, 34),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      foregroundColor: AppColors.textSecondary,
                    ),
                    child: const Text(
                      '-15s',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  // +15 sn Butonu
                  TextButton(
                    key: const Key('rest_timer_plus_15_button'),
                    onPressed: () => notifier.adjustTime(15),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(40, 34),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      foregroundColor: AppColors.primary,
                    ),
                    child: const Text(
                      '+15s',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(width: 6),

                  // Dinlenmeyi Bitir Butonu (Çarpı yerine anlaşılır metin)
                  OutlinedButton(
                    key: const Key('rest_timer_skip_button'),
                    onPressed: notifier.stopTimer,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: BorderSide(
                        color: AppColors.danger.withValues(alpha: 0.6),
                      ),
                      backgroundColor:
                          AppColors.danger.withValues(alpha: 0.10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      ),
                    ),
                    child: const Text(
                      'Dinlenmeyi Bitir',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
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
