import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/calculator_controller.dart';
import '../theme/app_theme.dart';
import 'expression_renderer.dart';

class DisplayPanel extends StatefulWidget {
  const DisplayPanel({super.key});

  @override
  State<DisplayPanel> createState() => _DisplayPanelState();
}

class _DisplayPanelState extends State<DisplayPanel> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients && _scroll.position.maxScrollExtent > 0) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// 3-tier result font size: shrinks for long numbers
  double _resultFontSize(String result) {
    final len = result.length;
    if (len > 16) return 18;
    if (len > 10) return 26;
    return 34;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CalculatorController>(
      builder: (_, ctrl, __) {
        _scrollToEnd();

        return Container(
          decoration: BoxDecoration(
            color: AppColors.lcdBg,
            border: Border.all(color: AppColors.lcdBorder, width: 1.5),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.65),
                blurRadius: 14,
                spreadRadius: 2,
              ),
              BoxShadow(
                color: const Color(0xFF1A6ABA).withValues(alpha: 0.07),
                blurRadius: 22,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Status bar ───────────────────────────────
              _StatusBar(ctrl: ctrl),
              Container(height: 0.5, color: const Color(0xFF1A3A5A)),

              // ── Expression area ──────────────────────────
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: SingleChildScrollView(
                    controller: _scroll,
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    child: ExpressionRenderer(
                      tokens: ctrl.tokens,
                      cursor: ctrl.cursor,
                      showCursor: !ctrl.justCalculated,
                      isActive: !ctrl.hasResult,
                      baseFontSize: 17,
                    ),
                  ),
                ),
              ),

              // ── Result area ──────────────────────────────
              if (ctrl.hasResult)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 11),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '=',
                        style: TextStyle(
                          fontSize: 18,
                          color: AppColors.lcdDimText,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          ctrl.result,
                          style: TextStyle(
                            fontSize: _resultFontSize(ctrl.result),
                            fontWeight: FontWeight.w300,
                            letterSpacing: 2,
                            color: ctrl.isError
                                ? AppColors.lcdErrorText
                                : AppColors.lcdResultText,
                            fontFamily: 'monospace',
                          ),
                          textAlign: TextAlign.right,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                )
              else
                const SizedBox(height: 11),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _StatusBar extends StatelessWidget {
  final CalculatorController ctrl;
  const _StatusBar({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
      child: Row(
        children: [
          _ind(
            ctrl.angleMode == AngleMode.deg ? 'DEG' : 'RAD',
            active: true,
            color: AppColors.statusDeg,
          ),
          const SizedBox(width: 8),
          _ind('SHIFT', active: ctrl.isShift, color: AppColors.statusShift),
          const SizedBox(width: 8),
          _ind('HYP', active: ctrl.isHyp, color: AppColors.statusHyp),
          const SizedBox(width: 8),
          _ind('M', active: ctrl.memoryHasValue, color: AppColors.statusMem),
          const Spacer(),
          // Cursor-inside-fraction indicator
          if (!ctrl.cursor.isTopLevel)
            _ind(
              ctrl.cursor.isInNumerator ? '▲NUM' : '▼DEN',
              active: true,
              color: AppColors.statusAlpha,
            ),
        ],
      ),
    );
  }

  Widget _ind(String label, {required bool active, required Color color}) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 9,
        fontWeight: active ? FontWeight.w800 : FontWeight.w400,
        letterSpacing: 0.5,
        color: active ? color : AppColors.statusInactive,
      ),
    );
  }
}
