import 'package:flutter_test/flutter_test.dart';
import 'package:tidyalo/core/game.dart';

LevelDef _handmade() {
  return LevelDef(
    id: 0,
    room: 'bedroom',
    activeSlots: 2,
    traySlots: 2,
    queue: const ['book', 'mug', 'lamp'],
    salt: 0,
    capacity: 3,
    solution: const [0, 2, 3, 1, 4, 5, 6, 7, 8],
    items: const [
      Item(id: 0, kind: 'book', pile: 0, depth: 0, layer: 6, x: 0.18, y: 0.25),
      Item(id: 1, kind: 'mug', pile: 0, depth: 1, layer: 1, x: 0.18, y: 0.25),
      Item(id: 2, kind: 'book', pile: 1, depth: 0, layer: 5, x: 0.82, y: 0.25),
      Item(id: 3, kind: 'book', pile: 2, depth: 0, layer: 5, x: 0.18, y: 0.78),
      Item(id: 4, kind: 'mug', pile: 1, depth: 0, layer: 4, x: 0.82, y: 0.78),
      Item(id: 5, kind: 'mug', pile: 2, depth: 0, layer: 4, x: 0.50, y: 0.78),
      Item(id: 6, kind: 'lamp', pile: 3, depth: 0, layer: 4, x: 0.50, y: 0.48),
      Item(id: 7, kind: 'lamp', pile: 3, depth: 1, layer: 2, x: 0.50, y: 0.48),
      Item(id: 8, kind: 'lamp', pile: 4, depth: 0, layer: 3, x: 0.82, y: 0.50),
    ],
  );
}

void main() {
  test('a covered item cannot be taken and a match fills the basket', () {
    final level = _handmade();
    final session = Session(level);
    expect(session.tap(1), isA<TapBlocked>());
    final first = session.tap(0);
    expect(first, isA<TapOk>());
    expect(session.state.slots.firstWhere((slot) => slot.kind == 'book').filled, 1);
    expect(session.state.remaining.contains(0), isFalse);
  });

  test('the third match opens the next group and drains the tray', () {
    final level = _handmade();
    final session = Session(level);
    expect(session.tap(0), isA<TapOk>());
    expect(session.tap(2), isA<TapOk>());
    final third = session.tap(3);
    expect(third, isA<TapOk>());
    expect((third as TapOk).completed, isTrue);
    expect(session.state.slots.any((slot) => slot.kind == 'lamp'), isTrue);
    expect(session.state.slots.any((slot) => slot.kind == 'book'), isFalse);
  });

  test('a non-matching item waits in the tray until that basket opens', () {
    final level = _handmade();
    final session = Session(level);
    final parked = session.tap(6);
    expect(parked, isA<TapOk>());
    expect(session.state.tray, ['lamp']);
    session.tap(0);
    session.tap(2);
    session.tap(3);
    expect(session.state.tray.contains('lamp'), isFalse);
  });

  test('the tray refuses one more item when it is full', () {
    final level = _handmade();
    final session = Session(level);
    expect(session.tap(6), isA<TapOk>());
    expect(session.tap(8), isA<TapOk>());
    expect(session.state.tray.length, 2);
    expect(session.tap(7), isA<TapOverflow>());
    expect(session.state.remaining.contains(7), isTrue);
    session.addSlots(2);
    expect(session.tap(7), isA<TapOk>());
  });

  test('undo puts the item back', () {
    final level = _handmade();
    final session = Session(level);
    session.tap(0);
    expect(session.undo(), isTrue);
    expect(session.state.remaining.contains(0), isTrue);
    expect(session.usedUndo, isTrue);
    expect(session.stars, 0);
  });
}
