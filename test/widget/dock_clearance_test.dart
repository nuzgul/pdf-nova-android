// Owner 2026-10-29 (Honor, 3-button navigation): "Add Document" sat behind the glass dock. The dock is 68 dp plus the
// phone's navigation area (about 48 dp with 3 buttons, 16–24 dp with gestures), so a fixed lift can't clear it on
// every phone: the floating button and the end of the Files list follow the page's bottom padding (the dock's height
// while the page runs under it).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/features/files/files_screen.dart';

import 'screen_harness.dart';

/// The shell's layout on a phone (lib/app/shell.dart): the page runs under a 68 dp dock that sits above the phone's
/// own navigation area ([navBar] dp).
Widget _underDock(double navBar, Widget page) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(padding: EdgeInsets.only(bottom: navBar), viewPadding: EdgeInsets.only(bottom: navBar)),
    child: Scaffold(
      extendBody: true,
      body: page,
      bottomNavigationBar: const SafeArea(top: false, child: SizedBox(key: Key('dock'), height: 69)),
    ),
  ),
);

void main() {
  for (final (name, navBar) in [('3-button navigation', 48.0), ('gesture navigation', 16.0), ('no navigation inset', 0.0)]) {
    testWidgets('Files: Add Document stays above the dock with $name', (t) async {
      await pumpScreen(t, _underDock(navBar, const FilesScreen()), size: const Size(392, 868));
      final fab = t.getRect(find.byType(FloatingActionButton));
      final dockTop = t.getRect(find.byKey(const Key('dock'))).top;
      expect(fab.bottom, lessThanOrEqualTo(dockTop - 8), reason: 'fully visible over the dock');
      expect(fab.bottom, greaterThan(dockTop - 40), reason: 'still where the thumb expects it, just above the dock');
      await closeScreen(t);
    });
  }
}
