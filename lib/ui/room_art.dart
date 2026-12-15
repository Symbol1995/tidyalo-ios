import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Illustrated room background. Furniture is painted into the art; the lower
/// two thirds stay clear for the item heap.
class RoomView extends StatelessWidget {
  const RoomView({super.key, required this.room});

  final String room;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/art/rooms/$room.png',
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      filterQuality: FilterQuality.medium,
    );
  }
}

/// One cartoon item sprite, with a soft shadow so piles read as a heap.
class ItemSprite extends StatelessWidget {
  const ItemSprite(
    this.kind, {
    super.key,
    this.highlighted = false,
    this.dimmed = false,
  });

  final String kind;
  final bool highlighted;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const Positioned(
          left: 8,
          right: 8,
          bottom: 2,
          height: 10,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0x33000000),
              borderRadius: BorderRadius.all(Radius.elliptical(40, 12)),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(1),
          child: ColorFiltered(
            colorFilter: dimmed
                ? const ColorFilter.matrix(<double>[
                    0.78,
                    0,
                    0,
                    0,
                    0,
                    0,
                    0.78,
                    0,
                    0,
                    0,
                    0,
                    0,
                    0.78,
                    0,
                    0,
                    0,
                    0,
                    0,
                    1,
                    0,
                  ])
                : const ColorFilter.mode(Color(0x00000000), BlendMode.dst),
            child: Image.asset(
              'assets/art/items/$kind.png',
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
        if (highlighted)
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFFFD15C), width: 3),
            ),
          ),
      ],
    );
  }
}

/// Home preview: the illustrated room with a small heap of its own things.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key, required this.room, required this.kinds});

  final String room;
  final List<String> kinds;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RoomView(room: room),
            for (var i = 0; i < kinds.length; i++)
              Positioned(
                left: 16.0 + (i % 5) * 58 + (i.isOdd ? 10 : 0),
                top: 118.0 + (i ~/ 5) * 36 + math.sin(i * 1.4) * 8,
                width: 58,
                height: 58,
                child: Transform.rotate(
                  angle: ((i % 7) - 3) * 0.12,
                  child: ItemSprite(kinds[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
