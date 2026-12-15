# Tidyalo art set

Illustrated art for Tidyalo: Tidy Room Sort Puzzle. One consistent direction: polished top-chart casual-game cartoon illustration with bold dark-brown outlines, saturated warm colours, simple cel shading and a slight three-quarter top-down view. UI uses Tidyalo's own teal + coral scheme.

## Style prompt suffix (used word for word on every generation)

`Polished top-chart casual mobile game illustration, clean vector-like cartoon style with bold dark-brown outlines, bright saturated warm colors, flat color fills with simple cel shading and small white highlights, rich friendly detail, slight three-quarter top-down view, no text, no letters, no logos, no watermark`

Items were generated as "A single <object>. One object only, centered, filling most of the frame, chunky readable silhouette, on a plain flat pure white background with no shadow and no floor." + suffix, then cut out (edge flood-fill on the white background, 1px edge erode + 0.8px feather), trimmed, scaled to fit 236px and centered on a 256x256 transparent canvas. Rooms were generated 720x1280 portrait and upscaled to 1080x1920 (Lanczos + light unsharp). PNGs were palette-compressed with pngquant (quality 80-95). The icon is 1024x1024 RGB, no alpha.

## Folders

- `assets/art/rooms/<room>.png` — 12 room backgrounds, 1080x1920, same ids as `roomOrder` in lib/core/game.dart. Furniture sits in the top third and sides; the lower two thirds is an empty floor/rug/table area for the item heap. No items in them.
- `assets/art/items/<kind>.png` — 53 item sprites, 256x256 transparent, file name = item type id from `roomKinds` in lib/core/game.dart (no new types were needed; the game already has more than 40).
- `assets/art/ui/` — plaque.png (category plaque, blank label area), basket.png (empty category basket), tray.png (7-slot holding tray), slot.png (single slot), cloud_banner.png (cloud header shape), store_banner1-4.png (1290x2796 backgrounds for App Store screenshots: cloud area on top for a headline, empty middle for a phone screenshot).
- `assets/brand/icon.png` — new 1024x1024 app icon (RGB, no alpha): wicker basket with teddy, mug, plant, book and blanket on a teal sunburst.

## Room ids (12)

bedroom, kitchen, bathroom, study, kids, living, garage, laundry, balcony, nursery, hallway, pantry

## Item ids (53)

alarm, apple, bag, ball, basket, blanket, block, book, boot, bottle, box, brush, can, candle, clock, crayon, cushion, duck, flower, frame, globe, glove, hanger, headphones, iron, jar, key, lamp, mail, mirror, mug, notebook, paint, pan, pencil, pillow, plant, plate, remote, seed, shoe, slipper, soap, spice, spoon, teapot, teddy, towel, trowel, umbrella, vase, watering, yarn


## Files

- assets/art/README.md
- assets/art/items/alarm.png
- assets/art/items/apple.png
- assets/art/items/bag.png
- assets/art/items/ball.png
- assets/art/items/basket.png
- assets/art/items/blanket.png
- assets/art/items/block.png
- assets/art/items/book.png
- assets/art/items/boot.png
- assets/art/items/bottle.png
- assets/art/items/box.png
- assets/art/items/brush.png
- assets/art/items/can.png
- assets/art/items/candle.png
- assets/art/items/clock.png
- assets/art/items/crayon.png
- assets/art/items/cushion.png
- assets/art/items/duck.png
- assets/art/items/flower.png
- assets/art/items/frame.png
- assets/art/items/globe.png
- assets/art/items/glove.png
- assets/art/items/hanger.png
- assets/art/items/headphones.png
- assets/art/items/iron.png
- assets/art/items/jar.png
- assets/art/items/key.png
- assets/art/items/lamp.png
- assets/art/items/mail.png
- assets/art/items/mirror.png
- assets/art/items/mug.png
- assets/art/items/notebook.png
- assets/art/items/paint.png
- assets/art/items/pan.png
- assets/art/items/pencil.png
- assets/art/items/pillow.png
- assets/art/items/plant.png
- assets/art/items/plate.png
- assets/art/items/remote.png
- assets/art/items/seed.png
- assets/art/items/shoe.png
- assets/art/items/slipper.png
- assets/art/items/soap.png
- assets/art/items/spice.png
- assets/art/items/spoon.png
- assets/art/items/teapot.png
- assets/art/items/teddy.png
- assets/art/items/towel.png
- assets/art/items/trowel.png
- assets/art/items/umbrella.png
- assets/art/items/vase.png
- assets/art/items/watering.png
- assets/art/items/yarn.png
- assets/art/rooms/balcony.png
- assets/art/rooms/bathroom.png
- assets/art/rooms/bedroom.png
- assets/art/rooms/garage.png
- assets/art/rooms/hallway.png
- assets/art/rooms/kids.png
- assets/art/rooms/kitchen.png
- assets/art/rooms/laundry.png
- assets/art/rooms/living.png
- assets/art/rooms/nursery.png
- assets/art/rooms/pantry.png
- assets/art/rooms/study.png
- assets/art/ui/basket.png
- assets/art/ui/cloud_banner.png
- assets/art/ui/plaque.png
- assets/art/ui/slot.png
- assets/art/ui/store_banner1.png
- assets/art/ui/store_banner2.png
- assets/art/ui/store_banner3.png
- assets/art/ui/store_banner4.png
- assets/art/ui/tray.png
- assets/brand/icon.png

## New item types

None. The game already defines 53 item types, so none were added.
