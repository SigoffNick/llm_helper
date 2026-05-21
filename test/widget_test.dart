import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:llm_helper/debug_vars_reader_widget.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DebugVarsReaderWidget', () {
    testWidgets('renders and expands nested JSON nodes', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DebugVarsReaderWidget(
              jsonData: <String, dynamic>{
                'user': <String, dynamic>{
                  'name': 'Nick',
                  'stats': <String, dynamic>{'score': 7},
                },
                'items': <int>[1, 2],
              },
            ),
          ),
        ),
      );

      expect(find.text('Variables'), findsNWidgets(2));
      expect(find.textContaining('user: {} 2 entries'), findsNothing);

      await tester.tap(find.byKey(const ValueKey<String>('toggle:root')));
      await tester.pumpAndSettle();

      expect(find.textContaining('user: {} 2 entries'), findsOneWidget);
      expect(find.textContaining('items: [] 2 items'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('toggle:root/user')));
      await tester.pumpAndSettle();

      expect(find.textContaining('name: "Nick"'), findsOneWidget);
      expect(find.textContaining('stats: {} 1 entry'), findsOneWidget);
    });

    testWidgets('copies leaf values to the clipboard on long press',
        (WidgetTester tester) async {
      final log = <MethodCall>[];

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (MethodCall methodCall) async {
        log.add(methodCall);
        return null;
      });

      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DebugVarsReaderWidget(
              jsonData: <String, dynamic>{'name': 'Nick'},
              initiallyExpanded: true,
            ),
          ),
        ),
      );

      await tester.longPress(find.byKey(const ValueKey<String>('leaf:root/name')));
      await tester.pump();

      expect(
        log.where((MethodCall call) => call.method == 'Clipboard.setData').single.arguments,
        <String, dynamic>{'text': 'Nick'},
      );
      expect(find.text('Copied 4 characters'), findsOneWidget);
    });
  });
}
