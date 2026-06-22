import 'package:flutter/material.dart';
import '../models/course.dart';
import '../services/course_service.dart';

enum ViewState { idle, loading, success, error }

class CourseProvider extends ChangeNotifier {
  final CourseService _service = CourseService();

  List<Course> _courses = [];
  ViewState _state = ViewState.idle;
  String _errorMessage = '';

  List<Course> get courses => _courses;
  ViewState get state => _state;
  String get errorMessage => _errorMessage;
  bool get isLoading => _state == ViewState.loading;

  // ── FETCH ─────────────────────────────────────────────────────────────────
  Future<void> fetchCourses() async {
    _setState(ViewState.loading);
    try {
      _courses = await _service.fetchCourses();
      _setState(ViewState.success);
    } catch (e) {
      _errorMessage = e.toString();
      _setState(ViewState.error);
    }
  }

  // ── ADD ───────────────────────────────────────────────────────────────────
  Future<bool> addCourse(String title, String body) async {
    _setState(ViewState.loading);
    try {
      final newCourse = await _service.addCourse(title: title, body: body);
      // JSONPlaceholder returns id=101 for every new post.
      // We insert at top with a locally-unique id for display.
      final displayCourse = newCourse.copyWith(
        id: _courses.isEmpty ? 101 : (_courses.first.id + 1),
      );
      _courses.insert(0, displayCourse);
      _setState(ViewState.success);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setState(ViewState.error);
      return false;
    }
  }

  // ── UPDATE ────────────────────────────────────────────────────────────────
  Future<bool> updateCourse(Course updated) async {
    _setState(ViewState.loading);
    try {
      final result = await _service.updateCourse(updated);
      final idx = _courses.indexWhere((c) => c.id == updated.id);
      if (idx != -1) _courses[idx] = result.copyWith(id: updated.id);
      _setState(ViewState.success);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setState(ViewState.error);
      return false;
    }
  }

  // ── DELETE ────────────────────────────────────────────────────────────────
  Future<bool> deleteCourse(int id) async {
    _setState(ViewState.loading);
    try {
      await _service.deleteCourse(id);
      _courses.removeWhere((c) => c.id == id);
      _setState(ViewState.success);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setState(ViewState.error);
      return false;
    }
  }

  void _setState(ViewState s) {
    _state = s;
    notifyListeners();
  }
}
