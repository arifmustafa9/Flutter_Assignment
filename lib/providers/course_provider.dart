import 'package:flutter/material.dart';
import '../models/course.dart';
import '../repository/course_repository.dart';

enum ViewState { idle, loading, success, error, empty }

class CourseProvider extends ChangeNotifier {
  final CourseRepository _repo;

  CourseProvider({CourseRepository? repo})
      : _repo = repo ?? CourseRepository();

  List<Course> _courses = [];
  List<Course> _filteredCourses = [];
  ViewState _state = ViewState.idle;
  String _errorMessage = '';
  String _searchQuery = '';
  bool _isOffline = false;

  List<Course> get courses =>
      _searchQuery.isEmpty ? _courses : _filteredCourses;
  ViewState get state => _state;
  String get errorMessage => _errorMessage;
  bool get isLoading => _state == ViewState.loading;
  bool get isOffline => _isOffline;
  String get searchQuery => _searchQuery;

  // ── FETCH ─────────────────────────────────────────────────────────────────
  Future<void> fetchCourses() async {
    _setState(ViewState.loading);
    try {
      _isOffline = !(await _repo.isOnline);
      _courses = await _repo.getCourses();
      _applySearch();
      _setState(_courses.isEmpty ? ViewState.empty : ViewState.success);
    } catch (e) {
      _errorMessage = e.toString();
      _setState(ViewState.error);
    }
  }

  // ── SEARCH / FILTER ───────────────────────────────────────────────────────
  void search(String query) {
    _searchQuery = query.trim().toLowerCase();
    _applySearch();
    notifyListeners();
  }

  void _applySearch() {
    if (_searchQuery.isEmpty) {
      _filteredCourses = _courses;
      return;
    }
    _filteredCourses = _courses.where((c) {
      return c.title.toLowerCase().contains(_searchQuery) ||
          c.body.toLowerCase().contains(_searchQuery) ||
          c.id.toString().contains(_searchQuery);
    }).toList();
  }

  // ── ADD (optimistic) ──────────────────────────────────────────────────────
  Future<bool> addCourse(String title, String body) async {
    // Optimistic: insert a placeholder immediately
    final tempId = DateTime.now().millisecondsSinceEpoch;
    final optimistic = Course(id: tempId, title: title, body: body, userId: 1);
    _courses.insert(0, optimistic);
    _applySearch();
    notifyListeners();

    try {
      final real = await _repo.addCourse(title, body);
      // Replace placeholder with real response (keep a local-unique id for display)
      final idx = _courses.indexWhere((c) => c.id == tempId);
      if (idx != -1) {
        _courses[idx] = real.copyWith(
          id: _courses.length > 1 ? _courses[1].id + 1 : 101,
        );
      }
      _applySearch();
      notifyListeners();
      return true;
    } catch (e) {
      // Rollback
      _courses.removeWhere((c) => c.id == tempId);
      _applySearch();
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ── UPDATE (optimistic) ───────────────────────────────────────────────────
  Future<bool> updateCourse(Course updated) async {
    final idx = _courses.indexWhere((c) => c.id == updated.id);
    final original = idx != -1 ? _courses[idx] : null;

    // Optimistic update
    if (idx != -1) {
      _courses[idx] = updated;
      _applySearch();
      notifyListeners();
    }

    try {
      final result = await _repo.updateCourse(updated);
      if (idx != -1) _courses[idx] = result;
      _applySearch();
      notifyListeners();
      return true;
    } catch (e) {
      // Rollback
      if (idx != -1 && original != null) _courses[idx] = original;
      _applySearch();
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ── DELETE (optimistic) ───────────────────────────────────────────────────
  Future<bool> deleteCourse(int id) async {
    final idx = _courses.indexWhere((c) => c.id == id);
    final backup = idx != -1 ? _courses[idx] : null;

    // Optimistic remove
    _courses.removeWhere((c) => c.id == id);
    _applySearch();
    notifyListeners();

    try {
      await _repo.deleteCourse(id);
      return true;
    } catch (e) {
      // Rollback
      if (backup != null && idx != -1) _courses.insert(idx, backup);
      _applySearch();
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  void _setState(ViewState s) {
    _state = s;
    notifyListeners();
  }
}
