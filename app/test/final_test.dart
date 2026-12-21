import 'dart:ffi';
import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqlite3/open.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fence_calculator/models/project.dart';
import 'package:fence_calculator/database/database_helper.dart';

void main() {
  final db = DatabaseHelper.instance;
  final p = FenceProject.defaults()
      .copyWith(length: 150, gates: 1, postPrice: 10, panelPrice: 50);
  final corner = p.copyWith(options: {
    'runs': [
      [100.0, 1, false],
      [50.0, 0, true]
    ],
    'slope': 'Rack'
  });
  late Directory temp;
  setUpAll(() async {
    if (Platform.isWindows) {
      open.overrideFor(
          OperatingSystem.windows, () => DynamicLibrary.open('winsqlite3.dll'));
    }
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    temp = await Directory.current.createTemp('dbtest');
    await databaseFactory.setDatabasesPath(temp.path);
  });
  tearDownAll(() async {
    await db.close();
    await temp.delete(recursive: true);
  });
  test('9 shared post', () {
    expect(corner.estimate().linePosts, 21);
  });
  test('10 price book persists', () async {
    await db.setDefaults(p);
    await db.close();
    expect((await db.defaults()).postPrice, 10);
  });
  test('11 rail waste', () {
    final r = p.estimate();
    expect(
        [r.rails, r.railWaste, r.railsWithWaste, r.totalPosts, r.concreteBags],
        [38, 4, 42, 22, 22]);
  });
  test('12 totals', () {
    expect(p.estimate().totalCost, 1170);
    expect(p.estimate().costPerUnitLength, 7.8);
    expect(p.copyWith(options: {'tax': 10.0}).estimate().totalCost, 1287);
    expect(
        p
            .copyWith(options: {
              'tax': 10.0,
              'hours': 2.0,
              'rate': 50.0,
              'markup': 10.0
            })
            .estimate()
            .totalCost,
        1514);
  });
  test('13 invalid dimensions', () {
    for (final x in [
      p.copyWith(length: 0),
      p.copyWith(height: 0),
      p.copyWith(spacing: 0)
    ]) {
      expect(x.estimate, throwsArgumentError);
    }
  });
  test('14 save reopen', () async {
    final saved = await db.save(corner);
    await db.close();
    final reopened = (await db.getById(saved.id!))!;
    expect(reopened.toMap(), saved.toMap());
    expect(reopened.estimate().totalCost, saved.estimate().totalCost);
  });
}
