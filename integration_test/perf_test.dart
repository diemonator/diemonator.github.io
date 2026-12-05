// Frame-time profile of every section with all animations running.
//
// Run in profile mode on a real renderer, e.g.:
//   flutter drive --profile -d macos \
//     --driver=test_driver/integration_test.dart \
//     --target=integration_test/perf_test.dart
// Prints build/raster stats per phase; slow frames (> 16.7 ms) are jank.
import 'dart:ui';

import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:portfolio/core/di/di.dart';
import 'package:portfolio/features/app/presentation/app.dart';
import 'package:portfolio/features/app/presentation/bloc/app_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized()
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('frame timings per section', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await GetIt.I.reset();
    DiExtensions.resetInitGuard();
    await GetIt.I.initDi(await SharedPreferences.getInstance());

    await tester.pumpWidget(
      BlocProvider<AppBloc>(
        create: (context) => GetIt.I<AppBloc>(),
        child: const App(),
      ),
    );
    await binding.delayed(const Duration(seconds: 2));

    final timings = <FrameTiming>[];
    SchedulerBinding.instance.addTimingsCallback(timings.addAll);

    Future<void> phase(String name, Future<void> Function() body) async {
      timings.clear();
      await body();
      // Timings are reported in batches; give the last ones time to land.
      await binding.delayed(const Duration(milliseconds: 300));
      _report(name, List.of(timings));
    }

    final context = tester.element(find.byType(Navigator).first);

    for (final route in ['/home', '/portfolio', '/profile', '/contacts']) {
      GoRouter.of(context).go(route);
      await phase('$route transition', () async {
        await binding.delayed(const Duration(milliseconds: 900));
      });
      await phase('$route idle', () async {
        await binding.delayed(const Duration(seconds: 3));
      });
      await phase('$route scroll', () async {
        final scrollable = find.byType(Scrollable).last;
        for (final dy in [-700.0, -700.0, 1400.0]) {
          await tester.fling(scrollable, Offset(0, dy), 2000);
          await binding.delayed(const Duration(milliseconds: 900));
        }
      });
    }
  });
}

void _report(String name, List<FrameTiming> frames) {
  if (frames.isEmpty) {
    // ignore: avoid_print
    print('PERF $name: no frames');
    return;
  }
  double ms(Duration d) => d.inMicroseconds / 1000;
  final build = frames.map((f) => ms(f.buildDuration)).toList()..sort();
  final raster = frames.map((f) => ms(f.rasterDuration)).toList()..sort();
  double p90(List<double> v) =>
      v[(v.length * 0.9).floor().clamp(0, v.length - 1)];
  double avg(List<double> v) => v.reduce((a, b) => a + b) / v.length;
  final janky = frames
      .where((f) => ms(f.buildDuration) > 16.7 || ms(f.rasterDuration) > 16.7)
      .length;
  // ignore: avoid_print
  print(
    'PERF ${name.padRight(22)} frames=${frames.length.toString().padLeft(3)} '
    'build avg=${avg(build).toStringAsFixed(1)} '
    'p90=${p90(build).toStringAsFixed(1)} '
    'max=${build.last.toStringAsFixed(1)} | '
    'raster avg=${avg(raster).toStringAsFixed(1)} '
    'p90=${p90(raster).toStringAsFixed(1)} '
    'max=${raster.last.toStringAsFixed(1)} | jank=$janky',
  );
}
