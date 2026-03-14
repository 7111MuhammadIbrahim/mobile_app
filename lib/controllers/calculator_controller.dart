import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/calc_token.dart';
import '../utils/expression_evaluator.dart';

export '../models/calc_token.dart';
export '../utils/expression_evaluator.dart' show AngleMode;

enum ModifierState { none, shift, alpha }

class CalculatorController extends ChangeNotifier {
  // ─── Expression ──────────────────────────────────────────
  final List<CalcToken> _tokens = [];
  CursorPath _cursor = const CursorPath.atTop(0);

  // ─── Result ──────────────────────────────────────────────
  String _result = '';
  bool _isError = false;
  bool _justCalculated = false;

  // ─── Mode ────────────────────────────────────────────────
  ModifierState _modifier = ModifierState.none;
  bool _isHyp = false;
  AngleMode _angleMode = AngleMode.deg;

  // ─── Memory ──────────────────────────────────────────────
  double _lastAnswer = 0.0;
  double _memory = 0.0;
  bool _memoryHasValue = false;

  // ─── Getters ─────────────────────────────────────────────
  List<CalcToken> get tokens => _tokens;
  CursorPath get cursor => _cursor;
  String get result => _result;
  bool get isError => _isError;
  bool get hasResult => _result.isNotEmpty;
  bool get justCalculated => _justCalculated;
  bool get isEmpty => _tokens.isEmpty;
  ModifierState get modifier => _modifier;
  bool get isShift => _modifier == ModifierState.shift;
  bool get isAlpha => _modifier == ModifierState.alpha;
  bool get isHyp => _isHyp;
  AngleMode get angleMode => _angleMode;
  double get memory => _memory;
  bool get memoryHasValue => _memoryHasValue;

  // ─── Haptics ─────────────────────────────────────────────
  void _light() => HapticFeedback.lightImpact();
  void _medium() => HapticFeedback.mediumImpact();

  // ─── Core token manipulation ─────────────────────────────

  void _insertToken(CalcToken token) {
    if (_cursor.isTopLevel) {
      _tokens.insert(_cursor.topIndex, token);
      _cursor = CursorPath.atTop(_cursor.topIndex + 1);
    } else {
      final frac = _tokens[_cursor.topIndex] as FractionToken;
      final list = _cursor.isInNumerator ? frac.numerator : frac.denominator;
      list.insert(_cursor.subIndex!, token);
      _cursor = CursorPath.inFrac(
        _cursor.topIndex,
        _cursor.fracPart!,
        _cursor.subIndex! + 1,
      );
    }
  }

  void _deleteAtCursor() {
    if (_cursor.isTopLevel) {
      final idx = _cursor.topIndex;
      if (idx > 0) {
        _tokens.removeAt(idx - 1);
        _cursor = CursorPath.atTop(idx - 1);
      }
    } else {
      final frac = _tokens[_cursor.topIndex] as FractionToken;
      final list = _cursor.isInNumerator ? frac.numerator : frac.denominator;
      final sub = _cursor.subIndex!;

      if (sub > 0) {
        list.removeAt(sub - 1);
        _cursor = CursorPath.inFrac(
          _cursor.topIndex,
          _cursor.fracPart!,
          sub - 1,
        );
      } else if (_cursor.isInDenominator) {
        // Backspace at denominator[0] → jump to end of numerator
        _cursor = CursorPath.inFrac(_cursor.topIndex, 0, frac.numerator.length);
      } else {
        // Backspace at numerator[0]
        if (frac.numerator.isEmpty && frac.denominator.isEmpty) {
          // Remove the entire empty fraction and step back to top level
          final ti = _cursor.topIndex;
          _tokens.removeAt(ti);
          _cursor = CursorPath.atTop(ti.clamp(0, _tokens.length));
        } else {
          // Fraction has content — exit to top-level left of fraction
          // without deleting it (preserves the user's work)
          _cursor = CursorPath.atTop(_cursor.topIndex);
        }
      }
    }
  }

  // ─── State helpers ───────────────────────────────────────

  void _startFresh() {
    _tokens.clear();
    _cursor = const CursorPath.atTop(0);
    _result = '';
    _isError = false;
    _justCalculated = false;
  }

  void _handlePostResult({bool operatorPressed = false}) {
    if (!_justCalculated && !_isError) return;
    if (_isError) {
      _startFresh();
      return;
    }
    if (operatorPressed && _result.isNotEmpty) {
      _tokens.clear();
      _tokens.add(SimpleToken(_result, _lastAnswer.toString()));
      _cursor = CursorPath.atTop(1);
      _result = '';
      _justCalculated = false;
    } else {
      _startFresh();
    }
  }

  void _clearModifiers() => _modifier = ModifierState.none;

  // ─── Operator guard ──────────────────────────────────────
  //
  // Prevents ×, ÷, + from appearing:
  //   • as the very first token in the active context
  //   • immediately after an open-paren (  or after a comma

  bool _canInsertBinaryOp(String evalOp) {
    // Unary minus and unary plus are always valid
    if (evalOp == '-' || evalOp == '+') return true;

    final list = _activeList();
    final pos = _activeCursorIndex();

    // First slot in context — no binary op allowed (except - / +)
    if (pos == 0) return false;

    final prev = list[pos - 1];
    if (prev is SimpleToken) {
      final e = prev.eval;
      // After opening paren, comma, or another binary op — block
      if (e == '(' ||
          e == ',' ||
          e == '+' ||
          e == '-' ||
          e == '*' ||
          e == '/') {
        return false;
      }
    }
    return true;
  }

  // ─── Modifier toggles ────────────────────────────────────

  void toggleShift() {
    _light();
    _modifier = isShift ? ModifierState.none : ModifierState.shift;
    notifyListeners();
  }

  void toggleAlpha() {
    _light();
    _modifier = isAlpha ? ModifierState.none : ModifierState.alpha;
    notifyListeners();
  }

  void toggleHyp() {
    _light();
    _isHyp = !_isHyp;
    _modifier = ModifierState.none;
    notifyListeners();
  }

  void toggleAngleMode() {
    _light();
    _angleMode = _angleMode == AngleMode.deg ? AngleMode.rad : AngleMode.deg;
    notifyListeners();
  }

  // ─── Digit / decimal ─────────────────────────────────────

  void pressDigit(String d) {
    _light();
    _handlePostResult();
    _insertToken(SimpleToken(d, d));
    _clearModifiers();
    notifyListeners();
  }

  void pressDecimal() {
    _light();
    _handlePostResult();
    final list = _activeList();
    final pos = _activeCursorIndex();
    bool hasDot = false;
    for (int i = pos - 1; i >= 0; i--) {
      final t = list[i];
      if (t is SimpleToken) {
        if (t.eval == '.') {
          hasDot = true;
          break;
        }
        if (!RegExp(r'[\d]').hasMatch(t.eval)) break;
      } else
        break;
    }
    if (hasDot) return;
    _insertToken(const SimpleToken('.', '.'));
    _clearModifiers();
    notifyListeners();
  }

  List<CalcToken> _activeList() {
    if (_cursor.isTopLevel) return _tokens;
    if (_cursor.topIndex >= _tokens.length) return _tokens;
    final tok = _tokens[_cursor.topIndex];
    if (tok is! FractionToken) return _tokens;
    return _cursor.isInNumerator ? tok.numerator : tok.denominator;
  }

  int _activeCursorIndex() =>
      _cursor.isTopLevel ? _cursor.topIndex : _cursor.subIndex!;

  // ─── Generic function insertion ──────────────────────────

  void pressFunc(String display, String eval) {
    _light();
    _handlePostResult();
    _insertToken(SimpleToken(display, eval));
    _clearModifiers();
    notifyListeners();
  }

  // ─── Trig ────────────────────────────────────────────────

  void pressSin() {
    if (isShift)
      pressFunc(isHyp ? 'sinh⁻¹(' : 'sin⁻¹(', isHyp ? 'asinh(' : 'asin(');
    else
      pressFunc(isHyp ? 'sinh(' : 'sin(', isHyp ? 'sinh(' : 'sin(');
  }

  void pressCos() {
    if (isShift)
      pressFunc(isHyp ? 'cosh⁻¹(' : 'cos⁻¹(', isHyp ? 'acosh(' : 'acos(');
    else
      pressFunc(isHyp ? 'cosh(' : 'cos(', isHyp ? 'cosh(' : 'cos(');
  }

  void pressTan() {
    if (isShift)
      pressFunc(isHyp ? 'tanh⁻¹(' : 'tan⁻¹(', isHyp ? 'atanh(' : 'atan(');
    else
      pressFunc(isHyp ? 'tanh(' : 'tan(', isHyp ? 'tanh(' : 'tan(');
  }

  // ─── Log / root / power ──────────────────────────────────

  void pressLog() =>
      isShift ? pressFunc('10^(', '10^(') : pressFunc('log(', 'log(');
  void pressLn() => isShift ? pressFunc('e^(', 'e^(') : pressFunc('ln(', 'ln(');

  void pressSqrt() =>
      isShift ? pressFunc('∛(', 'cbrt(') : pressFunc('√(', 'sqrt(');

  void pressSquare() {
    _light();
    _handlePostResult(operatorPressed: true);
    isShift
        ? _insertToken(const SimpleToken('³', '^3'))
        : _insertToken(const SimpleToken('²', '^2'));
    _clearModifiers();
    notifyListeners();
  }

  void pressPowerY() {
    _light();
    _handlePostResult(operatorPressed: true);
    _insertToken(const SimpleToken('^', '^'));
    _clearModifiers();
    notifyListeners();
  }

  void pressNthRoot() => pressFunc('^(1/(', '^(1/(');

  void pressReciprocal() {
    _light();
    _handlePostResult(operatorPressed: true);
    _insertToken(const SimpleToken('⁻¹', '^(-1)'));
    _clearModifiers();
    notifyListeners();
  }

  // ─── Constants ───────────────────────────────────────────

  void pressPi() => pressFunc('π', 'pi');
  void pressE() => pressFunc('e', 'e');
  void pressAns() => pressFunc('Ans', 'Ans');

  void pressEExp() {
    _light();
    _handlePostResult(operatorPressed: true);
    _insertToken(const SimpleToken('×10^', '*10^'));
    _clearModifiers();
    notifyListeners();
  }

  // ─── Parens ──────────────────────────────────────────────

  void pressOpenParen() {
    if (isShift) {
      pressFunc('abs(', 'abs(');
      return;
    }
    pressFunc('(', '(');
  }

  void pressCloseParen() => pressFunc(')', ')');

  void pressNegate() {
    _light();
    _handlePostResult();
    // Use proper unicode minus in display; eval stays ASCII
    _insertToken(const SimpleToken('(−', '(-'));
    _clearModifiers();
    notifyListeners();
  }

  // ─── Fraction ────────────────────────────────────────────

  void pressFraction() {
    _light();
    if (!_cursor.isTopLevel) return;
    _handlePostResult();

    final frac = FractionToken();
    int insertIdx = _cursor.topIndex;

    // Scoop contiguous number tokens (digits + decimal point) immediately
    // to the left of the cursor into the fraction numerator.
    // e.g.  [1][2][3]|  →  frac(num:[1][2][3], den:[]) cursor→den[0]
    //        [5][.][2]|  →  frac(num:[5][.][2], den:[]) cursor→den[0]
    int scoopStart = insertIdx;
    for (int i = insertIdx - 1; i >= 0; i--) {
      final t = _tokens[i];
      if (t is SimpleToken && RegExp(r'^[\d.]$').hasMatch(t.eval)) {
        scoopStart = i;
      } else {
        break;
      }
    }

    if (scoopStart < insertIdx) {
      // Pull those tokens out and into the numerator
      final scooped = _tokens.sublist(scoopStart, insertIdx).toList();
      _tokens.removeRange(scoopStart, insertIdx);
      frac.numerator.addAll(scooped);
      insertIdx = scoopStart;
      _tokens.insert(insertIdx, frac);
      // Land in denominator ready for the user to type the bottom
      _cursor = CursorPath.inFrac(insertIdx, 1, 0);
    } else {
      // Nothing to scoop — empty fraction, cursor in numerator
      _tokens.insert(insertIdx, frac);
      _cursor = CursorPath.inFrac(insertIdx, 0, 0);
    }

    _clearModifiers();
    notifyListeners();
  }

  // ─── Operators ───────────────────────────────────────────

  /// Replaces a trailing operator at the cursor position (both top-level
  /// and inside a fraction sub-list) before inserting the new one.
  void _replaceTrailingOp() {
    final list = _activeList();
    final pos = _activeCursorIndex();
    if (pos <= 0) return;

    final prev = list[pos - 1];
    if (prev is! SimpleToken) return;
    if (!const ['+', '-', '*', '/'].contains(prev.eval)) return;

    list.removeAt(pos - 1);
    if (_cursor.isTopLevel) {
      _cursor = CursorPath.atTop(pos - 1);
    } else {
      _cursor = CursorPath.inFrac(_cursor.topIndex, _cursor.fracPart!, pos - 1);
    }
  }

  void _pressOp(String d, String e) {
    _light();
    if (_isError) return;

    // Check if this binary operator is valid at the current position
    if (!_canInsertBinaryOp(e)) return;

    _handlePostResult(operatorPressed: true);
    _replaceTrailingOp();
    _insertToken(SimpleToken(d, e));
    _clearModifiers();
    notifyListeners();
  }

  void pressAdd() => _pressOp('+', '+');
  void pressSubtract() => _pressOp('−', '-');
  void pressMultiply() => _pressOp('×', '*');
  void pressDivide() => _pressOp('÷', '/');

  // ─── Memory ──────────────────────────────────────────────

  void pressMemoryPlus() {
    _medium();
    if (_result.isNotEmpty && !_isError) {
      _memory += _lastAnswer;
      _memoryHasValue = true;
    }
    _clearModifiers();
    notifyListeners();
  }

  void pressMemoryMinus() {
    _medium();
    if (_result.isNotEmpty && !_isError) {
      _memory -= _lastAnswer;
      _memoryHasValue = true;
    }
    _clearModifiers();
    notifyListeners();
  }

  void pressMemoryRecall() {
    _light();
    _handlePostResult();
    final s = CalculatorController.formatNumber(_memory);
    _insertToken(SimpleToken(s, _memory.toString()));
    _clearModifiers();
    notifyListeners();
  }

  void pressMemoryClear() {
    _medium();
    _memory = 0;
    _memoryHasValue = false;
    _clearModifiers();
    notifyListeners();
  }

  // ─── Delete / Clear ──────────────────────────────────────

  void delete() {
    _light();
    if (_isError || _justCalculated) {
      _startFresh();
      notifyListeners();
      return;
    }
    _deleteAtCursor();
    notifyListeners();
  }

  void allClear() {
    _medium();
    _startFresh();
    _modifier = ModifierState.none;
    _isHyp = false;
    notifyListeners();
  }

  // ─── Cursor navigation ───────────────────────────────────

  void moveLeft() {
    _light();
    if (_cursor.isTopLevel) {
      final idx = _cursor.topIndex;
      if (idx > 0) {
        final prev = _tokens[idx - 1];
        _cursor = (prev is FractionToken)
            ? CursorPath.inFrac(idx - 1, 1, prev.denominator.length)
            : CursorPath.atTop(idx - 1);
      }
      // else: already at start, do nothing
    } else {
      final sub = _cursor.subIndex!;
      if (sub > 0) {
        _cursor = CursorPath.inFrac(
          _cursor.topIndex,
          _cursor.fracPart!,
          sub - 1,
        );
      } else if (_cursor.isInDenominator) {
        // Denominator start → end of numerator
        final frac = _tokens[_cursor.topIndex] as FractionToken;
        _cursor = CursorPath.inFrac(_cursor.topIndex, 0, frac.numerator.length);
      } else {
        // Numerator start → exit to top-level left of fraction
        _cursor = CursorPath.atTop(_cursor.topIndex);
      }
    }
    notifyListeners();
  }

  void moveRight() {
    _light();
    if (_cursor.isTopLevel) {
      final idx = _cursor.topIndex;
      if (idx < _tokens.length) {
        final next = _tokens[idx];
        _cursor = (next is FractionToken)
            ? CursorPath.inFrac(idx, 0, 0)
            : CursorPath.atTop(idx + 1);
      }
      // else: already at end, do nothing
    } else {
      final frac = _tokens[_cursor.topIndex] as FractionToken;
      final list = _cursor.isInNumerator ? frac.numerator : frac.denominator;
      final sub = _cursor.subIndex!;
      if (sub < list.length) {
        _cursor = CursorPath.inFrac(
          _cursor.topIndex,
          _cursor.fracPart!,
          sub + 1,
        );
      } else if (_cursor.isInNumerator) {
        // End of numerator → start of denominator
        _cursor = CursorPath.inFrac(_cursor.topIndex, 1, 0);
      } else {
        // End of denominator → exit to top-level right of fraction
        _cursor = CursorPath.atTop(_cursor.topIndex + 1);
      }
    }
    notifyListeners();
  }

  void moveUp() {
    _light();
    // Only acts when cursor is in denominator
    if (_cursor.isInDenominator) {
      final frac = _tokens[_cursor.topIndex] as FractionToken;
      final clamped = _cursor.subIndex!.clamp(0, frac.numerator.length);
      _cursor = CursorPath.inFrac(_cursor.topIndex, 0, clamped);
      notifyListeners();
    }
    // At top level: no-op (nothing to move up to)
  }

  void moveDown() {
    _light();
    // Only acts when cursor is in numerator
    if (_cursor.isInNumerator) {
      final frac = _tokens[_cursor.topIndex] as FractionToken;
      final clamped = _cursor.subIndex!.clamp(0, frac.denominator.length);
      _cursor = CursorPath.inFrac(_cursor.topIndex, 1, clamped);
      notifyListeners();
    }
    // At top level: no-op
  }

  // ─── Evaluate ────────────────────────────────────────────

  void calculate() {
    _light();
    if (_tokens.isEmpty) return;
    final evalStr = _tokens.map((t) => t.evalStr).join();
    if (evalStr.trim().isEmpty) return;

    try {
      final value = ExpressionEvaluator(
        angleMode: _angleMode,
        lastAnswer: _lastAnswer,
      ).evaluate(evalStr);

      if (value.isNaN) throw Exception('Math Error');
      if (value.isInfinite) {
        _result = value > 0 ? '+∞' : '−∞';
        _isError = true;
        _justCalculated = true;
        notifyListeners();
        return;
      }
      _lastAnswer = value;
      _result = formatNumber(value);
      _isError = false;
      _justCalculated = true;
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      _result =
          msg.startsWith('Domain') ||
              msg.startsWith('Math') ||
              msg.startsWith('Division')
          ? msg
          : 'Syntax ERROR';
      _isError = true;
      _justCalculated = true;
    }

    _clearModifiers();
    notifyListeners();
  }

  // ─── Number formatting ───────────────────────────────────

  static String formatNumber(double v) {
    if (v == 0) return '0';
    final abs = v.abs();
    if (v == v.truncateToDouble() && abs < 1e15) return v.toStringAsFixed(0);
    if (abs >= 1e10 || (abs < 1e-4 && abs > 0)) {
      return v
          .toStringAsExponential(6)
          .replaceAllMapped(
            RegExp(r'e([+-]?)(\d+)$'),
            (m) => '×10^${m[1] == '-' ? '-' : ''}${int.parse(m[2]!)}',
          );
    }
    String s = v.toStringAsPrecision(10);
    if (s.contains('.')) {
      s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return s;
  }
}
