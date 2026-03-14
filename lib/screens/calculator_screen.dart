import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/calculator_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/calc_button.dart';
import '../widgets/display_panel.dart';

class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bodyBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
          child: Column(
            children: [
              // ── Brand strip ─────────────────────────────
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      'fx-NOBLE',
                      style: TextStyle(
                        color: Color(0xFF304060),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3,
                      ),
                    ),
                    Text(
                      'SCIENTIFIC CALCULATOR',
                      style: TextStyle(
                        color: Color(0xFF203050),
                        fontSize: 8.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Display: fixed height, tall enough for fractions ──
              const SizedBox(height: 175, child: DisplayPanel()),

              const SizedBox(height: 6),

              // ── Keypad ──────────────────────────────────
              Expanded(child: _Keypad()),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Keypad
//
// Row layout with FLEX weights so number keys are taller than function keys:
//
//  Row | flex | contents
//  ────┼──────┼──────────────────────────────────────
//   0  |  2   | SHIFT  ALPHA  DEG/RAD  DEL  AC
//   1  |  2   | ◀  ▶  ▲  ▼  a/b          (nav + fraction)
//  ────┼──────┼──────────────────────────────────────  ← divider
//   2  |  2   | sin  cos  tan  xʸ  HYP
//   3  |  2   | log  ln   √    x²  x⁻¹
//   4  |  2   | π    e    (    )   M+
//  ────┼──────┼──────────────────────────────────────
//   5  |  3   | 7   8   9   ×   ÷
//   6  |  3   | 4   5   6   +   −
//   7  |  3   | 1   2   3   .   ×10ˣ
//   8  |  3   | 0(×2)  ±   Ans  =
//
// Total flex = 2+2+2+2+2+3+3+3+3 = 22
// ─────────────────────────────────────────────────────────────────────────────

class _Keypad extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<CalculatorController>();
    final specs = _rowSpecs(ctrl);

    return Column(
      children: [
        // ── Rows 0–1: control + nav ──────────────────────
        ...specs
            .sublist(0, 2)
            .map((s) => Expanded(flex: s.flex, child: _buildRow(s.buttons))),

        // ── Thin separator between nav and function zones ─
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 1),
          child: Container(
            height: 0.8,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  AppColors.lcdBorder.withValues(alpha: 0.5),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // ── Rows 2–4: function keys ──────────────────────
        ...specs
            .sublist(2, 5)
            .map((s) => Expanded(flex: s.flex, child: _buildRow(s.buttons))),

        // ── Thin separator between function and number zones
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 1),
          child: Container(
            height: 0.8,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  AppColors.lcdBorder.withValues(alpha: 0.4),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // ── Rows 5–8: number keys ────────────────────────
        ...specs
            .sublist(5, 9)
            .map((s) => Expanded(flex: s.flex, child: _buildRow(s.buttons))),
      ],
    );
  }

  Widget _buildRow(List<_B> buttons) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: buttons
          .map(
            (b) => Expanded(
              flex: b.flex,
              child: CalcButton(
                label: b.label,
                shiftLabel: b.shiftLabel,
                alphaLabel: b.alphaLabel,
                bgColor: b.bgColor,
                textColor: b.textColor,
                fontSize: b.fontSize,
                fontWeight: b.fontWeight,
                onPressed: b.onPressed,
                onLongPress: b.onLongPress,
              ),
            ),
          )
          .toList(),
    );
  }

  // ─── Row specs ───────────────────────────────────────────

  List<_RS> _rowSpecs(CalculatorController c) {
    // Shift-aware trig labels
    String sinLbl() =>
        c.isShift ? (c.isHyp ? 'sinh⁻¹' : 'sin⁻¹') : (c.isHyp ? 'sinh' : 'sin');
    String cosLbl() =>
        c.isShift ? (c.isHyp ? 'cosh⁻¹' : 'cos⁻¹') : (c.isHyp ? 'cosh' : 'cos');
    String tanLbl() =>
        c.isShift ? (c.isHyp ? 'tanh⁻¹' : 'tan⁻¹') : (c.isHyp ? 'tanh' : 'tan');

    // Nav row colours
    const navBg = Color(0xFF0A1520);
    const navArrow = Color(0xFF5090C0);
    const fracBg = Color(0xFF081C38);
    const fracText = Color(0xFF80B8F0);

    return [
      // ── Row 0: Control (flex 2) ──────────────────────
      _RS(
        flex: 2,
        buttons: [
          _B(
            label: 'SHIFT',
            bgColor: c.isShift
                ? AppColors.shiftBtnActiveBg
                : AppColors.shiftBtnBg,
            textColor: AppColors.shiftBtnText,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            onPressed: c.toggleShift,
          ),
          _B(
            label: 'ALPHA',
            bgColor: c.isAlpha
                ? AppColors.alphaBtnActiveBg
                : AppColors.alphaBtnBg,
            textColor: AppColors.alphaBtnText,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            onPressed: c.toggleAlpha,
          ),
          _B(
            label: c.angleMode == AngleMode.deg ? 'DEG' : 'RAD',
            shiftLabel: c.angleMode == AngleMode.deg ? '→RAD' : '→DEG',
            bgColor: AppColors.modeBtnBg,
            textColor: AppColors.modeBtnText,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            onPressed: c.toggleAngleMode,
          ),
          _B(
            label: 'DEL',
            bgColor: AppColors.delBtnBg,
            textColor: AppColors.delBtnText,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            onPressed: c.delete,
            onLongPress: c.allClear,
          ), // long-press DEL = AC
          _B(
            label: 'AC',
            bgColor: AppColors.acBtnBg,
            textColor: AppColors.acBtnText,
            fontSize: 13,
            fontWeight: FontWeight.w800,
            onPressed: c.allClear,
          ),
        ],
      ),

      // ── Row 1: Navigation + Fraction (flex 2) ────────
      _RS(
        flex: 2,
        buttons: [
          _B(
            label: '◀',
            bgColor: navBg,
            textColor: navArrow,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            onPressed: c.moveLeft,
          ),
          _B(
            label: '▶',
            bgColor: navBg,
            textColor: navArrow,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            onPressed: c.moveRight,
          ),
          _B(
            label: '▲',
            bgColor: navBg,
            textColor: navArrow,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            onPressed: c.moveUp,
          ),
          _B(
            label: '▼',
            bgColor: navBg,
            textColor: navArrow,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            onPressed: c.moveDown,
          ),
          _B(
            label: 'a/b',
            bgColor: fracBg,
            textColor: fracText,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            onPressed: c.pressFraction,
          ),
        ],
      ),

      // ── Row 2: Trig (flex 2) ─────────────────────────
      _RS(
        flex: 2,
        buttons: [
          _B(
            label: sinLbl(),
            shiftLabel: c.isHyp ? 'sinh⁻¹' : 'sin⁻¹',
            bgColor: AppColors.funcBtnBg,
            textColor: AppColors.funcBtnText,
            fontSize: 12,
            onPressed: c.pressSin,
          ),
          _B(
            label: cosLbl(),
            shiftLabel: c.isHyp ? 'cosh⁻¹' : 'cos⁻¹',
            bgColor: AppColors.funcBtnBg,
            textColor: AppColors.funcBtnText,
            fontSize: 12,
            onPressed: c.pressCos,
          ),
          _B(
            label: tanLbl(),
            shiftLabel: c.isHyp ? 'tanh⁻¹' : 'tan⁻¹',
            bgColor: AppColors.funcBtnBg,
            textColor: AppColors.funcBtnText,
            fontSize: 12,
            onPressed: c.pressTan,
          ),
          _B(
            label: 'xʸ',
            shiftLabel: 'y√x',
            bgColor: AppColors.funcBtnBg,
            textColor: AppColors.funcBtnText,
            fontSize: 13,
            onPressed: c.isShift ? c.pressNthRoot : c.pressPowerY,
          ),
          _B(
            label: 'HYP',
            bgColor: c.isHyp ? const Color(0xFF220A48) : AppColors.funcBtnBg,
            textColor: c.isHyp ? AppColors.statusHyp : AppColors.funcBtnText,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            onPressed: c.toggleHyp,
          ),
        ],
      ),

      // ── Row 3: Log / root / power (flex 2) ───────────
      _RS(
        flex: 2,
        buttons: [
          _B(
            label: c.isShift ? '10ˣ' : 'log',
            shiftLabel: '10ˣ',
            bgColor: AppColors.funcBtnBg,
            textColor: AppColors.funcBtnText,
            fontSize: 13,
            onPressed: c.pressLog,
          ),
          _B(
            label: c.isShift ? 'eˣ' : 'ln',
            shiftLabel: 'eˣ',
            bgColor: AppColors.funcBtnBg,
            textColor: AppColors.funcBtnText,
            fontSize: 13,
            onPressed: c.pressLn,
          ),
          _B(
            label: c.isShift ? '∛' : '√',
            shiftLabel: '∛',
            bgColor: AppColors.funcBtnBg,
            textColor: AppColors.funcBtnText,
            fontSize: 15,
            onPressed: c.pressSqrt,
          ),
          _B(
            label: c.isShift ? 'x³' : 'x²',
            shiftLabel: 'x³',
            bgColor: AppColors.funcBtnBg,
            textColor: AppColors.funcBtnText,
            fontSize: 13,
            onPressed: c.pressSquare,
          ),
          _B(
            label: 'x⁻¹',
            bgColor: AppColors.funcBtnBg,
            textColor: AppColors.funcBtnText,
            fontSize: 13,
            onPressed: c.pressReciprocal,
          ),
        ],
      ),

      // ── Row 4: π / e / ( / ) / M+ (flex 2) ──────────
      _RS(
        flex: 2,
        buttons: [
          _B(
            label: 'π',
            bgColor: AppColors.funcBtnBg,
            textColor: AppColors.funcBtnText,
            fontSize: 16,
            onPressed: c.pressPi,
          ),
          _B(
            label: 'e',
            bgColor: AppColors.funcBtnBg,
            textColor: AppColors.funcBtnText,
            fontSize: 16,
            onPressed: c.pressE,
          ),
          _B(
            label: c.isShift ? 'abs' : '(',
            shiftLabel: 'abs',
            bgColor: AppColors.funcBtnBg,
            textColor: AppColors.funcBtnText,
            fontSize: c.isShift ? 11 : 16,
            onPressed: c.pressOpenParen,
          ),
          _B(
            label: ')',
            bgColor: AppColors.funcBtnBg,
            textColor: AppColors.funcBtnText,
            fontSize: 16,
            onPressed: c.pressCloseParen,
          ),
          _B(
            label: c.isShift ? 'M−' : 'M+',
            shiftLabel: 'M−',
            alphaLabel: c.memoryHasValue ? 'MRC' : null,
            bgColor: AppColors.funcBtnBg,
            textColor: AppColors.statusMem,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            onPressed: () {
              if (c.isAlpha) {
                c.pressMemoryRecall();
              } else if (c.isShift)
                c.pressMemoryMinus();
              else
                c.pressMemoryPlus();
            },
          ),
        ],
      ),

      // ── Row 5: 7 8 9 × ÷ (flex 3) ────────────────────
      _RS(
        flex: 3,
        buttons: [
          _B.num('7', c),
          _B.num('8', c),
          _B.num('9', c),
          _B(
            label: '×',
            bgColor: AppColors.opBtnBg,
            textColor: AppColors.opBtnText,
            fontSize: 20,
            onPressed: c.pressMultiply,
          ),
          _B(
            label: '÷',
            bgColor: AppColors.opBtnBg,
            textColor: AppColors.opBtnText,
            fontSize: 20,
            onPressed: c.pressDivide,
          ),
        ],
      ),

      // ── Row 6: 4 5 6 + − (flex 3) ────────────────────
      _RS(
        flex: 3,
        buttons: [
          _B.num('4', c),
          _B.num('5', c),
          _B.num('6', c),
          _B(
            label: '+',
            bgColor: AppColors.opBtnBg,
            textColor: AppColors.opBtnText,
            fontSize: 22,
            onPressed: c.pressAdd,
          ),
          _B(
            label: '−',
            bgColor: AppColors.opBtnBg,
            textColor: AppColors.opBtnText,
            fontSize: 22,
            onPressed: c.pressSubtract,
          ),
        ],
      ),

      // ── Row 7: 1 2 3 . ×10ˣ (flex 3) ────────────────
      _RS(
        flex: 3,
        buttons: [
          _B.num('1', c),
          _B.num('2', c),
          _B.num('3', c),
          _B(
            label: '.',
            bgColor: AppColors.numBtnBg,
            textColor: AppColors.numBtnText,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            onPressed: c.pressDecimal,
          ),
          _B(
            label: '×10ˣ',
            bgColor: AppColors.numBtnBg,
            textColor: AppColors.funcBtnText,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            onPressed: c.pressEExp,
          ),
        ],
      ),

      // ── Row 8: 0(wide) ± Ans = (flex 3) ──────────────
      _RS(
        flex: 3,
        buttons: [
          _B.num('0', c, flex: 2),
          _B(
            label: '±',
            bgColor: AppColors.numBtnBg,
            textColor: AppColors.numBtnText,
            fontSize: 18,
            onPressed: c.pressNegate,
          ),
          _B(
            label: 'Ans',
            bgColor: AppColors.funcBtnBg,
            textColor: AppColors.funcBtnText,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            onPressed: c.pressAns,
          ),
          _B(
            label: '=',
            bgColor: AppColors.equalsBtnBg,
            textColor: AppColors.equalsBtnText,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            onPressed: c.calculate,
          ),
        ],
      ),
    ];
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Data classes
// ─────────────────────────────────────────────────────────────────────────────

class _RS {
  final int flex;
  final List<_B> buttons;
  const _RS({required this.flex, required this.buttons});
}

class _B {
  final String label;
  final String? shiftLabel;
  final String? alphaLabel;
  final Color bgColor;
  final Color textColor;
  final double fontSize;
  final FontWeight fontWeight;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;
  final int flex;

  const _B({
    required this.label,
    this.shiftLabel,
    this.alphaLabel,
    required this.bgColor,
    required this.textColor,
    this.fontSize = 15,
    this.fontWeight = FontWeight.w600,
    required this.onPressed,
    this.onLongPress,
    this.flex = 1,
  });

  factory _B.num(String d, CalculatorController c, {int flex = 1}) => _B(
    label: d,
    bgColor: AppColors.numBtnBg,
    textColor: AppColors.numBtnText,
    fontSize: 20,
    fontWeight: FontWeight.w500,
    flex: flex,
    onPressed: () => c.pressDigit(d),
  );
}
