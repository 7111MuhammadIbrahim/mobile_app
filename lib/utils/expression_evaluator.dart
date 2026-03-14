import 'dart:math' as math;

/// Angle mode for trigonometric functions.
enum AngleMode { deg, rad }

/// A recursive-descent expression evaluator.
///
/// Supported syntax:
///   - Arithmetic: +  −  *  /  ^
///   - Implicit multiplication: 2sin(x), 2(3+4), 2pi
///   - Unary minus / plus
///   - Functions: sin cos tan asin acos atan
///                sinh cosh tanh asinh acosh atanh
///                log ln sqrt cbrt abs exp
///   - Constants: pi  e  Ans
///   - Factorial: n!
///   - Parentheses
///
/// Trig functions respect [angleMode]: DEG converts args to radians
/// and inverse-trig results back to degrees.
class ExpressionEvaluator {
  late String _src;
  late int _pos;
  final AngleMode angleMode;
  final double lastAnswer;

  ExpressionEvaluator({required this.angleMode, this.lastAnswer = 0});

  // ─── Public entry point ──────────────────────────────────

  double evaluate(String raw) {
    _src = _preprocess(raw);
    _pos = 0;
    if (_src.trim().isEmpty) throw Exception('Empty expression');
    final result = _parseExpr();
    _ws();
    if (_pos < _src.length) {
      throw FormatException('Unexpected: "${_src[_pos]}" at pos $_pos');
    }
    return result;
  }

  // ─── Pre-processing ──────────────────────────────────────

  String _preprocess(String s) {
    return s
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('π', 'pi')
        .replaceAll('−', '-') // en/em dash → hyphen-minus
        .replaceAll('\u2212', '-')
        .replaceAll(' ', '');
  }

  // ─── Grammar ─────────────────────────────────────────────
  //
  //   expr   → term  (('+' | '-') term)*
  //   term   → power (('*' | '/' | implicit) power)*
  //   power  → unary ('^' power)?        [right-associative]
  //   unary  → ('-' | '+')? primary postfix*
  //   primary→ number | '(' expr ')' | word ('(' expr ')')?
  //   postfix→ '!'

  double _parseExpr() {
    double v = _parseTerm();
    while (_pos < _src.length) {
      _ws();
      if (_peek('+')) {
        _pos++;
        v += _parseTerm();
      } else if (_peek('-')) {
        _pos++;
        v -= _parseTerm();
      } else {
        break;
      }
    }
    return v;
  }

  double _parseTerm() {
    double v = _parsePower();
    while (_pos < _src.length) {
      _ws();
      if (_peek('*')) {
        _pos++;
        v *= _parsePower();
      } else if (_peek('/')) {
        _pos++;
        final d = _parsePower();
        if (d == 0) throw Exception('Division by zero');
        v /= d;
      } else if (_isImplicit()) {
        // Implicit multiplication: 2sin(x), 2(3+4), 2pi
        v *= _parsePower();
      } else {
        break;
      }
    }
    return v;
  }

  bool _isImplicit() {
    if (_pos >= _src.length) return false;
    final c = _src[_pos];
    return c == '(' || _isAlpha(c);
  }

  double _parsePower() {
    final base = _parseUnary();
    _ws();
    if (_pos < _src.length && _src[_pos] == '^') {
      _pos++;
      final exp = _parsePower(); // right-associative
      if (base < 0 && exp != exp.truncateToDouble()) {
        throw Exception('Domain error: negative base with fractional exponent');
      }
      return math.pow(base, exp).toDouble();
    }
    return base;
  }

  double _parseUnary() {
    _ws();
    if (_pos < _src.length && _src[_pos] == '-') {
      _pos++;
      return -_parsePostfix();
    }
    if (_pos < _src.length && _src[_pos] == '+') {
      _pos++;
      return _parsePostfix();
    }
    return _parsePostfix();
  }

  double _parsePostfix() {
    double v = _parsePrimary();
    _ws();
    // Factorial
    if (_pos < _src.length && _src[_pos] == '!') {
      _pos++;
      v = _factorial(v.round()).toDouble();
    }
    return v;
  }

  double _parsePrimary() {
    _ws();
    if (_pos >= _src.length) throw Exception('Unexpected end of expression');

    final c = _src[_pos];

    // Number literal
    if (_isDigit(c) || c == '.') return _parseNumber();

    // Parenthesised expression
    if (c == '(') {
      _pos++;
      final v = _parseExpr();
      _ws();
      if (_pos < _src.length && _src[_pos] == ')') _pos++;
      return v;
    }

    // Word: function name or constant
    if (_isAlpha(c)) {
      final word = _parseWord();
      return _dispatchWord(word);
    }

    throw Exception('Unexpected character: "$c"');
  }

  // ─── Word dispatch ───────────────────────────────────────

  double _dispatchWord(String word) {
    switch (word) {
      // Constants
      case 'pi':
        return math.pi;
      case 'e':
        return math.e;
      case 'Ans':
        return lastAnswer;

      // Trig (degree-aware)
      case 'sin':
        return math.sin(_toRad(_parenExpr()));
      case 'cos':
        return math.cos(_toRad(_parenExpr()));
      case 'tan':
        final a = _toRad(_parenExpr());
        final t = math.tan(a);
        if (t.isInfinite) {
          throw Exception('Math Error: tan undefined at this angle');
        }
        return t;

      // Inverse trig (result degree-aware)
      case 'asin':
        final x = _parenExpr();
        if (x < -1 || x > 1) {
          throw Exception('Domain error: asin requires −1 ≤ x ≤ 1');
        }
        return _toDeg(math.asin(x));
      case 'acos':
        final x = _parenExpr();
        if (x < -1 || x > 1) {
          throw Exception('Domain error: acos requires −1 ≤ x ≤ 1');
        }
        return _toDeg(math.acos(x));
      case 'atan':
        return _toDeg(math.atan(_parenExpr()));

      // Hyperbolic
      case 'sinh':
        return _sinh(_parenExpr());
      case 'cosh':
        return _cosh(_parenExpr());
      case 'tanh':
        return _tanh(_parenExpr());
      case 'asinh':
        return _asinh(_parenExpr());
      case 'acosh':
        final x = _parenExpr();
        if (x < 1) throw Exception('Domain error: acosh requires x ≥ 1');
        return _acosh(x);
      case 'atanh':
        final x = _parenExpr();
        if (x.abs() >= 1) {
          throw Exception('Domain error: atanh requires |x| < 1');
        }
        return _atanh(x);

      // Logarithms
      case 'log': // base-10
        final x = _parenExpr();
        if (x <= 0) throw Exception('Domain error: log requires x > 0');
        return math.log(x) / math.ln10;
      case 'ln':
        final x = _parenExpr();
        if (x <= 0) throw Exception('Domain error: ln requires x > 0');
        return math.log(x);

      // Roots / power helpers
      case 'sqrt':
        final x = _parenExpr();
        if (x < 0) throw Exception('Domain error: sqrt requires x ≥ 0');
        return math.sqrt(x);
      case 'cbrt':
        final x = _parenExpr();
        return x >= 0
            ? math.pow(x, 1.0 / 3.0).toDouble()
            : -math.pow(-x, 1.0 / 3.0).toDouble();
      case 'abs':
        return _parenExpr().abs();
      case 'exp':
        return math.exp(_parenExpr());

      // Combinatorics — expect nCr(n,r)
      case 'nCr':
        final n = _parenExpr();
        _expectComma();
        final r = _parenExpr();
        return _nCr(n.round(), r.round()).toDouble();
      case 'nPr':
        final n = _parenExpr();
        _expectComma();
        final r = _parenExpr();
        return _nPr(n.round(), r.round()).toDouble();

      default:
        throw Exception('Unknown function: "$word"');
    }
  }

  // ─── Helpers ─────────────────────────────────────────────

  /// Parse a single parenthesised argument: (expr)
  double _parenExpr() {
    _ws();
    if (_pos >= _src.length || _src[_pos] != '(') {
      throw Exception('Expected "(" after function name');
    }
    _pos++; // skip (
    final v = _parseExpr();
    _ws();
    if (_pos < _src.length && _src[_pos] == ')') _pos++; // skip )
    return v;
  }

  void _expectComma() {
    _ws();
    if (_pos < _src.length && _src[_pos] == ',') _pos++;
  }

  double _parseNumber() {
    final start = _pos;
    while (_pos < _src.length && (_isDigit(_src[_pos]) || _src[_pos] == '.')) {
      _pos++;
    }
    // Scientific notation: 1e10, 2.5E-3
    if (_pos < _src.length && (_src[_pos] == 'e' || _src[_pos] == 'E')) {
      final saved = _pos;
      _pos++;
      if (_pos < _src.length && (_src[_pos] == '+' || _src[_pos] == '-')) {
        _pos++;
      }
      if (_pos < _src.length && _isDigit(_src[_pos])) {
        while (_pos < _src.length && _isDigit(_src[_pos])) {
          _pos++;
        }
      } else {
        _pos = saved; // backtrack — 'e' is probably the Euler constant
      }
    }
    return double.parse(_src.substring(start, _pos));
  }

  String _parseWord() {
    final start = _pos;
    while (_pos < _src.length &&
        (_isAlpha(_src[_pos]) || _isDigit(_src[_pos]))) {
      _pos++;
    }
    return _src.substring(start, _pos);
  }

  bool _peek(String c) => _pos < _src.length && _src[_pos] == c;
  bool _isDigit(String c) {
    final code = c.codeUnitAt(0);
    return code >= 48 && code <= 57;
  }

  bool _isAlpha(String c) {
    final code = c.codeUnitAt(0);
    return (code >= 65 && code <= 90) || (code >= 97 && code <= 122);
  }

  void _ws() {
    while (_pos < _src.length && _src[_pos] == ' ') {
      _pos++;
    }
  }

  // ─── Angle conversion ────────────────────────────────────

  double _toRad(double v) =>
      angleMode == AngleMode.deg ? v * math.pi / 180.0 : v;
  double _toDeg(double v) =>
      angleMode == AngleMode.deg ? v * 180.0 / math.pi : v;

  // ─── Hyperbolic ──────────────────────────────────────────

  double _sinh(double x) => (math.exp(x) - math.exp(-x)) / 2;
  double _cosh(double x) => (math.exp(x) + math.exp(-x)) / 2;
  double _tanh(double x) => _sinh(x) / _cosh(x);
  double _asinh(double x) => math.log(x + math.sqrt(x * x + 1));
  double _acosh(double x) => math.log(x + math.sqrt(x * x - 1));
  double _atanh(double x) => 0.5 * math.log((1 + x) / (1 - x));

  // ─── Combinatorics ───────────────────────────────────────

  int _factorial(int n) {
    if (n < 0) throw Exception('Domain error: factorial of negative number');
    if (n > 20) throw Exception('Overflow: factorial too large (max 20!)');
    if (n <= 1) return 1;
    return n * _factorial(n - 1);
  }

  int _nCr(int n, int r) {
    if (r < 0 || r > n) return 0;
    return _factorial(n) ~/ (_factorial(r) * _factorial(n - r));
  }

  int _nPr(int n, int r) {
    if (r < 0 || r > n) return 0;
    return _factorial(n) ~/ _factorial(n - r);
  }
}
