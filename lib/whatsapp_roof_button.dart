import 'doctor_contact.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Botón de WhatsApp con timbreo suave y pausas cortas.
class WhatsAppRoofButton extends StatefulWidget {
  const WhatsAppRoofButton(
      {super.key, this.onPressed, this.animate = true, this.size = 36});
  final VoidCallback? onPressed;
  final bool animate;
  final double size;
  @override
  State<WhatsAppRoofButton> createState() => _WhatsAppRoofButtonState();
}

class _WhatsAppRoofButtonState extends State<WhatsAppRoofButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController animation = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1800));
  bool opening = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.animate || MediaQuery.disableAnimationsOf(context)) {
      animation.stop();
      animation.value = 0;
    } else if (!animation.isAnimating) {
      animation.repeat();
    }
  }

  @override
  void dispose() {
    animation.dispose();
    super.dispose();
  }

  Future<void> openChat() async {
    if (opening) return;
    setState(() => opening = true);
    try {
      var phone = await savedDoctorPhone();
      if (!mounted) return;
      phone ??= await editDoctorPhone(context);
      if (phone == null) return;
      final opened = await launchUrl(doctorWhatsAppUri(phone),
          mode: LaunchMode.externalApplication);
      if (!opened) throw StateError('No se pudo abrir WhatsApp');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('No se pudo abrir WhatsApp. Intenta nuevamente.')));
      }
    } finally {
      if (mounted) setState(() => opening = false);
    }
  }

  @override
  Widget build(BuildContext context) => Tooltip(
        message: 'WhatsApp de mi Dr.',
        child: Semantics(
          label: 'Abrir WhatsApp de mi Dr.',
          button: true,
          child: SizedBox(
            width: widget.size + 12,
            height: widget.size + 12,
            child: AnimatedBuilder(
                animation: animation,
                builder: (context, child) {
                  final t = animation.value;
                  final angle = t < .70
                      ? math.sin(t / .70 * math.pi * 6) *
                          .10 *
                          math.sin(t / .70 * math.pi)
                      : 0.0;
                  return Transform.rotate(angle: angle, child: child);
                },
                child: Material(
                  color: Colors.transparent,
                  child: InkResponse(
                    onTap: opening ? null : (widget.onPressed ?? openChat),
                    radius: (widget.size + 12) / 2,
                    child: Center(
                        child: Container(
                      width: widget.size,
                      height: widget.size,
                      decoration: BoxDecoration(
                          color: const Color(0xFF25D366),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                          boxShadow: const [
                            BoxShadow(
                                color: Color(0x33000000),
                                blurRadius: 4,
                                offset: Offset(0, 2))
                          ]),
                      child: CustomPaint(painter: _WhatsAppMark()),
                    )),
                  ),
                )),
          ),
        ),
      );
}

class _WhatsAppMark extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 36, size.height / 36);
    final outline = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeJoin = StrokeJoin.round;
    final bubble = Path()
      ..moveTo(9, 26)
      ..lineTo(10.5, 21.8)
      ..cubicTo(6.7, 14, 12, 7.4, 18, 7.4)
      ..cubicTo(24, 7.4, 28.2, 12.1, 28.2, 17.7)
      ..cubicTo(28.2, 25.1, 20.5, 29.5, 14.2, 25)
      ..close();
    canvas.drawPath(bubble, outline);
    final phone = Path()
      ..moveTo(13.5, 12.2)
      ..quadraticBezierTo(11.7, 13, 12.6, 16)
      ..quadraticBezierTo(15, 22, 20.7, 23)
      ..quadraticBezierTo(23.7, 23.2, 24, 20.4)
      ..lineTo(20.7, 18.8)
      ..lineTo(19.2, 20.2)
      ..quadraticBezierTo(16.1, 18.9, 15, 16.5)
      ..lineTo(16, 15)
      ..lineTo(14.6, 12.2)
      ..close();
    canvas.drawPath(phone, Paint()..color = Colors.white);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
