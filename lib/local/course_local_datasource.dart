import 'package:hive_flutter/hive_flutter.dart';
import '../models/course.dart';

/// Handles all Hive (local storage) operations for courses.
class CourseLocalDataSource {
  static const String _boxName = 'courses';

  Future<Box<Course>> _openBox() async => Hive.openBox<Course>(_boxName);

  // ── READ ──────────────────────────────────────────────────────────────────
  Future<List<Course>> getCourses() async {
    final box = await _openBox();
    return box.values.toList();
  }

  // ── WRITE (cache full list after API fetch) ───────────────────────────────
  Future<void> cacheCourses(List<Course> courses) async {
    final box = await _openBox();
    await box.clear();
    final map = {for (final c in courses) c.id.toString(): c};
    await box.putAll(map);
  }

  // ── SAVE SINGLE ───────────────────────────────────────────────────────────
  Future<void> saveCourse(Course course) async {
    final box = await _openBox();
    await box.put(course.id.toString(), course);
  }

  // ── DELETE ────────────────────────────────────────────────────────────────
  Future<void> deleteCourse(int id) async {
    final box = await _openBox();
    await box.delete(id.toString());
  }

  // ── CHECK EMPTY ───────────────────────────────────────────────────────────
  Future<bool> isEmpty() async {
    final box = await _openBox();
    return box.isEmpty;
  }
}
