import 'package:connectivity_plus/connectivity_plus.dart';
import '../local/course_local_datasource.dart';
import '../models/course.dart';
import '../services/course_service.dart';

/// Repository — decides whether to use API or local cache.
/// UI → Provider → Repository → (API Service | Local DB)
class CourseRepository {
  final CourseService _api;
  final CourseLocalDataSource _local;

  CourseRepository({
    CourseService? api,
    CourseLocalDataSource? local,
  })  : _api = api ?? CourseService(),
        _local = local ?? CourseLocalDataSource();

  // ── Check connectivity ────────────────────────────────────────────────────
  Future<bool> _isOnline() async {
    final result = await Connectivity().checkConnectivity();
    return result != ConnectivityResult.none;
  }

  // ── FETCH: API first, fall back to cache ─────────────────────────────────
  Future<List<Course>> getCourses() async {
    if (await _isOnline()) {
      try {
        final courses = await _api.fetchCourses();
        await _local.cacheCourses(courses); // sync to local
        return courses;
      } catch (_) {
        // API failed — serve from cache
        return _local.getCourses();
      }
    } else {
      // Offline — serve from cache
      return _local.getCourses();
    }
  }

  // ── ADD ───────────────────────────────────────────────────────────────────
  Future<Course> addCourse(String title, String body) async {
    final course = await _api.addCourse(title: title, body: body);
    await _local.saveCourse(course);
    return course;
  }

  // ── UPDATE ────────────────────────────────────────────────────────────────
  Future<Course> updateCourse(Course course) async {
    final updated = await _api.updateCourse(course);
    final withId = updated.copyWith(id: course.id);
    await _local.saveCourse(withId);
    return withId;
  }

  // ── DELETE ────────────────────────────────────────────────────────────────
  Future<void> deleteCourse(int id) async {
    await _api.deleteCourse(id);
    await _local.deleteCourse(id);
  }

  // ── Expose connectivity stream for UI banner ──────────────────────────────
  Stream<ConnectivityResult> get connectivityStream =>
      Connectivity().onConnectivityChanged.map((list) =>
          list.isNotEmpty ? list.first : ConnectivityResult.none);

  Future<bool> get isOnline => _isOnline();
}
