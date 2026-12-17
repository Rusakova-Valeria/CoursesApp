import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class Course {
  const Course({required this.title, required this.summary, required this.topics});

  factory Course.fromJson(Map<String, dynamic> json) => Course(
    title: json['title'] as String,
    summary: json['summary'] as String,
    topics: (json['topics'] as List<dynamic>).cast<String>(),
  );

  final String title;
  final String summary;
  final List<String> topics;
}

Future<List<Course>> loadCourses() async {
  final text = await rootBundle.loadString('assets/courses.json');
  return (jsonDecode(text) as List<dynamic>)
      .map((item) => Course.fromJson(item as Map<String, dynamic>))
      .toList();
}

/// Список курсов: данные загружает FutureBuilder.
class CoursesPage extends StatefulWidget {
  const CoursesPage({super.key, this.load = loadCourses});

  final Future<List<Course>> Function() load;

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  // Future хранится в состоянии, чтобы не загружать список при каждой перерисовке.
  late Future<List<Course>> _courses;

  @override
  void initState() {
    super.initState();
    _courses = widget.load();
  }

  void _retry() {
    setState(() {
      _courses = widget.load();
    });
  }

  void _open(Course course) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => CourseDetailsPage(course: course)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Курсы')),
    body: FutureBuilder<List<Course>>(
      future: _courses,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Не удалось загрузить курсы'),
                const SizedBox(height: 12),
                FilledButton(onPressed: _retry, child: const Text('Повторить')),
              ],
            ),
          );
        }
        final courses = snapshot.data ?? const <Course>[];
        if (courses.isEmpty) {
          return const Center(child: Text('Курсов пока нет'));
        }
        return ListView.separated(
          itemCount: courses.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (_, index) {
            final course = courses[index];
            return ListTile(
              title: Text(course.title),
              subtitle: Text(course.summary),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(course),
            );
          },
        );
      },
    ),
  );
}

/// Экран одного курса: открывается через Navigator.push.
class CourseDetailsPage extends StatelessWidget {
  const CourseDetailsPage({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(course.title)),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(course.summary, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        for (final topic in course.topics)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.check_circle_outline),
            title: Text(topic),
          ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('К списку курсов'),
          ),
        ),
      ],
    ),
  );
}
