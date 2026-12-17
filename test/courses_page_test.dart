import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:courses_app/courses_page.dart';

const course = Course(title: 'Dart', summary: 'Язык', topics: ['Типы']);

void main() {
  testWidgets('FutureBuilder shows courses, Navigator opens and closes one', (tester) async {
    await tester.pumpWidget(MaterialApp(home: CoursesPage(
      load: () => Future.delayed(const Duration(seconds: 1), () => [course]))));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    await tester.tap(find.text('Dart'));
    await tester.pumpAndSettle();
    expect(find.text('Типы'), findsOneWidget);
    await tester.tap(find.text('К списку курсов'));
    await tester.pumpAndSettle();
    expect(find.text('Курсы'), findsOneWidget);
    expect(find.text('Типы'), findsNothing);
  });

  testWidgets('Loading error can be retried', (tester) async {
    var calls = 0;
    await tester.pumpWidget(MaterialApp(home: CoursesPage(load: () async {
      if (++calls == 1) throw Exception('fail');
      return [course];
    })));
    await tester.pumpAndSettle();
    expect(find.text('Не удалось загрузить курсы'), findsOneWidget);
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Dart'), findsOneWidget);
  });

  testWidgets('Bundled course list is valid', (tester) async {
    final courses = await tester.runAsync(loadCourses);
    expect(courses, isNotEmpty);
  });
}
