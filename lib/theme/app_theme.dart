import 'package:flutter/material.dart';

class AppColors {
  // ── Body ──────────────────────────────────────────────────
  static const Color bodyBg = Color(0xFF0D0D1A);
  static const Color bodyBorder = Color(0xFF1A1A30);

  // ── LCD Display ───────────────────────────────────────────
  static const Color lcdBg = Color(0xFF081828);
  static const Color lcdBgAlt = Color(0xFF091F30);
  static const Color lcdBorder = Color(0xFF1A3A6C);
  static const Color lcdExprText = Color(0xFF7FC8F8);
  static const Color lcdResultText = Color(0xFFDAF0FF);
  static const Color lcdDimText = Color(0xFF3A6A9A);
  static const Color lcdErrorText = Color(0xFFFF6B6B);

  // ── Status indicators ─────────────────────────────────────
  static const Color statusDeg = Color(0xFF7FC8F8);
  static const Color statusShift = Color(0xFFFFB347);
  static const Color statusAlpha = Color(0xFF98E2C6);
  static const Color statusHyp = Color(0xFFE89CFF);
  static const Color statusMem = Color(0xFFFFE58A);
  static const Color statusInactive = Color(0xFF203040);

  // ── Control row (Row 0) ───────────────────────────────────
  static const Color shiftBtnBg = Color(0xFF1E3A00);
  static const Color shiftBtnActiveBg = Color(0xFF3A6A00);
  static const Color shiftBtnText = Color(0xFF8FD060);

  static const Color alphaBtnBg = Color(0xFF1A0A3A);
  static const Color alphaBtnActiveBg = Color(0xFF3A1A70);
  static const Color alphaBtnText = Color(0xFF98C8FF);

  static const Color modeBtnBg = Color(0xFF1A1A2E);
  static const Color modeBtnText = Color(0xFFB0B0CC);

  static const Color delBtnBg = Color(0xFF2E1020);
  static const Color delBtnText = Color(0xFFFF8FAF);

  static const Color acBtnBg = Color(0xFF3A0A0A);
  static const Color acBtnText = Color(0xFFFF6060);

  // ── Function buttons (Rows 1–3) ───────────────────────────
  static const Color funcBtnBg = Color(0xFF0F182A);
  static const Color funcBtnText = Color(0xFF7EB8E8);
  static const Color funcBtnBorder = Color(0xFF1A2A40);

  // ── Number buttons (Rows 4–7) ─────────────────────────────
  static const Color numBtnBg = Color(0xFF181828);
  static const Color numBtnText = Color(0xFFE8ECF8);
  static const Color numBtnBorder = Color(0xFF252538);

  // ── Operator buttons ──────────────────────────────────────
  static const Color opBtnBg = Color(0xFF0E2040);
  static const Color opBtnText = Color(0xFF90CAF9);

  // ── Equals ────────────────────────────────────────────────
  static const Color equalsBtnBg = Color(0xFF0D3080);
  static const Color equalsBtnText = Color(0xFFE3F2FD);

  // ── Shift label colors (shown above buttons) ──────────────
  static const Color shiftLabelColor = Color(0xFFFFB347);
  static const Color alphaLabelColor = Color(0xFF98E2C6);

  // ── Shadow ────────────────────────────────────────────────
  static const Color btnShadow = Color(0x66000000);
  static const Color btnHighlight = Color(0x14FFFFFF);
}

class AppTextStyles {
  static const TextStyle lcdExpression = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.8,
    height: 1.3,
    color: AppColors.lcdExprText,
    fontFamily: 'monospace',
  );

  static const TextStyle lcdResult = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w300,
    letterSpacing: 2.5,
    color: AppColors.lcdResultText,
    fontFamily: 'monospace',
  );

  static const TextStyle statusLabel = TextStyle(
    fontSize: 9.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    color: AppColors.statusInactive,
  );

  static const TextStyle btnPrimary = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

  static const TextStyle btnPrimarySmall = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

  static const TextStyle btnShiftLabel = TextStyle(
    fontSize: 8,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
    color: AppColors.shiftLabelColor,
  );

  static const TextStyle btnAlphaLabel = TextStyle(
    fontSize: 8,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
    color: AppColors.alphaLabelColor,
  );
}
