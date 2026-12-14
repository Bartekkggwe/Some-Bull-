import 'package:dartchess/dartchess.dart' as dc;
import 'package:flutter_test/flutter_test.dart';
import '../lib/ashen_oath.dart';

void main() {
  test('64 sectors map to unique rule-library squares', () {
    expect(cells.toSet().length, 64);
    expect(roles.length, 6);
  });
  test('legal moves and checkmate use the upstream engine', () {
    dc.Position p = dc.Chess.initial;
    for (final uci in ['f2f3', 'e7e5', 'g2g4', 'd8h4']) {
      final move = dc.NormalMove.fromUci(uci);
      expect(p.isLegal(move), true);
      p = p.play(move);
    }
    expect(p.isCheckmate, true);
  });
  test('illegal movement cannot pass through friendly units', () {
    final move = dc.NormalMove.fromUci('a1a5');
    expect(dc.Chess.initial.isLegal(move), false);
  });
}
