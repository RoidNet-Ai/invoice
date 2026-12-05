import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/l10n/strings.dart';

/// Full-screen client-signature capture. Returns the saved PNG path, or null
/// when dismissed without saving.
class SignaturePadPage extends StatefulWidget {
  const SignaturePadPage({super.key});

  static Future<String?> show(BuildContext context) =>
      Navigator.of(context, rootNavigator: true).push<String>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => const SignaturePadPage(),
        ),
      );

  @override
  State<SignaturePadPage> createState() => _SignaturePadPageState();
}

class _SignaturePadPageState extends State<SignaturePadPage> {
  final List<List<Offset>> _strokes = [];
  bool _saving = false;

  Future<void> _save() async {
    if (_strokes.isEmpty || _saving) return;
    setState(() => _saving = true);
    try {
      const scale = 3.0;
      final size = MediaQuery.of(context).size;
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.scale(scale);
      _SignaturePainter.paintStrokes(canvas, size, _strokes);
      final picture = recorder.endRecording();
      final image = await picture.toImage(
        (size.width * scale).round(),
        (size.height * scale).round(),
      );
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) throw StateError('PNG encode failed');
      final dir = await getApplicationDocumentsDirectory();
      final file = File(
        '${dir.path}/signature_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(bytes.buffer.asUint8List());
      if (mounted) Navigator.pop(context, file.path);
    } catch (e) {
      debugPrint('Signature save failed: $e');
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('signature')),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _strokes.isEmpty
                ? null
                : () => setState(() => _strokes.clear()),
            child: Text(context.tr('clearSignature')),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: GestureDetector(
                      onPanStart: (d) =>
                          setState(() => _strokes.add([d.localPosition])),
                      onPanUpdate: (d) =>
                          setState(() => _strokes.last.add(d.localPosition)),
                      child: CustomPaint(
                        painter: _SignaturePainter(_strokes),
                        child: Center(
                          child: _strokes.isEmpty
                              ? Text(
                                  context.tr('signHereHint'),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: Colors.black38,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: _strokes.isEmpty || _saving ? null : _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(context.tr('save')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignaturePainter extends CustomPainter {
  _SignaturePainter(this.strokes);

  final List<List<Offset>> strokes;

  static void paintStrokes(
    Canvas canvas,
    Size size,
    List<List<Offset>> strokes,
  ) {
    final paint = Paint()
      ..color = const Color(0xFF111827)
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      if (stroke.length == 1) {
        canvas.drawPoints(ui.PointMode.points, stroke, paint);
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (var i = 1; i < stroke.length; i++) {
        final prev = stroke[i - 1];
        final cur = stroke[i];
        path.quadraticBezierTo(
          prev.dx,
          prev.dy,
          (prev.dx + cur.dx) / 2,
          (prev.dy + cur.dy) / 2,
        );
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  void paint(Canvas canvas, Size size) => paintStrokes(canvas, size, strokes);

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}
