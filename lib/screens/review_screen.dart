import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() => runApp(const ThesisApp());

class ThesisApp extends StatelessWidget {
  const ThesisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ThesisScreen(),
    );
  }
}

class ThesisScreen extends StatefulWidget {
  const ThesisScreen({super.key});

  @override
  State<ThesisScreen> createState() => _ThesisScreenState();
}

class _ThesisScreenState extends State<ThesisScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// Угол разворота карты: 0 → π (первая половина анимации).
  late final Animation<double> _flipAngle;

  bool get _isRevealed => _controller.value > 0.5;

  static const _duration = Duration(milliseconds: 1200);

  @override
  void initState() {
    super.initState();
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

  void _toggle() {
    if (_controller.isAnimating) return;
    if (_isRevealed) {
      _controller.reverse(); // возврат в исходное состояние
    } else {
      _controller.forward();
    }
  }

  void _onCardTap() {
    if (!_isRevealed) _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F1EA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          // Вся группа (карта + кнопки) — один объект по центру экрана.
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: screenHeight * 0.45,
                  width: double.infinity,
                  child: _FlipCard(
                    angle: _flipAngle,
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
                        number: i + 1,
                        enabled: _isRevealed && t > 0.9,
                        onTap: _toggle,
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
  final VoidCallback onTap;

  const _FlipCard({required this.angle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: angle,
      builder: (context, child) {
        final a = angle.value;

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001) // перспектива
            ..rotateX(a),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(24),
              child: Ink(
                decoration: BoxDecoration(
                  color: a < math.pi / 2
                      ? const Color(0xFF1E3A5F)
                      : const Color(0xFFC8A24B),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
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
                  child: Center(
                    child: Text(
                      a < math.pi / 2 ? 'Тезис' : 'Раскрытие',
                      style: const TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.5,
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
    return Material(
      color: const Color(0xFF1E3A5F),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 64,
          alignment: Alignment.center,
          child: Text(
            '$number',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}