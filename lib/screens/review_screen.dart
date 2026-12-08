import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

final GlobalKey<ThesisScreenState> thesisScreenKey =
GlobalKey<ThesisScreenState>();

enum _ScreenMode {
  deckSelected,
  noDeckSelected,
}

class ThesisScreen extends StatefulWidget {
  final String initialThesisText;
  final String initialDisclosureText;

  const ThesisScreen({
    super.key,
    this.initialThesisText = 'Тезис',
    this.initialDisclosureText = 'Раскрытие',
  });

  @override
  State<ThesisScreen> createState() => ThesisScreenState();
}

class ThesisScreenState extends State<ThesisScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// Угол разворота карты: 0 → π (первая половина анимации).
  late final Animation<double> _flipAngle;

  final math.Random _random = math.Random();

  /// Список словарей с ключами "Thesis" и "Answer".
  final List _cards = [];

  late String thesisText;
  late String disclosureText;

  // Состояние по умолчанию — колода не выбрана.
  _ScreenMode _screenMode = _ScreenMode.noDeckSelected;

  bool get _isRevealed => _controller.value > 0.5;

  static const _duration = Duration(milliseconds: 1200);

  @override
  void initState() {
    super.initState();
    thesisText = widget.initialThesisText;
    disclosureText = widget.initialDisclosureText;

    _controller = AnimationController(
      vsync: this,
      duration: _duration,
      reverseDuration: const Duration(milliseconds: 800),
    );

    // 0% – 50% времени: карта переворачивается на 180°.
    _flipAngle = Tween<double>(begin: 0, end: math.pi).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeInOut),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Заменяет содержимое массива карточек на новый список словарей.
  void setCards(List newCards) {
    _cards
      ..clear()
      ..addAll(
        newCards.whereType().map(
              (item) => <String, String>{
            'Thesis':
            (item['Thesis'] ?? widget.initialThesisText).toString(),
            'Answer':
            (item['Answer'] ?? item[' Answer'] ?? widget.initialDisclosureText)
                .toString(),
          },
        ),
      );
  }

  /// Выбирает случайный словарь и обновляет thesisText и disclosureText.
  void _applyRandomCard() {
    if (_cards.isEmpty) return;
    final item = _cards[_random.nextInt(_cards.length)];
    thesisText = item['Thesis'] ?? widget.initialThesisText;
    disclosureText =
        item['Answer'] ?? item[' Answer'] ?? widget.initialDisclosureText;
  }

  /// Переводит экран в состояние с выбранной колодой, картой и кнопками.
  void showDeckState() {
    if (_cards.isEmpty) return;
    _controller.stop();
    _controller.value = 0.0;
    setState(() {
      _applyRandomCard();
      _screenMode = _ScreenMode.deckSelected;
    });
  }

  /// Переводит экран в состояние, когда колода не выбрана.
  void showNoDeckState() {
    if (_screenMode == _ScreenMode.noDeckSelected) return;
    _controller.stop();
    _controller.value = 0.0;
    setState(() {
      _screenMode = _ScreenMode.noDeckSelected;
    });
  }

  void _onNumberButtonTap(int number) {
    _controller.stop();
    _controller.value = 0.0;
    setState(() {
      _applyRandomCard();
    });
  }

  void _onCardTap() {
    if (!_isRevealed) _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _screenMode == _ScreenMode.noDeckSelected
              ? Center(
            child: Text(
              'Колода не выбрана',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: colors.onSurfaceVariant,
              ),
            ),
          )
              : Center(
            // Вся группа (карта + кнопки) — один объект по центру экрана.
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: screenHeight * 0.45,
                  width: double.infinity,
                  child: _FlipCard(
                    angle: _flipAngle,
                    frontText: thesisText,
                    backText: disclosureText,
                    onTap: _onCardTap,
                  ),
                ),
                const SizedBox(height: 12), // кнопки близко к карте
                _buildNumberButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNumberButtons() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final containerT = Curves.easeOut.transform(
          const Interval(0.55, 0.75).transform(_controller.value),
        );

        return SizedBox(
          height: 72 * containerT,
          child: containerT < 0.05
              ? const SizedBox.shrink()
              : Row(
            children: List.generate(5, (i) {
              final number = i + 1;
              final begin = 0.55 + i * 0.075;
              final end = math.min(0.75 + i * 0.06, 1.0);
              final t = Curves.easeOutBack.transform(
                Interval(begin, end).transform(_controller.value),
              );
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Opacity(
                    opacity: t.clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(0, 24 * (1 - t)),
                      child: _NumberButton(
                        number: number,
                        enabled: _isRevealed && t > 0.9,
                        onTap: () => _onNumberButtonTap(number),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

/// Карта, переворачивающаяся вокруг горизонтальной оси (как карта на столе).
class _FlipCard extends StatelessWidget {
  final Animation<double> angle;
  final String frontText;
  final String backText;
  final VoidCallback onTap;

  const _FlipCard({
    required this.angle,
    required this.frontText,
    required this.backText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: angle,
      builder: (context, child) {
        final a = angle.value;
        final isFront = a < math.pi / 2;

        // Лицевая сторона берёт фирменный AppColors.primary,
        // обратная — вторичный контейнер из темы приложения.
        final cardColor =
        isFront ? AppColors.primary : colors.secondaryContainer;
        final labelColor =
        isFront ? colors.onPrimary : colors.onSecondaryContainer;

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001) // перспектива
            ..rotateX(a),
          child: Material(
            color: colors.surface.withValues(alpha: 0),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(24),
              child: Ink(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: colors.shadow.withValues(alpha: 0.16),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                // Контент контр-вращается: текст всегда читаемый.
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateX(-a),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        isFront ? frontText : backText,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: labelColor,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NumberButton extends StatelessWidget {
  final int number;
  final bool enabled;
  final VoidCallback onTap;

  const _NumberButton({
    required this.number,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 64,
          alignment: Alignment.center,
          child: Text(
            '$number',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: colors.onPrimary,
            ),
          ),
        ),
      ),
    );
  }
}