// Dev tool (skipped in normal runs): renders the background family (every DecorStyle, light + dark) to PNGs, bare and
// behind sample content, to review the look (round 9 #30).
//   R9LOOK=docs/round9/look [R9LOOK_PREFIX=new] [R9LOOK_DPR=2] flutter test test/widget/r9_look_snap_test.dart
// Files: <prefix>_<style>_<light|dark>.png (bare) and <prefix>_<style>_<light|dark>_ui.png (behind sample cards).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';

import 'screen_harness.dart';

final _env = Platform.environment;

Widget _sample(BuildContext context) {
  final c = context.pc;
  Widget card(String title, String sub) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: PdfNovaCard(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(10)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w600, fontSize: 15),
                ),
                Text(sub, style: TextStyle(color: c.textSecondary, fontSize: 12.5)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
  return SafeArea(
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Sample screen',
          style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w700, fontSize: 22),
        ),
        const SizedBox(height: 4),
        Text('Text over the background must stay as readable as before.', style: TextStyle(color: c.textSecondary, fontSize: 14)),
        const SizedBox(height: 16),
        for (var i = 0; i < 8; i++) card('Quarterly report ${i + 1}.pdf', 'Today · 2.${i + 1} MB · 12 pages'),
      ],
    ),
  );
}

void main() {
  final out = _env['R9LOOK'];
  final prefix = _env['R9LOOK_PREFIX'] ?? 'new';
  final dpr = double.parse(_env['R9LOOK_DPR'] ?? '2');
  for (final style in [DecorStyle.home, DecorStyle.tools, DecorStyle.files, DecorStyle.settings, DecorStyle.workflow]) {
    for (final b in Brightness.values) {
      for (final ui_ in [false, true]) {
        testWidgets('snap ${style.name} ${b.name}${ui_ ? ' ui' : ''}', skip: out == null, (t) async {
          await loadRealFonts();
          t.view.devicePixelRatio = dpr;
          t.view.physicalSize = Size(412 * dpr, 915 * dpr);
          addTearDown(t.view.reset);
          final key = GlobalKey();
          await t.pumpWidget(
            MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: buildPdfNovaTheme(b),
              home: RepaintBoundary(
                key: key,
                child: Builder(
                  builder: (context) => Scaffold(
                    backgroundColor: context.pc.canvas,
                    body: Stack(
                      children: [
                        Positioned.fill(child: PdfNovaDecor(style: style)),
                        if (ui_) _sample(context),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
          await t.pump(const Duration(milliseconds: 100));
          final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await t.runAsync(() => boundary.toImage(pixelRatio: dpr));
          final png = await t.runAsync(() => image!.toByteData(format: ui.ImageByteFormat.png));
          Directory(out!).createSync(recursive: true);
          File('$out/${prefix}_${style.name}_${b.name}${ui_ ? '_ui' : ''}.png').writeAsBytesSync(png!.buffer.asUint8List());
        });
      }
    }
  }
}
