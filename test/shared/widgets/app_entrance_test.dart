import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/shared/widgets/app_entrance.dart';

void main() {
  testWidgets('scrolling an entered child away and back does not replay '
      'its entrance', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ListView(
          children: [
            for (int i = 0; i < 30; i++)
              AppEntrance(
                key: ValueKey<int>(i),
                index: i,
                child: SizedBox(height: 100, child: Text('row $i')),
              ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -2500));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 2500));
    await tester.pump();

    final Opacity opacity = tester.widget<Opacity>(
      find.ancestor(of: find.text('row 0'), matching: find.byType(Opacity)),
    );
    expect(opacity.opacity, 1);
  });
}
