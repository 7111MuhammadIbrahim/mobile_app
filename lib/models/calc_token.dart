/// Base class for all expression tokens.
abstract class CalcToken {
  String get evalStr;
  String get displayStr;
}

/// A simple text token — digit, operator, function name, constant, etc.
class SimpleToken implements CalcToken {
  final String display;
  final String eval;

  const SimpleToken(this.display, this.eval);

  @override
  String get evalStr => eval;

  @override
  String get displayStr => display;
}

/// A fraction token with mutable numerator and denominator sub-lists.
/// Renders as a stacked num/line/denom visual.
/// evalStr → ((num)/(denom))
class FractionToken implements CalcToken {
  final List<CalcToken> numerator = [];
  final List<CalcToken> denominator = [];

  FractionToken();

  @override
  String get evalStr {
    final n = numerator.isEmpty ? '0' : numerator.map((t) => t.evalStr).join();
    final d = denominator.isEmpty
        ? '1'
        : denominator.map((t) => t.evalStr).join();
    return '(($n)/($d))';
  }

  @override
  String get displayStr {
    final n = numerator.map((t) => t.displayStr).join();
    final d = denominator.map((t) => t.displayStr).join();
    return '(${n.isEmpty ? '□' : n})/(${d.isEmpty ? '□' : d})';
  }
}

/// Cursor position within the expression.
///
/// - Top-level: [topIndex] only — cursor sits between tokens in the root list.
/// - Inside a fraction: [topIndex] is the fraction's index in the root list;
///   [fracPart] is 0 for numerator / 1 for denominator;
///   [subIndex] is position within that sub-list.
class CursorPath {
  final int topIndex;
  final int? fracPart; // 0 = numerator, 1 = denominator
  final int? subIndex; // position within the sub-list

  const CursorPath.atTop(this.topIndex) : fracPart = null, subIndex = null;

  const CursorPath.inFrac(this.topIndex, this.fracPart, this.subIndex);

  bool get isTopLevel => fracPart == null;
  bool get isInFraction => fracPart != null;
  bool get isInNumerator => fracPart == 0;
  bool get isInDenominator => fracPart == 1;

  @override
  String toString() => isTopLevel
      ? 'Cursor.top($topIndex)'
      : 'Cursor.frac($topIndex, part=$fracPart, sub=$subIndex)';
}
