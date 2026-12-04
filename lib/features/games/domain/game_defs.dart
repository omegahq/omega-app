import 'package:material_ui/material_ui.dart';

import '../../../core/theme/omega_tokens.dart';

enum GameCat { memory, focus, speed, logic }

/// One entry of the prototype's GAMES array (home.html). The wording is the
/// prototype's own, English and Egyptian Arabic.
class GameDef {
  const GameDef({
    required this.id,
    required this.cat,
    required this.emoji,
    required this.from,
    required this.to,
    required this.en,
    required this.ar,
    required this.descEn,
    required this.descAr,
  });

  final String id;
  final GameCat cat;
  final String emoji;
  final Color from;
  final Color to;
  final String en;
  final String ar;
  final String descEn;
  final String descAr;

  LinearGradient get gradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [from, to],
      );

  String title(bool ar_) => ar_ ? ar : en;
  String desc(bool ar_) => ar_ ? descAr : descEn;
}

// Getters, not constants: the palette changes with the theme, and a cached
// colour would keep whichever brightness was on screen first.
Color get _teal => OmegaPalette.primary;
Color get _tealL => OmegaPalette.primaryLight;
Color get _purple => OmegaPalette.purple;
Color get _blue => OmegaPalette.blue;
Color get _pink => OmegaPalette.pink;
const _amber = Color(0xFFF59E0B);
Color get _red => OmegaPalette.error;
Color get _green => OmegaPalette.success;
const _indigo = Color(0xFF6366F1);

/// All 13 games, in the prototype's order.
List<GameDef> kGames = [
  GameDef(id: 'match', cat: GameCat.memory, emoji: '🃏', from: _teal, to: _tealL, en: 'Memory Match', ar: 'الكروت المتطابقة', descEn: 'Find the pairs', descAr: 'لاقي الأزواج'),
  GameDef(id: 'numbers', cat: GameCat.memory, emoji: '🔢', from: _purple, to: _blue, en: 'Vanishing Numbers', ar: 'الأرقام المختفية', descEn: 'Remember the digits', descAr: 'افتكر الأرقام'),
  GameDef(id: 'colors', cat: GameCat.focus, emoji: '🎨', from: _pink, to: _purple, en: 'Color Chain', ar: 'سلسلة الألوان', descEn: 'Repeat the pattern', descAr: 'كرر الترتيب'),
  GameDef(id: 'tiles', cat: GameCat.focus, emoji: '🧩', from: _blue, to: _tealL, en: 'Tile Puzzle', ar: 'لعبة البلاط', descEn: 'Slide the tiles in order', descAr: 'رتّب البلاط'),
  GameDef(id: 'speed', cat: GameCat.speed, emoji: '⚡', from: _amber, to: _red, en: 'Quick Tap', ar: 'اللمسة السريعة', descEn: 'Tap fast and accurate', descAr: 'اضغط بسرعة ودقة'),
  GameDef(id: 'pattern', cat: GameCat.memory, emoji: '💡', from: _indigo, to: _purple, en: 'Light Grid', ar: 'شبكة الأنوار', descEn: 'Remember the lit tiles', descAr: 'افتكر المربعات اللي نورت'),
  GameDef(id: 'recall', cat: GameCat.memory, emoji: '🧐', from: _pink, to: _amber, en: 'Was It There?', ar: 'كان موجود؟', descEn: 'Which one did you see?', descAr: 'أنهي واحد كنت شايفه؟'),
  GameDef(id: 'hunt', cat: GameCat.focus, emoji: '🔎', from: _teal, to: _blue, en: 'Number Hunt', ar: 'صيد الأرقام', descEn: 'Tap 1, 2, 3… in order', descAr: 'اضغط 1 و2 و3… بالترتيب'),
  GameDef(id: 'count', cat: GameCat.focus, emoji: '👀', from: _amber, to: _pink, en: 'Quick Count', ar: 'عدّ بسرعة', descEn: 'How many did you see?', descAr: 'كام واحد شفت؟'),
  GameDef(id: 'stroop', cat: GameCat.focus, emoji: '🌈', from: _red, to: _purple, en: 'Color Trick', ar: 'خدعة الألوان', descEn: 'Pick the ink color', descAr: 'اختار لون الحبر'),
  GameDef(id: 'math', cat: GameCat.speed, emoji: '➕', from: _green, to: _teal, en: 'Math Sprint', ar: 'حسبة سريعة', descEn: 'Quick mental math', descAr: 'حساب في دماغك'),
  GameDef(id: 'odd', cat: GameCat.logic, emoji: '🕵️', from: _blue, to: _purple, en: 'Odd One Out', ar: 'مين الدخيل؟', descEn: "Find what doesn't belong", descAr: 'لاقي المختلف'),
  GameDef(id: 'series', cat: GameCat.logic, emoji: '🔮', from: _purple, to: _pink, en: 'Number Pattern', ar: 'سلسلة الأرقام', descEn: 'What comes next?', descAr: 'إيه الرقم الجاي؟'),
];

GameDef? gameById(String id) {
  for (final g in kGames) {
    if (g.id == id) return g;
  }
  return null;
}

/// XP for clearing a level (prototype endGame: 8 + level * 2).
int gameXp(int level) => 8 + level * 2;
