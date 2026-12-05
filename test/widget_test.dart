import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:courses_app/main.dart';

void main() {
  tearDown(() => Get.reset());
  testWidgets('Timer starts, pauses and resets', (tester) async {
    await tester.pumpWidget(const CoursesApp());
    expect(find.text('00:00:00'), findsOneWidget);
    await tester.tap(find.text('Старт'));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Пауза'), findsOneWidget);
    await tester.tap(find.text('Пауза'));
    await tester.pump();
    expect(Get.find<DemoController>().running.value, false);
    await tester.tap(find.byTooltip('Сбросить таймер'));
    await tester.pump();
    expect(find.text('00:00:00'), findsOneWidget);
  });
  test('HTTP response and timer query', () async {
    final c = DemoController(client: MockClient((r) async {
      expect(r.url.host, 'httpbin.org');
      expect(r.url.queryParameters['timer_seconds'], '5');
      return http.Response('{"ok":true}', 200);
    }));
    c.seconds.value = 5;
    await c.send();
    expect(c.status.value, 200);
    expect(c.response.value, contains('"ok": true'));
    expect(c.loading.value, false);
    c.onClose();
  });
  test('Server error is displayed', () async {
    final c = DemoController(client: MockClient((_) async => http.Response('Unavailable', 503)));
    await c.send();
    expect(c.status.value, 503);
    expect(c.error.value, contains('503'));
    expect(c.loading.value, false);
    c.onClose();
  });
}
