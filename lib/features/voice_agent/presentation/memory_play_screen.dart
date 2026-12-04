import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/audio/sound.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../memory_bank/data/memory_bank_controller.dart';
import '../../memory_bank/domain/memory_bank.dart';
import '../../profile/data/profile_controller.dart';
import '../data/gemini_live.dart';
import '../data/voice_audio.dart';
import '../data/voice_token_service.dart';
import '../data/game_notes.dart';
import '../domain/session_games.dart';
import 'call_summary.dart';
import 'game_card.dart';
import '../../../core/platform/device_files.dart';

/// Port of personal-memory-play.html: the voice recall session. A Gemini Live
/// session (native audio) talks with the user, shows one memory at a time and
/// asks up to two prompts per memory, advancing after ~4s of silence.
///
/// The realtime transport is real (gemini_live.dart + voice_audio.dart); what
/// the prototype got from its Express `/api/session-memories` endpoints comes
/// from the memory bank here.
class MemoryPlayScreen extends ConsumerStatefulWidget {
  const MemoryPlayScreen({super.key});

  @override
  ConsumerState<MemoryPlayScreen> createState() => _MemoryPlayScreenState();
}

enum _Phase { idle, connecting, greeting, asking, wrapup, freeChat, game, ended }

class _MemoryPlayScreenState extends ConsumerState<MemoryPlayScreen> {
  final _mic = MicCapture();
  final _player = PcmPlayer();
  final _answer = TextEditingController();
  GeminiLiveSession? _session;
  StreamSubscription<GeminiLiveEvent>? _events;

  _Phase _phase = _Phase.idle;
  bool _speaking = false;
  bool _error = false;
  String _aiText = '';
  String _userText = '';
  String _statusOverride = '';
  Timer? _silence;
  DateTime _started = DateTime.now();

  List<MemoryItem> _memories = const [];
  int _memoryIndex = 0;
  int _questionIndex = 0;
  int _viewed = 0;
  Duration _callTime = Duration.zero;
  String _persona = 'adult';

  // In-call games (prototype launchGame): engine, stars/level, the game on
  // screen, and the avatar reaction.
  final _engine = GameEngine();
  final _progress = GameProgress();
  Game? _game;
  int _gameSeq = 0;
  GameType? _selGame;
  String _cat = 'memory';
  String? _reaction; // 'happy' | 'sad'
  Timer? _reactionTimer;
  Timer? _gameEndTimer;

  Persona get _p => _persona == 'kid' ? Persona.kid : Persona.adult;

  static const _silenceThreshold = Duration(seconds: 4);
  static const _defaultQuestion = 'إيه اللي فاكره عن الصورة دي؟';

  @override
  void initState() {
    super.initState();
    _persona = _pickPersona();
  }

  String _pickPersona() {
    final p = ref.read(profileProvider);
    final age = p.currentPerson?.age ?? p.age ?? 0;
    return age > 0 && age <= 12 ? 'kid' : 'adult';
  }

  @override
  void dispose() {
    _silence?.cancel();
    _reactionTimer?.cancel();
    _gameEndTimer?.cancel();
    _events?.cancel();
    _session?.close();
    _mic.dispose();
    _player.dispose();
    _answer.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final l = AppLocalizations.of(context);
    if (_phase == _Phase.connecting || _session != null) return;
    setState(() {
      _phase = _Phase.connecting;
      _error = false;
      _started = DateTime.now();
    });

    // 1. memories from the bank (remote first, local fallback)
    // Demo mode (admin only): memoryItemsProvider returns the prototype's
    // fixed photos only, not the user's own bank.
    _memories = ref.read(memoryItemsProvider).value ?? const <MemoryItem>[];
    if (_memories.isEmpty) {
      setState(() => _statusOverride = l.mpEmpty);
      return;
    }

    // 2. token + session
    final String token;
    try {
      token = await ref.read(voiceTokenServiceProvider).fetchEphemeralToken(mode: _persona == 'kid' ? 'kid' : 'adult');
    } catch (_) {
      setState(() {
        _phase = _Phase.idle;
        _error = true;
        _statusOverride = l.voiceNotConfigured;
      });
      return;
    }
    try {
      final s = await ref.read(geminiConnectorProvider)(
          token: token,
          systemInstruction: omegaInstructionFor(_persona),
          voiceName: _persona == 'kid' ? omegaKidVoice : null);
      _session = s;
      _events = s.events.listen(_onEvent);
      final micOk = await _mic.start((chunk) => s.sendAudio(chunk));
      if (!micOk) {
        setState(() {
          _phase = _Phase.idle;
          _error = true;
          _statusOverride = l.mpMicDenied;
        });
        return;
      }
    } catch (e) {
      // The reason is for the console; the user gets a plain message.
      debugPrint('Omega voice: connect failed: $e');
      setState(() {
        _phase = _Phase.idle;
        _error = true;
        _statusOverride = l.genericError;
      });
      return;
    }

    // 3. greeting turn (prototype startMemoryFlow)
    _session!.sendTurn(_persona == 'kid'
        ? 'ابدأي بجملة ترحيب قصيرة جدًا وبصوت رقيق وحنين، وقولي بالظبط: "أهلاً يا بطل! أنا أوميجا. عامل إيه النهارده؟" وبعدها اسكتي واستني رده. متسأليش عن أي حاجة تانية ومتعرضيش اختيارات.'
        : 'ابدأ المحادثة باللهجة المصرية الدافئة وقله بالحرف الواحد: "إزيك؟ عامل إيه النهارده؟" ثم توقف وانتظر رد اليوزر.');
    setState(() {
      _phase = _Phase.greeting;
      _statusOverride = '';
    });
  }

  void _onEvent(GeminiLiveEvent e) {
    switch (e) {
      case GeminiAiText(:final text):
        setState(() => _aiText = text);
      case GeminiUserText(:final text):
        setState(() => _userText = text);
        _armSilence();
      case GeminiAudio(:final pcm16):
        if (!_speaking) {
          // Effects stay quiet while the companion is talking: they share the
          // same PCM output.
          ref.read(soundServiceProvider).muted = true;
          setState(() {
            _speaking = true;
            _statusOverride = '';
          });
        }
        _player.feed(pcm16);
      case GeminiInterrupted():
        ref.read(soundServiceProvider).muted = false;
        _player.reset();
      case GeminiTurnComplete():
        ref.read(soundServiceProvider).muted = false;
        setState(() => _speaking = false);
      case GeminiClosed():
        setState(() {
          _speaking = false;
          _statusOverride = AppLocalizations.of(context).mpConnectionClosed;
        });
      case GeminiError(:final message):
        debugPrint('Omega voice: session error: $message');
        setState(() => _statusOverride =
            AppLocalizations.of(context).genericError);
    }
  }

  /// The prototype advances on ~4s of user silence.
  void _armSilence() {
    _silence?.cancel();
    _silence = Timer(_silenceThreshold, _onUserSilence);
  }

  void _onUserSilence() {
    if (_session == null) return;
    if (_speaking) {
      _armSilence();
      return;
    }
    switch (_phase) {
      case _Phase.greeting:
        _askMemory(0);
      case _Phase.asking:
        _nextQuestion();
      default:
        break;
    }
  }

  void _askMemory(int index) {
    final s = _session;
    if (s == null) return;
    setState(() {
      _viewed++;
      _memoryIndex = index;
      _questionIndex = 0;
      _phase = _Phase.asking;
      _userText = '';
    });
    final m = _memories[index];
    final questions = m.questions.isEmpty ? [_defaultQuestion] : m.questions;
    s.sendText('''
[الصورة الحالية ظاهرة الآن على الشاشة - رقم ${index + 1} من ${_memories.length}]
عنوان الصورة: ${m.title}
وصف الذكرى: ${m.description ?? ''}

السؤال الأول المطلوب منك سؤاله لليوزر الآن (باللهجة المصرية وبطريقة ودودة جداً):
"${questions.first}"

تعليمات صارمة:
- اسأل هذا السؤال فقط ولا تسأل أي شيء آخر معه.
- اتكلم باللهجة المصرية الطبيعية.
- بعد أن تسأل، توقف تماماً وانتظر إجابة اليوزر.
''');
  }

  void _nextQuestion() {
    final s = _session;
    if (s == null) return;
    final m = _memories[_memoryIndex];
    final questions = m.questions.isEmpty ? [_defaultQuestion] : m.questions;
    if (_questionIndex + 1 >= questions.length || _questionIndex + 1 >= 2) {
      _finishMemory();
      return;
    }
    setState(() => _questionIndex++);
    s.sendText('''
اليوزر رد على السؤال السابق وأنت رديت عليه بشكل دافئ وجميل.
دلوقتي اسأل السؤال التالي في الدور (رقم ${_questionIndex + 1}):
"${questions[_questionIndex]}"

تعليمات صارمة:
- اسأل هذا السؤال فقط وبطريقة مصرية طبيعية.
- لا تكرر الأسئلة القديمة ولا تسأل أكثر من سؤال.
- بعد السؤال، توقف وانتظر إجابة اليوزر.
''');
  }

  void _finishMemory() {
    final s = _session;
    if (s == null) return;
    setState(() => _phase = _Phase.wrapup);
    s.sendText('''
إحنا خلصنا الأسئلة بتوع الصورة دي تماماً.
قول تعليق قصير ودافئ وسريع بالعامية المصرية عشان نقفل الكلام عن الصورة دي (مثلاً: "الله، ذكريات جميلة ربنا يديك الصحة").
لا تسأل أي أسئلة جديدة. وبعد ما تخلص كلامك توقف تماماً.
''');
    Future.delayed(const Duration(milliseconds: 2600), () {
      if (!mounted || _session == null || _phase != _Phase.wrapup) return;
      if (_memoryIndex + 1 < _memories.length) {
        _askMemory(_memoryIndex + 1);
      } else {
        _session!.sendText('''
[تم انتهاء عرض كل ذكريات الصور بنجاح]
التطبيق أخفى آخر صورة. من الآن فصاعداً، كمل محادثة طبيعية جداً وودودة بالعامية المصرية مع اليوزر في أي موضوع يحبه.
- لا تفتح موضوع الصور مرة أخرى.
- اسأل سؤال واحد برفق لو احتجت تفتح كلام.
''');
        setState(() {
          _phase = _Phase.freeChat;
          _memoryIndex = _memories.length; // hides the card
        });
      }
    });
  }

  void _launchGame(GameType type) {
    final s = _session;
    if (s == null) return;
    _gameEndTimer?.cancel();
    _silence?.cancel();
    _player.reset(); // cut the companion off, like the prototype's cutAI
    ref.read(soundServiceProvider).muted = false;
    final g = _engine.make(_p, _progress.level, force: type);
    setState(() {
      _game = g;
      _gameSeq++;
      _selGame = g.type;
      _phase = _Phase.game;
      _speaking = false;
      _userText = '';
      _memoryIndex = _memories.length; // hides the photo card
    });
  }

  void _endGame() {
    _gameEndTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _game = null;
      _selGame = null;
      if (_phase == _Phase.game) _phase = _Phase.freeChat;
    });
  }

  void _onGameResult(bool ok, bool first) {
    final g = _game;
    if (g == null) return;
    final up = _progress.record(ok, first, _p);
    final notes = GameNotes(_p);
    _session?.sendText(
        ok ? notes.correct(first: first, levelUp: up) : notes.failed(g));
    setState(() {});
    _gameEndTimer?.cancel();
    _gameEndTimer = Timer(const Duration(milliseconds: 2400), _endGame);
  }

  void _react(String kind) {
    _reactionTimer?.cancel();
    setState(() => _reaction = kind);
    _reactionTimer = Timer(Duration(milliseconds: kind == 'sad' ? 2000 : 3000), () {
      if (mounted) setState(() => _reaction = null);
    });
  }

  void _skipMemory() {
    if (_session == null) return;
    if (_memoryIndex + 1 < _memories.length) {
      _askMemory(_memoryIndex + 1);
    } else {
      _finishMemory();
    }
  }

  Future<void> _end() async {
    _silence?.cancel();
    _gameEndTimer?.cancel();
    _reactionTimer?.cancel();
    await _mic.stop();
    await _player.dispose();
    await _session?.close();
    _session = null;
    setState(() {
      _callTime = DateTime.now().difference(_started);
      _phase = _Phase.ended;
    });
  }

  void _sendTyped() {
    final text = _answer.text.trim();
    if (text.isEmpty || _session == null) return;
    _answer.clear();
    setState(() => _userText = text);
    _session!.sendText('اليوزر كتب: $text');
    _armSilence();
  }

  String _status(AppLocalizations l) {
    if (_statusOverride.isNotEmpty) return _statusOverride;
    if (_phase == _Phase.connecting) return l.mpConnecting;
    if (_speaking) return l.mpSpeaking;
    if (_phase == _Phase.game) return l.mpWaitMsg;
    if (_phase == _Phase.freeChat) return l.mpFreeChat;
    return l.mpListening;
  }

  MemoryItem? get _card =>
      _memoryIndex < _memories.length ? _memories[_memoryIndex] : null;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final connected = _session != null;

    return Scaffold(
      backgroundColor: OmegaPalette.deepSurface,
      body: SafeArea(
        child: Stack(children: [
          Column(children: [
            // top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
              child: Row(children: [
                _roundBtn(Icons.close,
                    onTap: () async {
                      final router = GoRouter.of(context);
                      await _end();
                      router.go(Routes.home);
                    }),
                const Spacer(),
                if (_memories.isNotEmpty)
                  Row(children: [
                    for (var i = 0; i < _memories.length && i < 8; i++)
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == _memoryIndex
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.3),
                        ),
                      ),
                  ]),
                const Spacer(),
                if (connected) ...[
                  StarBadge(stars: _progress.stars),
                  const SizedBox(width: 8),
                ],
                InkWell(
                  onTap: _pickPersonaSheet,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(children: [
                      CircleAvatar(
                          radius: 10,
                          backgroundImage: AssetImage(
                              'assets/avatars/adult_encourage.jpg')),
                      SizedBox(width: 6),
                      Text('Omega',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ),
              ]),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(children: [
            const Spacer(),
            // companion avatar
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: _game != null ? 84 : (_speaking ? 150 : 190),
              height: _game != null ? 84 : (_speaking ? 150 : 190),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: t.brandGradient,
                boxShadow: [
                  BoxShadow(
                    color: OmegaPalette.primary.withValues(
                        alpha: _speaking ? 0.5 : 0.25),
                    blurRadius: _speaking ? 40 : 20,
                    spreadRadius: _speaking ? 8 : 2,
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  _avatarAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.face,
                      color: Colors.white, size: 60),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text('Omega',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(_status(l),
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 13)),
            const SizedBox(height: 12),
            if (_aiText.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Text(_aiText,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 14,
                        height: 1.4)),
              ),
            if (_userText.isNotEmpty) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Text('"$_userText"',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 12,
                        fontStyle: FontStyle.italic)),
              ),
            ],
            const Spacer(),
            // game (replaces the photo card while one is running)
            if (_game != null)
              GameCard(
                key: ValueKey('game-$_gameSeq'),
                game: _game!,
                persona: _p,
                onTell: (n) => _session?.sendText(n),
                onResult: _onGameResult,
                onReaction: _react,
              ),
            // memory card
            if (_card != null && _game == null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(children: [
                    _cardPhoto(_card!),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_card!.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700)),
                            if (_card!.itemDate != null)
                              Text(_card!.itemDate!,
                                  style: TextStyle(
                                      color: Colors.white
                                          .withValues(alpha: 0.6),
                                      fontSize: 11)),
                          ]),
                    ),
                  ]),
                ),
              ),
            const SizedBox(height: 12),
            if (connected)
              GamePanel(
                persona: _p,
                category: _cat,
                selected: _selGame,
                title: l.mpPickGame,
                onCategory: (c) => setState(() => _cat = c),
                onPick: _launchGame,
              ),
            // mic + skip
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (_phase == _Phase.asking || _phase == _Phase.greeting)
                TextButton(
                  onPressed: () => _session!.sendText(
                      'اليوزر مش فاكر. طمنه بلطف وانتقل للكلام عن حاجة تانية.'),
                  child: Text(l.mpForgot,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7))),
                ),
              if (connected && _card != null)
                TextButton(
                  onPressed: _skipMemory,
                  child: Text(l.mpNextImage,
                      style: TextStyle(color: OmegaPalette.primaryLight)),
                ),
            ]),
            if (!connected)
              Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: OmegaPalette.primary,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 22, vertical: 14),
                  ),
                  onPressed: _phase == _Phase.connecting ? null : _start,
                  icon: const Icon(Icons.mic),
                  label: Text(_phase == _Phase.connecting
                      ? l.mpConnecting
                      : l.mpTap),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
                child: Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _answer,
                      style: const TextStyle(color: Colors.white),
                      onSubmitted: (_) => _sendTyped(),
                      decoration: InputDecoration(
                        hintText: l.mpPlaceholder,
                        hintStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4)),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.10),
                        // Dark call screen: keep the borderless pill.
                        border: _pill,
                        enabledBorder: _pill,
                        focusedBorder: _pill,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _sendTyped,
                    icon: const Icon(Icons.send_rounded, size: 18),
                  ),
                ]),
              ),
            if (_error) const SizedBox(height: 8),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ]),
          // end overlay
          if (_phase == _Phase.ended)
            CallSummary(
              kid: _persona == 'kid',
              time: _callTime,
              viewed: _viewed,
              progress: _progress,
              onHome: () => context.go(Routes.home),
            ),
        ]),
      ),
    );
  }

  String get _avatarAsset {
    final set = _persona == 'kid' ? 'kid' : 'adult';
    if (_reaction == 'sad') return 'assets/avatars/${set}_sad.jpg';
    if (_reaction == 'happy') return 'assets/avatars/${set}_clap_2.jpg';
    if (_speaking) return 'assets/avatars/${set}_clap_1.jpg';
    return 'assets/avatars/${set}_encourage.jpg';
  }

  Widget _roundBtn(IconData icon, {required VoidCallback onTap}) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: Colors.white),
        ),
      );

  Widget _cardPhoto(MemoryItem m) {
    const size = 56.0;
    final radius = BorderRadius.circular(12);
    Widget fallback() => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: radius),
          alignment: Alignment.center,
          child: const Text('💜', style: TextStyle(fontSize: 22)),
        );
    final path = m.photoPath;
    if (path == null) return fallback();
    if (m.isAsset) {
      return ClipRRect(
          borderRadius: radius,
          child: Image.asset(m.assetPath!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback()));
    }
    if (m.local) {
      final local = devicePathImage(path);
      if (local == null) return fallback();
      return ClipRRect(
          borderRadius: radius,
          child: Image(
              image: local,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback()));
    }
    final url = ref.watch(memoryPhotoUrlProvider(path)).value;
    if (url == null) return fallback();
    return ClipRRect(
        borderRadius: radius,
        child: Image.network(url,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback()));
  }

  void _pickPersonaSheet() {
    final l = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: OmegaPalette.card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(l.mpPTitle,
              style: Theme.of(ctx)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(l.mpPSub,
              style: Theme.of(ctx)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: OmegaPalette.slate)),
          const SizedBox(height: 16),
          Row(children: [
            for (final k in ['adult', 'kid'])
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    setState(() => _persona = k);
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: _persona == k
                              ? OmegaPalette.primary
                              : OmegaPalette.border,
                          width: _persona == k ? 2 : 1),
                    ),
                    child: Column(children: [
                      CircleAvatar(
                          radius: 28,
                          backgroundImage: AssetImage(
                              'assets/avatars/${k}_encourage.jpg')),
                      const SizedBox(height: 8),
                      Text(k == 'kid' ? l.mpKid : l.mpAdult,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ),
              ),
          ]),
        ]),
      ),
    );
  }
}

const _pill = OutlineInputBorder(
  borderRadius: BorderRadius.all(Radius.circular(999)),
  borderSide: BorderSide.none,
);
