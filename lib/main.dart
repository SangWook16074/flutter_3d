import 'dart:math' as math;
import 'package:flutter/material.dart';

// Data classes and enums can remain at the top level
// or be moved to their own files later.

// 어떤 버전의 캡슐을 그릴지 정의하는 Enum
enum CapsuleType { projection, solidBand }

// 캡슐의 속성을 저장하기 위한 데이터 클래스
class CapsuleProps {
  final double angle;
  final double ovalHeightFactor;
  final double size;
  final CapsuleType type; // 캡슐 타입을 여기에 포함
  final int index;

  CapsuleProps({
    required this.angle,
    required this.ovalHeightFactor,
    required this.size,
    required this.type,
    required this.index,
  });
}

void main() => runApp(const MyApp());

// The main app widget, now shows a single static capsule.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Capsule(
            size: 200,
          ), // Show a single, larger capsule for styling
        ),
      ),
    );
  }
}

// New Static Capsule Widget for styling
class Capsule extends StatelessWidget {
  final double size;
  final CapsuleType type;
  final double ovalHeightFactor;

  const Capsule({
    super.key,
    this.size = 130.0,
    this.type = CapsuleType.projection,
    this.ovalHeightFactor = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Capsule Body
          CustomPaint(
            size: Size.infinite,
            painter: CapsuleBodyPainter(
              type: type,
              ovalHeightFactor: ovalHeightFactor,
            ),
          ),
          // Static Highlight
          CustomPaint(size: Size.infinite, painter: HighlightPainter()),
        ],
      ),
    );
  }
}

// The animation widget is still here for later use.
class CapsuleMachineAnimation extends StatefulWidget {
  const CapsuleMachineAnimation({super.key});

  @override
  State<CapsuleMachineAnimation> createState() =>
      _CapsuleMachineAnimationState();
}

// The State class containing all the animation logic.
class _CapsuleMachineAnimationState extends State<CapsuleMachineAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const int capsuleCount = 8;
    const baseSize = 130.0;

    // The AnimatedBuilder and all its logic is moved here.
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // 1. 각 캡슐의 속성을 계산하여 리스트에 저장
        final propsList = List.generate(capsuleCount, (i) {
          final baseAngle = (i / capsuleCount) * 2 * math.pi;
          final orbitalAnimationAngle = _controller.value * 2 * math.pi;
          final angle = baseAngle + orbitalAnimationAngle;

          // 밴드가 너무 얇아지지 않도록 최소 높이를 0.6으로 설정
          final double ovalHeightFactor;
          const minFactor = 0.6; // 최소 높이 비율을 높임
          if (i < capsuleCount / 2) {
            // 0~3번 캡슐: 1.0 에서 minFactor 까지만 변화
            final t = i / (capsuleCount / 2 - 1);
            ovalHeightFactor = 1.0 - t * (1.0 - minFactor);
          } else {
            // 4~7번 캡슐: -minFactor 에서 -1.0 까지만 변화
            final t = (i - capsuleCount / 2) / (capsuleCount / 2 - 1);
            ovalHeightFactor = -minFactor - t * (1.0 - minFactor);
          }

          // 기울기에 따라 캡슐 타입을 결정
          final type = ovalHeightFactor >= 0
              ? CapsuleType.projection
              : CapsuleType.solidBand;

          const sizeVariation = 20.0;
          final capsuleSize = baseSize + (math.sin(i * 2.0) * sizeVariation);

          return CapsuleProps(
            angle: angle,
            ovalHeightFactor: ovalHeightFactor,
            size: capsuleSize,
            type: type,
            index: i,
          );
        });

        // 2. 크기가 작은 순서대로 리스트를 정렬
        propsList.sort((a, b) => a.size.compareTo(b.size));

        return Center(
          child: Stack(
            alignment: Alignment.center,
            // 3. 정렬된 리스트를 기반으로 위젯을 생성
            children: propsList.map((props) {
              const baseLayoutRadius = 110.0;
              const radiusVariation = 40.0;
              final sizeFactor = (props.size - (baseSize - 20.0)) / 40.0;
              final minRadius = baseLayoutRadius - radiusVariation;
              final maxRadius = baseLayoutRadius + radiusVariation;
              final dynamicLayoutRadius =
                  maxRadius - (sizeFactor * (maxRadius - minRadius));

              final x = math.cos(props.angle) * dynamicLayoutRadius;
              final y = math.sin(props.angle) * dynamicLayoutRadius;

              final speedFactor = baseSize / props.size;
              const rotationMultiplier = 3.5;
              final individualRotationAngle =
                  _controller.value *
                  -2 *
                  math.pi *
                  speedFactor *
                  rotationMultiplier;

              // 숨쉬기 효과를 위한 스케일 계산
              final baseAngle = (props.index / capsuleCount) * 2 * math.pi;
              final breath =
                  (math.sin((_controller.value * 2 * math.pi) + baseAngle) +
                      1) /
                  2;
              final scale = 1.0 + breath * 0.05; // 1.0에서 1.05 사이로 스케일 변경

              return Transform.translate(
                offset: Offset(x, y),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // 회전하는 캡슐 본체
                    Transform.rotate(
                      angle: individualRotationAngle,
                      child: Transform.scale(
                        scale: scale,
                        child: SizedBox(
                          width: props.size,
                          height: props.size,
                          child: CustomPaint(
                            painter: CapsuleBodyPainter(
                              type: props.type,
                              ovalHeightFactor: props.ovalHeightFactor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // 고정된 하이라이트
                    SizedBox(
                      width: props.size,
                      height: props.size,
                      child: CustomPaint(painter: HighlightPainter()),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

// The painter classes remain unchanged at the bottom.
class CapsuleBodyPainter extends CustomPainter {
  final CapsuleType type;
  final double ovalHeightFactor;

  const CapsuleBodyPainter({required this.type, this.ovalHeightFactor = 1.0});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2.5;
    final mainRect = Rect.fromCircle(center: center, radius: radius);
    // ovalHeightFactor가 음수일 수 있으므로 절대값을 사용하여 높이 계산
    final dividerRect = Rect.fromCenter(
      center: center,
      width: radius * 2,
      height: (radius * 0.6) * ovalHeightFactor.abs(),
    );

    // 페인트 설정
    final bluePaint = Paint()..color = Colors.blue;

    final transparentPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.0, 0.0),
        radius: 1.25,
        colors: [Colors.transparent, Colors.white],
        stops: const [0.1, .7],
      ).createShader(mainRect);
    final double aspectRatio = (dividerRect.height > 0)
        ? dividerRect.width / dividerRect.height
        : 1.0;
    final bandProjectionPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.0, 0.0),
        radius: 0.5,
        colors: [Colors.transparent, Colors.white],
        stops: const [0.1, 0.9],
        transform: _EllipticalGradientTransform(aspectRatio),
      ).createShader(dividerRect)
      ..color = Colors.white.withOpacity(0.1)
      ..blendMode = BlendMode.plus;

    final outlinePaint = Paint()
      ..color = Colors.white
          .withOpacity(0.4) // 더 진하게
      ..strokeWidth =
          2.0 // 더 두껍게
      ..style = PaintingStyle.stroke;

    // 경로 정의
    final path1 = Path(); // 이전 bottomPath
    path1.moveTo(dividerRect.left, dividerRect.center.dy);
    path1.arcTo(dividerRect, math.pi, math.pi, false);
    path1.arcTo(mainRect, 0, -math.pi, false);
    path1.close();

    final path2 = Path(); // 이전 topPath
    path2.moveTo(dividerRect.left, dividerRect.center.dy);
    path2.arcTo(dividerRect, math.pi, -math.pi, false);
    path2.arcTo(mainRect, 0, math.pi, false);
    path2.close();

    // 그리기 순서
    if (ovalHeightFactor >= 0) {
      canvas.drawPath(path1, bluePaint);
      canvas.drawPath(path2, transparentPaint);
    } else {
      canvas.drawPath(path1, transparentPaint);
      canvas.drawPath(path2, bluePaint);
    }

    // 타입에 따라 타원 밴드를 다르게 그림
    if (type == CapsuleType.projection) {
      canvas.drawOval(dividerRect, bluePaint);
      canvas.drawOval(dividerRect, bandProjectionPaint);
    } else {
      // solidBand
      canvas.drawOval(dividerRect, bluePaint);
    }

    // 외곽선
    canvas.drawCircle(center, radius, outlinePaint);
  }

  @override
  bool shouldRepaint(covariant CapsuleBodyPainter oldDelegate) {
    return oldDelegate.type != type ||
        oldDelegate.ovalHeightFactor != oldDelegate.ovalHeightFactor;
  }
}

/// RadialGradient를 타원 형태로 변형시키는 Helper 클래스
class _EllipticalGradientTransform extends GradientTransform {
  final double aspectRatio;

  const _EllipticalGradientTransform(this.aspectRatio);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.identity()
      ..translate(bounds.center.dx, bounds.center.dy)
      ..scale(aspectRatio, 1.0) // 가로세로 비율에 맞게 그래디언트를 가로로 늘려줍니다.
      ..translate(-bounds.center.dx, -bounds.center.dy);
  }
}

class HighlightPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2.5;

    final highlightPaint = Paint()
      ..color = Colors.white
          .withOpacity(0.25) // Reduced opacity
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        8,
      ); // Increased blur

    final highlightRect = Rect.fromCenter(
      center: center.translate(-radius * 0.3, -radius * 0.6),
      width: radius * 0.9,
      height: radius * 0.4,
    );
    canvas.save();
    canvas.translate(highlightRect.center.dx, highlightRect.center.dy);
    canvas.rotate(-math.pi / 4);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: highlightRect.width,
        height: highlightRect.height,
      ),
      highlightPaint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant HighlightPainter oldDelegate) {
    return false; // The highlight is static, it never needs to repaint.
  }
}
