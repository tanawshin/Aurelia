import 'package:marginalia/features/wallpaper/domain/composition_models.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class StickerOption {
  const StickerOption({
    required this.id,
    required this.label,
    required this.symbol,
  });

  final String id;
  final String label;
  final String symbol;
}

/// Locally bundled vector/typographic decorative stickers, collage layouts,
/// and 12 editable wallpaper templates — 100% offline.
class StudioPresets {
  static const List<StickerOption> stickers = [
    StickerOption(id: 'botanical_sprig', label: 'Botanical', symbol: '🌿'),
    StickerOption(id: 'pressed_flower', label: 'Blossom', symbol: '✿'),
    StickerOption(id: 'star', label: 'Star', symbol: '✦'),
    StickerOption(id: 'sparkles', label: 'Sparkles', symbol: '✧'),
    StickerOption(id: 'heart', label: 'Heart', symbol: '♡'),
    StickerOption(id: 'moon', label: 'Crescent', symbol: '☾'),
    StickerOption(id: 'leaf', label: 'Leaf', symbol: '❦'),
    StickerOption(id: 'quill', label: 'Quill', symbol: '✒'),
    StickerOption(id: 'quote', label: 'Quote', symbol: '❝'),
    StickerOption(id: 'arrow', label: 'Arrow', symbol: '⟶'),
    StickerOption(id: 'ornament', label: 'Ornament', symbol: '❧'),
    StickerOption(id: 'fleur', label: 'Fleur', symbol: '⚜'),
  ];

  static StickerOption stickerById(String id) =>
      stickers.firstWhere((s) => s.id == id, orElse: () => stickers.first);

  /// 8 Photo Collage & Editorial Layouts
  static List<CollageLayout> collageLayouts() => [
        const CollageLayout(
          layoutId: 'single_full',
          name: 'Full Frame',
          slots: [
            CollageSlot(id: 's1', left: 0.04, top: 0.04, width: 0.92, height: 0.92),
          ],
        ),
        const CollageLayout(
          layoutId: 'two_side',
          name: '2 Side-by-Side',
          slots: [
            CollageSlot(id: 's1', left: 0.04, top: 0.06, width: 0.44, height: 0.88),
            CollageSlot(id: 's2', left: 0.52, top: 0.06, width: 0.44, height: 0.88),
          ],
        ),
        const CollageLayout(
          layoutId: 'two_stacked',
          name: '2 Stacked',
          slots: [
            CollageSlot(id: 's1', left: 0.05, top: 0.05, width: 0.90, height: 0.43),
            CollageSlot(id: 's2', left: 0.05, top: 0.52, width: 0.90, height: 0.43),
          ],
        ),
        const CollageLayout(
          layoutId: 'three_vertical',
          name: '3 Vertical',
          slots: [
            CollageSlot(id: 's1', left: 0.05, top: 0.05, width: 0.90, height: 0.28),
            CollageSlot(id: 's2', left: 0.05, top: 0.36, width: 0.90, height: 0.28),
            CollageSlot(id: 's3', left: 0.05, top: 0.67, width: 0.90, height: 0.28),
          ],
        ),
        const CollageLayout(
          layoutId: 'one_large_two_small',
          name: '1 Large + 2 Small',
          slots: [
            CollageSlot(id: 's1', left: 0.05, top: 0.05, width: 0.90, height: 0.54),
            CollageSlot(id: 's2', left: 0.05, top: 0.62, width: 0.43, height: 0.33),
            CollageSlot(id: 's3', left: 0.52, top: 0.62, width: 0.43, height: 0.33),
          ],
        ),
        const CollageLayout(
          layoutId: 'grid_2x2',
          name: '2×2 Grid',
          slots: [
            CollageSlot(id: 's1', left: 0.05, top: 0.06, width: 0.43, height: 0.42),
            CollageSlot(id: 's2', left: 0.52, top: 0.06, width: 0.43, height: 0.42),
            CollageSlot(id: 's3', left: 0.05, top: 0.52, width: 0.43, height: 0.42),
            CollageSlot(id: 's4', left: 0.52, top: 0.52, width: 0.43, height: 0.42),
          ],
        ),
        const CollageLayout(
          layoutId: 'grid_2x3',
          name: '2×3 Grid',
          slots: [
            CollageSlot(id: 's1', left: 0.05, top: 0.05, width: 0.43, height: 0.28),
            CollageSlot(id: 's2', left: 0.52, top: 0.05, width: 0.43, height: 0.28),
            CollageSlot(id: 's3', left: 0.05, top: 0.36, width: 0.43, height: 0.28),
            CollageSlot(id: 's4', left: 0.52, top: 0.36, width: 0.43, height: 0.28),
            CollageSlot(id: 's5', left: 0.05, top: 0.67, width: 0.43, height: 0.28),
            CollageSlot(id: 's6', left: 0.52, top: 0.67, width: 0.43, height: 0.28),
          ],
        ),
        const CollageLayout(
          layoutId: 'editorial_asymmetric',
          name: 'Editorial Scrapbook',
          slots: [
            CollageSlot(id: 's1', left: 0.06, top: 0.08, width: 0.56, height: 0.46),
            CollageSlot(id: 's2', left: 0.65, top: 0.14, width: 0.29, height: 0.32),
            CollageSlot(id: 's3', left: 0.14, top: 0.58, width: 0.72, height: 0.32),
          ],
        ),
      ];

  /// 12 Editable Starter Templates
  static List<WallpaperComposition> templates() => [
        _tpl(
          name: 'Cottagecore',
          bg: const CompositionBackground(
            kind: BackgroundKind.gradient,
            colorValue: 0xFFF7F4EA,
            gradientColors: [0xFFF7F4EA, 0xFFEEEBDD],
          ),
          elements: [
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.sticker,
              stickerId: 'pressed_flower',
              colorValue: 0xFFD9A6A0,
              x: 0.5,
              y: 0.32,
            ),
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.text,
              text: 'Quiet mornings & pressed flowers',
              fontId: 'cormorant_garamond',
              fontSize: 26,
              colorValue: 0xFF403E34,
              x: 0.5,
              y: 0.48,
            ),
          ],
        ),
        _tpl(
          name: 'Minimalist',
          bg: const CompositionBackground(colorValue: 0xFFFAF9F6),
          elements: [
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.text,
              text: 'Less noise, more clarity.',
              fontId: 'inter',
              fontSize: 22,
              colorValue: 0xFF262624,
              x: 0.5,
              y: 0.50,
            ),
          ],
        ),
        _tpl(
          name: 'Vintage Library',
          bg: const CompositionBackground(
            kind: BackgroundKind.gradient,
            colorValue: 0xFFF3EBDC,
            gradientColors: [0xFFF3EBDC, 0xFFE5D6BA],
          ),
          elements: [
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.text,
              text: 'EX LIBRIS',
              fontId: 'cinzel',
              fontSize: 15,
              colorValue: 0xFF7B4B3A,
              letterSpacing: 3.0,
              x: 0.5,
              y: 0.34,
            ),
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.text,
              text: '“We read to know we are not alone.”',
              fontId: 'im_fell_english',
              fontSize: 23,
              italic: true,
              colorValue: 0xFF33271E,
              x: 0.5,
              y: 0.50,
            ),
          ],
        ),
        _tpl(
          name: 'Dark Academia',
          bg: const CompositionBackground(
            kind: BackgroundKind.gradient,
            colorValue: 0xFF1A201B,
            gradientColors: [0xFF1A201B, 0xFF2A241E],
          ),
          elements: [
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.text,
              text: 'MIDNIGHT NOTES',
              fontId: 'retro_horror',
              fontSize: 24,
              colorValue: 0xFFEDE8DC,
              x: 0.5,
              y: 0.42,
              shadowEnabled: true,
            ),
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.text,
              text: 'Candlelight, old ink, and rain on the glass.',
              fontId: 'libre_baskerville',
              fontSize: 16,
              colorValue: 0xFFA8A396,
              x: 0.5,
              y: 0.54,
            ),
          ],
        ),
        _tpl(
          name: 'Botanical',
          bg: const CompositionBackground(
            kind: BackgroundKind.gradient,
            colorValue: 0xFFEEF2E8,
            gradientColors: [0xFFF7F4EA, 0xFFDCE5D3],
          ),
          elements: [
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.sticker,
              stickerId: 'leaf',
              colorValue: 0xFF829477,
              x: 0.5,
              y: 0.36,
            ),
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.text,
              text: 'Grow gently at your own pace.',
              fontId: 'lora',
              fontSize: 22,
              colorValue: 0xFF3A4435,
              x: 0.5,
              y: 0.50,
            ),
          ],
        ),
        _tpl(
          name: 'Journal Inspired',
          bg: const CompositionBackground(colorValue: 0xFFFFFDF6),
          elements: [
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.text,
              text: 'Dear Diary,',
              fontId: 'caveat',
              fontSize: 30,
              colorValue: 0xFF8B7058,
              x: 0.5,
              y: 0.38,
            ),
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.text,
              text: 'Today felt like a page worth keeping.',
              fontId: 'patrick_hand',
              fontSize: 20,
              colorValue: 0xFF403E34,
              x: 0.5,
              y: 0.52,
            ),
          ],
        ),
        _tpl(
          name: 'Soft Aesthetic',
          bg: const CompositionBackground(
            kind: BackgroundKind.gradient,
            colorValue: 0xFFF5E6E4,
            gradientColors: [0xFFF7F4EA, 0xFFEED7D4],
          ),
          elements: [
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.sticker,
              stickerId: 'sparkles',
              colorValue: 0xFF8B7058,
              x: 0.5,
              y: 0.36,
            ),
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.text,
              text: 'Soft light & slow afternoons',
              fontId: 'dancing_script',
              fontSize: 28,
              colorValue: 0xFF4D3E3B,
              x: 0.5,
              y: 0.50,
            ),
          ],
        ),
        _tpl(
          name: 'Typography',
          bg: const CompositionBackground(colorValue: 0xFF222A23),
          elements: [
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.text,
              text: 'WRITE\nFIRST.\nREDISCOVER\nALWAYS.',
              fontId: 'playfair_display',
              fontSize: 30,
              fontWeight: 700,
              colorValue: 0xFFF7F4EA,
              lineSpacing: 1.25,
              x: 0.5,
              y: 0.50,
            ),
          ],
        ),
        _tpl(
          name: 'Scrapbook',
          bg: const CompositionBackground(colorValue: 0xFFEEEBDD),
          layout: collageLayouts()[7],
          elements: [
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.text,
              text: 'Collected Moments',
              fontId: 'special_elite',
              fontSize: 18,
              colorValue: 0xFF403E34,
              textBgStyle: TextBgStyle.rounded,
              textBgColorValue: 0xFFFFFDF6,
              textBgOpacity: 0.92,
              x: 0.5,
              y: 0.52,
            ),
          ],
        ),
        _tpl(
          name: 'Quotes & Affirmations',
          bg: const CompositionBackground(
            kind: BackgroundKind.gradient,
            colorValue: 0xFF2B342C,
            gradientColors: [0xFF2B342C, 0xFF465445],
          ),
          elements: [
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.sticker,
              stickerId: 'quote',
              colorValue: 0xFFA8B79A,
              x: 0.5,
              y: 0.35,
            ),
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.text,
              text: 'Everything you need is already quietly taking root.',
              fontId: 'merriweather',
              fontSize: 20,
              colorValue: 0xFFF7F4EA,
              x: 0.5,
              y: 0.50,
            ),
          ],
        ),
        _tpl(
          name: 'Literary',
          bg: const CompositionBackground(colorValue: 0xFFF5F1E6),
          elements: [
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.text,
              text: 'CHAPTER ONE',
              fontId: 'liberation_serif',
              fontSize: 14,
              letterSpacing: 2.4,
              colorValue: 0xFF817D70,
              x: 0.5,
              y: 0.38,
            ),
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.text,
              text: 'A little world of your own thoughts.',
              fontId: 'liberation_serif',
              fontSize: 24,
              colorValue: 0xFF2B2923,
              x: 0.5,
              y: 0.50,
            ),
          ],
        ),
        _tpl(
          name: 'Photography',
          bg: const CompositionBackground(colorValue: 0xFF1A1E1B),
          layout: collageLayouts()[0],
          elements: [
            CanvasElement(
              id: _uuid.v4(),
              kind: ElementKind.text,
              text: 'Tap the frame to add your photo',
              fontId: 'montserrat',
              fontSize: 16,
              colorValue: 0xFFFFFDF6,
              textBgStyle: TextBgStyle.rounded,
              textBgColorValue: 0xFF000000,
              textBgOpacity: 0.45,
              x: 0.5,
              y: 0.78,
            ),
          ],
        ),
      ];

  static WallpaperComposition _tpl({
    required String name,
    required CompositionBackground bg,
    CollageLayout? layout,
    required List<CanvasElement> elements,
  }) {
    return WallpaperComposition(
      id: _uuid.v4(),
      name: name,
      background: bg,
      layout: layout,
      elements: elements,
    );
  }
}
