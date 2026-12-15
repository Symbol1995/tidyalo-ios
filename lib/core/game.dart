import 'dart:math' as math;

/// Seeded generator shared by level building. Matches a small integer LCG so
/// the same seed always lays out the same room.
class Rng {
  Rng(int seed) : s = (seed & 0x7fffffff) == 0 ? 1 : seed & 0x7fffffff;

  int s;

  int next() {
    s = (1664525 * s + 1013904223) & 0x7fffffff;
    return s;
  }

  double nextDouble() => next() / 0x7fffffff;

  int nextInt(int n) => next() % n;

  T pick<T>(List<T> xs) => xs[nextInt(xs.length)];

  List<T> shuffled<T>(List<T> xs) {
    final arr = [...xs];
    for (var i = arr.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final tmp = arr[i];
      arr[i] = arr[j];
      arr[j] = tmp;
    }
    return arr;
  }
}

class Spec {
  const Spec({
    required this.cats,
    required this.active,
    required this.tray,
    required this.piles,
    required this.park,
  });

  final int cats;
  final int active;
  final int tray;
  final int piles;
  final double park;
}

/// Item count is categories × 4. Three plaques early, four later. The visible
/// mound also includes scenery pieces that are not part of the puzzle.
Spec specFor(int levelId) {
  final active = levelId <= 32 ? 3 : 4;
  if (levelId <= 12) {
    return Spec(cats: 6, active: active, tray: 7, piles: 3, park: 0.18);
  }
  if (levelId <= 24) {
    return Spec(cats: 8, active: active, tray: 7, piles: 3, park: 0.18);
  }
  if (levelId <= 40) {
    return Spec(cats: 10, active: active, tray: 7, piles: 3, park: 0.16);
  }
  if (levelId <= 55) {
    return Spec(cats: 11, active: active, tray: 7, piles: 3, park: 0.16);
  }
  if (levelId <= 70) {
    return Spec(cats: 12, active: active, tray: 7, piles: 3, park: 0.14);
  }
  if (levelId <= 85) {
    return Spec(cats: 13, active: active, tray: 7, piles: 3, park: 0.14);
  }
  if (levelId <= 100) {
    return Spec(cats: 14, active: active, tray: 7, piles: 3, park: 0.12);
  }
  return Spec(cats: 15, active: active, tray: 7, piles: 3, park: 0.12);
}

/// Sprite width as a fraction of the room width. Height is the same pixel size
/// on a tall phone, stored in room-height units.
const double moundSprite = 0.30;
const double moundAspect = 0.46;

const roomOrder = <String>[
  'bedroom',
  'kitchen',
  'bathroom',
  'study',
  'kids',
  'living',
  'garage',
  'laundry',
  'balcony',
  'nursery',
  'hallway',
  'pantry',
];

const roomKinds = <String, List<String>>{
  'bedroom': [
    'pillow',
    'blanket',
    'lamp',
    'book',
    'slipper',
    'alarm',
    'frame',
    'plant',
  ],
  'kitchen': [
    'mug',
    'plate',
    'spoon',
    'apple',
    'jar',
    'teapot',
    'pan',
    'bottle',
  ],
  'bathroom': [
    'soap',
    'towel',
    'brush',
    'candle',
    'mirror',
    'duck',
    'bottle',
    'plant',
  ],
  'study': [
    'pencil',
    'notebook',
    'globe',
    'headphones',
    'lamp',
    'book',
    'frame',
    'mug',
  ],
  'kids': [
    'teddy',
    'block',
    'crayon',
    'ball',
    'book',
    'pillow',
    'lamp',
    'plant',
  ],
  'living': [
    'cushion',
    'remote',
    'vase',
    'clock',
    'book',
    'blanket',
    'lamp',
    'frame',
  ],
  'garage': ['glove', 'box', 'paint', 'boot', 'bottle', 'lamp', 'brush', 'jar'],
  'laundry': [
    'basket',
    'yarn',
    'iron',
    'hanger',
    'soap',
    'towel',
    'bottle',
    'plant',
  ],
  'balcony': [
    'flower',
    'watering',
    'seed',
    'trowel',
    'vase',
    'plant',
    'glove',
    'mug',
  ],
  'nursery': [
    'teddy',
    'blanket',
    'bottle',
    'duck',
    'lamp',
    'book',
    'pillow',
    'frame',
  ],
  'hallway': [
    'key',
    'umbrella',
    'shoe',
    'mail',
    'plant',
    'frame',
    'lamp',
    'basket',
  ],
  'pantry': ['jar', 'can', 'spice', 'bag', 'bottle', 'apple', 'box', 'mug'],
};

String roomForLevel(int id) => roomOrder[((id - 1) ~/ 8) % roomOrder.length];

const levelCount = 110;
const chapterSize = 8;

int get chapterCount => ((levelCount - 1) ~/ chapterSize) + 1;

(int start, int end) chapterBounds(int chapter) {
  final start = chapter * chapterSize + 1;
  final end = math.min(start + chapterSize - 1, levelCount);
  return (start, end);
}

class Item {
  const Item({
    required this.id,
    required this.kind,
    required this.pile,
    required this.depth,
    required this.layer,
    required this.x,
    required this.y,
    this.w = 0.22,
    this.h = 0.20,
    this.rot = 0,
  });

  final int id;
  final String kind;
  final int pile;
  final int depth;
  final int layer;
  final double x;
  final double y;
  final double w;
  final double h;
  final double rot;

  Item copyWith({double? x, double? y, double? rot}) => Item(
    id: id,
    kind: kind,
    pile: pile,
    depth: depth,
    layer: layer,
    x: x ?? this.x,
    y: y ?? this.y,
    w: w,
    h: h,
    rot: rot ?? this.rot,
  );
}

class LevelDef {
  const LevelDef({
    required this.id,
    required this.room,
    required this.activeSlots,
    required this.traySlots,
    required this.queue,
    required this.items,
    required this.solution,
    required this.salt,
    this.capacity = boxSize,
    this.scenery = const [],
  });

  /// How many of one kind fill a plaque. Campaign levels use 4.
  static const boxSize = 4;

  final int capacity;

  final int id;
  final String room;
  final int activeSlots;
  final int traySlots;
  final List<String> queue;
  final List<Item> items;

  /// Extra sprites that thicken the mound. They are never tappable.
  final List<Item> scenery;
  final List<int> solution;
  final int salt;
}

class Slot {
  const Slot(this.kind, this.filled);

  final String kind;
  final int filled;
}

class EngineState {
  const EngineState({
    required this.remaining,
    required this.tray,
    required this.slots,
    required this.upcoming,
  });

  final Set<int> remaining;
  final List<String> tray;
  final List<Slot> slots;
  final List<String> upcoming;

  bool get isClear =>
      remaining.isEmpty &&
      tray.isEmpty &&
      upcoming.isEmpty &&
      slots.every((slot) => slot.filled == 0);
}

sealed class TapResult {}

class TapOk extends TapResult {
  TapOk(this.state, {required this.won, required this.completed});

  final EngineState state;
  final bool won;
  final bool completed;
}

class TapBlocked extends TapResult {}

class TapOverflow extends TapResult {}

class Engine {
  Engine._();

  static bool overlaps(Item upper, Item lower) {
    final ax = upper.x - upper.w / 2;
    final ay = upper.y - upper.h / 2;
    final bx = lower.x - lower.w / 2;
    final by = lower.y - lower.h / 2;
    final ix = math
        .max(0, math.min(ax + upper.w, bx + lower.w) - math.max(ax, bx))
        .toDouble();
    final iy = math
        .max(0, math.min(ay + upper.h, by + lower.h) - math.max(ay, by))
        .toDouble();
    final inter = ix * iy;
    if (inter <= 0) return false;
    if (upper.x >= bx &&
        upper.x <= bx + lower.w &&
        upper.y >= by &&
        upper.y <= by + lower.h) {
      return true;
    }
    return inter / (lower.w * lower.h) > 0.22;
  }

  static List<int> freeIds(List<Item> items, Set<int> remaining) {
    final byId = {for (final item in items) item.id: item};
    final ids = remaining.toList()..sort();
    final free = <int>[];
    for (final id in ids) {
      final item = byId[id]!;
      var covered = false;
      for (final otherId in ids) {
        if (otherId == id) continue;
        final other = byId[otherId]!;
        if (other.layer > item.layer && overlaps(other, item)) {
          covered = true;
          break;
        }
      }
      if (!covered) free.add(id);
    }
    return free;
  }

  static EngineState initial(LevelDef level) {
    return EngineState(
      remaining: {for (final item in level.items) item.id},
      tray: const [],
      slots: [
        for (final kind in level.queue.take(level.activeSlots)) Slot(kind, 0),
      ],
      upcoming: level.queue.skip(level.activeSlots).toList(),
    );
  }

  static ({List<Slot> slots, List<String> upcoming, List<String> tray}) _drain(
    List<Slot> slotsIn,
    List<String> upcomingIn,
    List<String> trayIn,
    int capacity,
  ) {
    final slots = [for (final slot in slotsIn) Slot(slot.kind, slot.filled)];
    final upcoming = [...upcomingIn];
    final tray = [...trayIn];
    var changed = true;
    while (changed) {
      changed = false;
      var i = 0;
      while (i < slots.length) {
        final kind = slots[i].kind;
        var filled = slots[i].filled;
        while (filled < capacity && tray.contains(kind)) {
          tray.remove(kind);
          filled++;
          changed = true;
        }
        slots[i] = Slot(kind, filled);
        if (filled >= capacity) {
          if (upcoming.isNotEmpty) {
            slots[i] = Slot(upcoming.removeAt(0), 0);
          } else {
            slots.removeAt(i);
            i -= 1;
          }
          changed = true;
          i = 0;
          continue;
        }
        i++;
      }
    }
    return (slots: slots, upcoming: upcoming, tray: tray);
  }

  static bool _completed(EngineState before, EngineState after) {
    for (final slot in before.slots) {
      final now = after.slots.where((candidate) => candidate.kind == slot.kind);
      if (now.isEmpty || now.first.filled < slot.filled) return true;
    }
    return false;
  }

  static TapResult tap({
    required LevelDef level,
    required List<Item> items,
    required EngineState state,
    required int itemId,
    required int traySlots,
  }) {
    if (!state.remaining.contains(itemId)) return TapBlocked();
    if (!freeIds(items, state.remaining).contains(itemId)) return TapBlocked();
    final kind = items.firstWhere((item) => item.id == itemId).kind;
    final remaining = {...state.remaining}..remove(itemId);
    final tray = [...state.tray];
    final slots = [...state.slots];
    final upcoming = [...state.upcoming];
    final index = slots.indexWhere(
      (slot) => slot.kind == kind && slot.filled < level.capacity,
    );
    if (index >= 0) {
      final filled = slots[index].filled + 1;
      slots[index] = Slot(kind, filled);
      if (filled >= level.capacity) {
        if (upcoming.isNotEmpty) {
          slots[index] = Slot(upcoming.removeAt(0), 0);
        } else {
          slots.removeAt(index);
        }
      }
      final drained = _drain(slots, upcoming, tray, level.capacity);
      final next = EngineState(
        remaining: remaining,
        tray: drained.tray,
        slots: drained.slots,
        upcoming: drained.upcoming,
      );
      return TapOk(next, won: next.isClear, completed: _completed(state, next));
    }
    if (tray.length >= traySlots) return TapOverflow();
    tray.add(kind);
    final next = EngineState(
      remaining: remaining,
      tray: tray,
      slots: slots,
      upcoming: upcoming,
    );
    return TapOk(next, won: next.isClear, completed: false);
  }

  static bool replay(
    LevelDef level, {
    List<Item>? items,
    List<int>? order,
    int? traySlots,
  }) {
    final layout = items ?? level.items;
    final steps = order ?? level.solution;
    var state = initial(level);
    for (var i = 0; i < steps.length; i++) {
      final result = tap(
        level: level,
        items: layout,
        state: state,
        itemId: steps[i],
        traySlots: traySlots ?? level.traySlots,
      );
      if (result is! TapOk) return false;
      if (result.won) return i == steps.length - 1;
      state = result.state;
    }
    return state.isClear;
  }

  /// Depth-first search. Matching an open basket is tried before parking.
  static List<int>? solve(
    LevelDef level, {
    List<Item>? items,
    EngineState? start,
    int? traySlots,
    int budget = 80000,
  }) {
    final layout = items ?? level.items;
    final cap = traySlots ?? level.traySlots;
    final byId = {for (final item in layout) item.id: item};
    final order = {
      for (var i = 0; i < level.queue.length; i++) level.queue[i]: i,
    };
    final seen = <String>{};
    var nodes = 0;

    String keyOf(EngineState state) {
      final ids = state.remaining.toList()..sort();
      return '${ids.join(',')}|${state.tray.join(',')}|${state.slots.map((slot) => '${slot.kind}:${slot.filled}').join(',')}|${state.upcoming.join(',')}';
    }

    List<int>? search(EngineState state, List<int> path) {
      nodes++;
      if (nodes > budget) return null;
      final key = keyOf(state);
      if (!seen.add(key)) return null;
      if (state.isClear) return path;
      final free = freeIds(layout, state.remaining);
      final active = {
        for (final slot in state.slots)
          if (slot.filled < level.capacity) slot.kind,
      };
      final matches = <int>[];
      final parks = <int>[];
      for (final id in free) {
        if (active.contains(byId[id]!.kind)) {
          matches.add(id);
        } else {
          parks.add(id);
        }
      }
      matches.sort((a, b) {
        final fillA = state.slots
            .firstWhere((slot) => slot.kind == byId[a]!.kind)
            .filled;
        final fillB = state.slots
            .firstWhere((slot) => slot.kind == byId[b]!.kind)
            .filled;
        return fillB.compareTo(fillA);
      });
      parks.sort((a, b) {
        final soonA = order[byId[a]!.kind] ?? 99;
        final soonB = order[byId[b]!.kind] ?? 99;
        if (soonA != soonB) return soonA.compareTo(soonB);
        final countA = state.tray.where((kind) => kind == byId[a]!.kind).length;
        final countB = state.tray.where((kind) => kind == byId[b]!.kind).length;
        return countB.compareTo(countA);
      });
      final ordered = state.tray.length >= cap - 1
          ? (matches.isNotEmpty ? matches : parks)
          : [...matches, ...parks];
      for (final id in ordered) {
        final next = tap(
          level: level,
          items: layout,
          state: state,
          itemId: id,
          traySlots: cap,
        );
        if (next is! TapOk) continue;
        if (next.won) return [...path, id];
        final found = search(next.state, [...path, id]);
        if (found != null) return found;
      }
      return null;
    }

    return search(start ?? initial(level), []);
  }
}

List<String>? _buildSequence(Spec spec, Rng rng, List<String> cats) {
  final active = cats.take(spec.active).toList();
  final upcoming = cats.skip(spec.active).toList();
  final counts = {for (final kind in cats) kind: LevelDef.boxSize};
  final fills = {for (final kind in cats) kind: 0};
  final tray = <String>[];
  final sequence = <String>[];

  void drainLocal() {
    var changed = true;
    while (changed) {
      changed = false;
      var i = 0;
      while (i < active.length) {
        final kind = active[i];
        while (fills[kind]! < LevelDef.boxSize && tray.contains(kind)) {
          tray.remove(kind);
          fills[kind] = fills[kind]! + 1;
          changed = true;
        }
        if (fills[kind]! >= LevelDef.boxSize) {
          if (upcoming.isNotEmpty) {
            active[i] = upcoming.removeAt(0);
          } else {
            active.removeAt(i);
            i -= 1;
          }
          changed = true;
          i = 0;
          continue;
        }
        i++;
      }
    }
  }

  var guard = 0;
  while (counts.values.any((count) => count > 0)) {
    guard++;
    if (guard > 500) return null;
    final matchable = [
      for (final kind in active)
        if (counts[kind]! > 0) kind,
    ];
    final parkable = [
      for (final kind in cats)
        if (counts[kind]! > 0 && !active.contains(kind)) kind,
    ];
    final canPark = tray.length < spec.tray && parkable.isNotEmpty;
    var doPark = false;
    if (canPark) {
      doPark = matchable.isEmpty || rng.nextDouble() < spec.park;
    }
    if (tray.length >= spec.tray - 1 && matchable.isNotEmpty) doPark = false;
    if (doPark &&
        matchable.length == 1 &&
        counts[matchable.first] == 1 &&
        tray.length >= spec.tray - 2) {
      doPark = false;
    }
    if (doPark) {
      final soon = upcoming.take(2).toSet();
      final preferred = [
        for (final kind in parkable)
          if (soon.contains(kind)) kind,
      ];
      final base = preferred.isNotEmpty ? preferred : parkable;
      final grouped = [
        for (final kind in base)
          if (tray.contains(kind)) kind,
      ];
      final pool = grouped.isNotEmpty ? grouped : base;
      final kind = rng.pick(pool);
      tray.add(kind);
      counts[kind] = counts[kind]! - 1;
      sequence.add(kind);
    } else if (matchable.isNotEmpty) {
      matchable.sort((a, b) => fills[b]!.compareTo(fills[a]!));
      final kind = rng.nextDouble() < 0.75
          ? matchable.first
          : rng.pick(matchable);
      counts[kind] = counts[kind]! - 1;
      sequence.add(kind);
      fills[kind] = fills[kind]! + 1;
      if (fills[kind]! >= LevelDef.boxSize) {
        if (upcoming.isNotEmpty) {
          active[active.indexOf(kind)] = upcoming.removeAt(0);
        } else {
          active.remove(kind);
        }
        drainLocal();
      }
    } else {
      return null;
    }
  }
  if (tray.isNotEmpty || upcoming.isNotEmpty) return null;
  return sequence;
}

/// Puzzle pieces sit in three tight stacks on the crest. Earlier steps are the
/// lids, so only a few items are free, and a shuffle that swaps stacks stays solvable.
List<Item> _layout(Spec spec, Rng rng, List<String> sequence) {
  final anchors = <({double x, double y})>[
    (x: 0.20, y: 0.58),
    (x: 0.50, y: 0.47),
    (x: 0.80, y: 0.60),
  ];
  final items = <Item>[];
  final n = sequence.length;
  for (var i = 0; i < n; i++) {
    final col = i % anchors.length;
    final row = i ~/ anchors.length;
    final anchor = anchors[col];
    final angle = row * 2.15 + col * 0.4;
    final rad = row == 0 ? 0.0 : 0.022;
    final rot = (rng.nextDouble() * 2 - 1) * 22 * math.pi / 180;
    items.add(
      Item(
        id: i,
        kind: sequence[i],
        pile: col,
        depth: row,
        layer: n - i,
        x: anchor.x + math.cos(angle) * rad,
        y: anchor.y + math.sin(angle) * rad * 0.65,
        w: moundSprite,
        h: moundSprite * moundAspect,
        rot: rot,
      ),
    );
  }
  return items;
}

/// Opaque clutter that fills the mound. Never tappable and never in the solver.
List<Item> _scenery(Rng rng, String room, int puzzleCount, int levelId) {
  final target = levelId <= 16
      ? 120
      : levelId <= 48
      ? 132
      : 140;
  final count = math.max(70, target - puzzleCount);
  final kinds = roomKinds[room]!;
  final items = <Item>[];
  final skirt = (count * 0.5).round();
  for (var i = 0; i < count; i++) {
    final double x;
    final double y;
    final double scale;
    if (i < skirt) {
      x = rng.nextDouble();
      y = 0.58 + rng.nextDouble() * 0.40;
      scale = 1.0 + rng.nextDouble() * 0.22;
    } else {
      final u = (rng.nextDouble() + rng.nextDouble()) - 1;
      x = (0.50 + u * 0.50).clamp(0.0, 1.0);
      final bulge = 1 - u * u;
      final rise = 0.28 + 0.46 * bulge;
      y = (0.98 - math.pow(rng.nextDouble(), 0.5).toDouble() * rise).clamp(
        0.26,
        0.98,
      );
      scale = 0.94 + rng.nextDouble() * 0.24;
    }
    final w = moundSprite * scale;
    items.add(
      Item(
        id: -1 - i,
        kind: kinds[i % kinds.length],
        pile: -1,
        depth: i,
        layer: 0,
        x: x,
        y: y,
        w: w,
        h: w * moundAspect,
        rot: (rng.nextDouble() * 2 - 1) * 25 * math.pi / 180,
      ),
    );
  }
  return items;
}

List<String> _kindPool() {
  final pool = <String>[];
  for (final room in roomOrder) {
    for (final kind in roomKinds[room]!) {
      if (!pool.contains(kind)) pool.add(kind);
    }
  }
  return pool;
}

final List<String> _allKinds = _kindPool();

LevelDef? _attempt(
  int seedId,
  int salt, {
  Spec? spec,
  String? room,
  int? displayId,
}) {
  final useSpec = spec ?? specFor(seedId);
  final rng = Rng(seedId * 10007 + salt * 9176 + 42);
  final roomName = room ?? roomForLevel(seedId);
  final pool = [...roomKinds[roomName]!, ..._allKinds];
  final unique = <String>[];
  for (final kind in rng.shuffled(pool)) {
    if (!unique.contains(kind)) unique.add(kind);
  }
  if (unique.length < useSpec.cats) return null;
  final cats = Rng(rng.next()).shuffled(unique.take(useSpec.cats).toList());
  final sequence = _buildSequence(useSpec, rng, cats);
  if (sequence == null) return null;
  final items = _layout(useSpec, rng, sequence);
  final scenery = _scenery(rng, roomName, items.length, seedId);
  final level = LevelDef(
    id: displayId ?? seedId,
    room: roomName,
    activeSlots: useSpec.active,
    traySlots: useSpec.tray,
    queue: cats,
    items: items,
    scenery: scenery,
    solution: [for (var i = 0; i < sequence.length; i++) i],
    salt: salt,
  );
  if (!Engine.replay(level)) return null;
  return level;
}

final Map<int, LevelDef> _campaign = {};
final Map<int, LevelDef> _daily = {};

LevelDef campaignLevel(int id) {
  return _campaign.putIfAbsent(id, () {
    for (var salt = 1; salt <= 40; salt++) {
      final level = _attempt(id, salt);
      if (level != null) return level;
    }
    throw StateError('No solvable room for level $id');
  });
}

String dailyKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

LevelDef dailyLevel(DateTime day) {
  final local = DateTime(day.year, day.month, day.day);
  final key = local.year * 10000 + local.month * 100 + local.day;
  return _daily.putIfAbsent(key, () {
    const spec = Spec(cats: 10, active: 3, tray: 7, piles: 3, park: 0.16);
    final room = roomOrder[key % roomOrder.length];
    for (var salt = 1; salt <= 40; salt++) {
      final level = _attempt(
        900000 + key,
        salt,
        spec: spec,
        room: room,
        displayId: 0,
      );
      if (level != null) return level;
    }
    throw StateError('No solvable daily room for $key');
  });
}

class Session {
  Session(this.level)
    : layout = [...level.items],
      state = Engine.initial(level);

  final LevelDef level;
  List<Item> layout;
  EngineState state;
  final List<EngineState> _undo = [];
  int peakTray = 0;
  bool usedUndo = false;
  bool usedHint = false;
  bool usedExtra = false;
  int trayBonus = 0;
  int? hintId;

  int get traySlots => level.traySlots + trayBonus;
  bool get canUndo => _undo.isNotEmpty;

  TapResult tap(int id) {
    final result = Engine.tap(
      level: level,
      items: layout,
      state: state,
      itemId: id,
      traySlots: traySlots,
    );
    if (result is TapOk) {
      _undo.add(state);
      state = result.state;
      if (state.tray.length > peakTray) peakTray = state.tray.length;
      hintId = null;
    }
    return result;
  }

  bool undo() {
    if (_undo.isEmpty) return false;
    state = _undo.removeLast();
    usedUndo = true;
    hintId = null;
    return true;
  }

  void addSlots(int count) {
    trayBonus += count;
    usedExtra = true;
  }

  /// Highlights one free item from a winning line. Returns null when the
  /// search cannot find one, and does not spend the hint in that case.
  int? hint() {
    final path = Engine.solve(
      level,
      items: layout,
      start: state,
      traySlots: traySlots,
      budget: 50000,
    );
    if (path == null || path.isEmpty) return null;
    usedHint = true;
    hintId = path.first;
    return hintId;
  }

  void shuffle(Rng rng) {
    final groups = <int, List<Item>>{};
    for (final item in layout) {
      if (state.remaining.contains(item.id)) {
        groups.putIfAbsent(item.pile, () => []).add(item);
      }
    }
    final anchors = groups.keys.toList()..sort();
    if (anchors.length < 2) return;
    ({double x, double y}) centroid(List<Item> items) {
      final x =
          items.map((item) => item.x).reduce((a, b) => a + b) / items.length;
      final y =
          items.map((item) => item.y).reduce((a, b) => a + b) / items.length;
      return (x: x, y: y);
    }

    final centroids = {
      for (final pile in anchors) pile: centroid(groups[pile]!),
    };
    final dest = rng.shuffled(anchors);
    final shifts = <int, ({double x, double y})>{};
    for (var i = 0; i < anchors.length; i++) {
      final from = anchors[i];
      final to = dest[i];
      shifts[from] = (
        x: centroids[to]!.x - centroids[from]!.x,
        y: centroids[to]!.y - centroids[from]!.y,
      );
    }
    layout = [
      for (final item in layout)
        if (!state.remaining.contains(item.id))
          item
        else
          item.copyWith(
            x: item.x + shifts[item.pile]!.x,
            y: item.y + shifts[item.pile]!.y,
          ),
    ];
    hintId = null;
  }

  int get stars {
    if (!state.isClear) return 0;
    if (usedExtra) return 1;
    if (!usedUndo && !usedHint) return 3;
    if (usedUndo && usedHint) return 1;
    return 2;
  }
}
