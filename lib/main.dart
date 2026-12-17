import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'courses_page.dart';

void main() => runApp(const CoursesApp());

class DemoController extends GetxController {
  DemoController({http.Client? client}) : client = client ?? http.Client();
  final http.Client client;
  final seconds = 0.obs, running = false.obs, loading = false.obs;
  final response = ''.obs, error = ''.obs;
  final status = RxnInt(), latency = RxnInt();
  final watch = Stopwatch();
  Timer? ticker;
  String get clock => '${(seconds.value ~/ 3600).toString().padLeft(2, '0')}:'
      '${(seconds.value ~/ 60 % 60).toString().padLeft(2, '0')}:'
      '${(seconds.value % 60).toString().padLeft(2, '0')}';

  void toggle() {
    if (watch.isRunning) {
      watch.stop();
      ticker?.cancel();
    } else {
      watch.start();
      ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
        seconds.value = watch.elapsed.inSeconds;
      });
    }
    seconds.value = watch.elapsed.inSeconds;
    running.value = watch.isRunning;
  }

  void reset() {
    ticker?.cancel();
    watch.stop();
    watch.reset();
    seconds.value = 0;
    running.value = false;
  }

  Future<void> send() async {
    if (loading.value) return;
    loading.value = true;
    response.value = error.value = '';
    status.value = latency.value = null;
    final requestWatch = Stopwatch()..start();
    try {
      final result = await client.get(Uri.https('httpbin.org', '/get', {
        'source': 'flutter-obx', 'timer_seconds': '${seconds.value}',
      })).timeout(const Duration(seconds: 20));
      if (isClosed) return;
      status.value = result.statusCode;
      try {
        response.value = const JsonEncoder.withIndent('  ').convert(jsonDecode(result.body));
      } on FormatException {
        response.value = result.body;
      }
      if (result.statusCode < 200 || result.statusCode >= 300) {
        error.value = 'Сервер вернул HTTP ${result.statusCode}';
      }
    } on TimeoutException {
      if (!isClosed) error.value = 'Сервер не ответил за 20 секунд. Повторите запрос.';
    } catch (_) {
      if (!isClosed) error.value = 'Не удалось отправить запрос. Проверьте подключение.';
    } finally {
      if (!isClosed) {
        latency.value = requestWatch.elapsedMilliseconds;
        loading.value = false;
      }
    }
  }

  @override
  void onClose() {
    ticker?.cancel();
    watch.stop();
    client.close();
    super.onClose();
  }
}

class CoursesApp extends StatelessWidget {
  const CoursesApp({super.key});
  @override
  Widget build(BuildContext context) => GetMaterialApp(
    title: 'Таймер и HTTP!!!!!!!!', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff087f74)),
      scaffoldBackgroundColor: const Color(0xfff5f7f8)),
    home: const DemoPage(),
  );
}

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});
  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  late final DemoController c;
  @override
  void initState() {super.initState(); c = Get.put(DemoController());}
  @override
  void dispose() {Get.delete<DemoController>(); super.dispose();}
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Таймер и HTTP'), actions: [
      TextButton.icon(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const CoursesPage())),
        icon: const Icon(Icons.school_outlined), label: const Text('Курсы')),
      const SizedBox(width: 8),
    ]),
    body: Align(alignment: Alignment.topCenter, child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 850),
      child: ListView(padding: const EdgeInsets.all(24), children: [
        const Text('Таймер', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        Obx(() => Semantics(label: 'Время ${c.clock}', child: FittedBox(
          alignment: Alignment.centerLeft, fit: BoxFit.scaleDown,
          child: Text(c.clock, style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w600, fontFamily: 'monospace'))))),
        const SizedBox(height: 16),
        Wrap(spacing: 12, runSpacing: 12, children: [
          Obx(() => FilledButton.icon(onPressed: c.toggle,
            icon: Icon(c.running.value ? Icons.pause : Icons.play_arrow),
            label: Text(c.running.value ? 'Пауза' : 'Старт'))),
          IconButton.outlined(onPressed: c.reset, icon: const Icon(Icons.restart_alt), tooltip: 'Сбросить таймер'),
        ]),
        const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Divider()),
        const Text('HTTP-запрос', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        const SelectableText('GET https://httpbin.org/get'),
        const SizedBox(height: 16),
        Align(alignment: Alignment.centerLeft, child: Obx(() => FilledButton.icon(
          onPressed: c.loading.value ? null : c.send,
          icon: c.loading.value ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send_outlined),
          label: Text(c.loading.value ? 'Отправляем…' : 'Отправить запрос')))),
        const SizedBox(height: 16),
        Obx(() => Wrap(spacing: 16, runSpacing: 8, children: [
          if (c.status.value != null) Text('HTTP ${c.status.value}', style: const TextStyle(fontWeight: FontWeight.bold)),
          if (c.latency.value != null) Text('${c.latency.value} мс'),
        ])),
        Obx(() => c.error.value.isEmpty ? const SizedBox.shrink() : Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(c.error.value, style: TextStyle(color: Theme.of(context).colorScheme.error)))),
        const SizedBox(height: 12),
        Obx(() => c.response.value.isEmpty ? const SizedBox.shrink() : Container(
          padding: const EdgeInsets.all(16), color: Colors.white,
          child: SelectableText(c.response.value, style: const TextStyle(fontFamily: 'monospace', fontSize: 14)))),
      ]),
    )),
  );
}
