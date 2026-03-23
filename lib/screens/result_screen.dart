import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/analysis_result.dart';
import '../theme/app_theme.dart';
import '../widgets/score_ring.dart';
import '../widgets/risk_badge.dart';
import '../widgets/red_flag_card.dart';

class ResultScreen extends StatelessWidget {
  final AnalysisResult result;

  const ResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final riskColor = AppColors.riskColor(result.riskLevel);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analysis Result'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () => _shareAnalysis(context),
            tooltip: 'Share analysis',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Score & Risk Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    ScoreRing(score: result.manipulationScore),
                    const SizedBox(height: 16),
                    const Text(
                      'Manipulation Score',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    RiskBadge(riskLevel: result.riskLevel, large: true),
                  ],
                ),
              ),
            ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),

            const SizedBox(height: 12),

            // Risk Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [riskColor.withAlpha(30), riskColor.withAlpha(10)],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: riskColor.withAlpha(60)),
              ),
              child: Row(
                children: [
                  Icon(AppColors.riskIcon(result.riskLevel),
                      color: riskColor, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _riskMessage(result.riskLevel),
                      style: TextStyle(
                        color: riskColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(delay: 200.ms, duration: 400.ms)
                .slideX(begin: 0.05, end: 0),

            const SizedBox(height: 16),

            // Summary
            _buildSection(
              context,
              icon: Icons.summarize_rounded,
              title: 'Summary',
              delay: 300,
              child: Text(
                result.summary,
                style: const TextStyle(fontSize: 15, height: 1.5),
              ),
            ),

            // Key Points
            if (result.keyPoints.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildSection(
                context,
                icon: Icons.key_rounded,
                title: 'Key Points',
                delay: 400,
                child: Column(
                  children: result.keyPoints
                      .map((point) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 6),
                                  child: Icon(Icons.circle,
                                      size: 6, color: AppColors.primary),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(point,
                                      style: const TextStyle(
                                          fontSize: 14, height: 1.4)),
                                ),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ),
            ],

            // Red Flags
            if (result.flags.isNotEmpty) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Row(
                  children: [
                    const Icon(Icons.flag_rounded,
                        color: AppColors.danger, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Red Flags (${result.flags.length})',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(delay: 500.ms, duration: 400.ms),
              ...result.flags.asMap().entries.map(
                    (entry) => RedFlagCard(
                      flag: entry.value,
                      index: entry.key,
                    )
                        .animate()
                        .fadeIn(
                            delay: (550 + entry.key * 80).ms, duration: 400.ms)
                        .slideX(begin: 0.05, end: 0),
                  ),
            ],

            // Hidden Meanings
            if (result.hiddenMeanings.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildSection(
                context,
                icon: Icons.visibility_off_rounded,
                title: 'Hidden Meanings',
                delay: 600,
                child: Column(
                  children: result.hiddenMeanings
                      .map((meaning) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Icon(Icons.visibility_rounded,
                                      size: 16,
                                      color: AppColors.caution.withAlpha(180)),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(meaning,
                                      style: const TextStyle(
                                          fontSize: 14, height: 1.4)),
                                ),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ),
            ],

            // Tone Analysis
            if (result.toneAnalysis.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildSection(
                context,
                icon: Icons.psychology_rounded,
                title: 'Tone Analysis',
                delay: 700,
                child: Text(
                  result.toneAnalysis,
                  style: const TextStyle(fontSize: 14, height: 1.4),
                ),
              ),
            ],

            // Suggested Response
            if (result.suggestedResponse.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildSection(
                context,
                icon: Icons.lightbulb_rounded,
                title: 'Suggested Response',
                delay: 800,
                trailing: IconButton(
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  onPressed: () {
                    Clipboard.setData(
                        ClipboardData(text: result.suggestedResponse));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Suggested response copied!'),
                        behavior: SnackBarBehavior.floating,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  tooltip: 'Copy response',
                ),
                child: Text(
                  result.suggestedResponse,
                  style: const TextStyle(fontSize: 14, height: 1.4),
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Share Button
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => _shareAnalysis(context),
                icon: const Icon(Icons.share_rounded),
                label: const Text('Share Full Analysis'),
              ),
            ).animate().fadeIn(delay: 900.ms, duration: 400.ms),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required IconData icon,
    required String title,
    required int delay,
    required Widget child,
    Widget? trailing,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    ).animate().fadeIn(delay: delay.ms, duration: 400.ms).slideY(
          begin: 0.05,
          end: 0,
        );
  }

  String _riskMessage(String level) {
    switch (level.toLowerCase()) {
      case 'safe':
        return 'This text appears to be straightforward and transparent.';
      case 'caution':
        return 'Some elements deserve closer attention. Read carefully.';
      case 'warning':
        return 'Significant concerns detected. Proceed with caution.';
      case 'danger':
        return 'High manipulation detected. Be very careful with this text.';
      default:
        return 'Analysis complete.';
    }
  }

  void _shareAnalysis(BuildContext context) {
    Share.share(result.toShareText(), subject: 'Contextify Analysis');
  }
}
