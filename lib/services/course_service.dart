import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/course.dart';

class CourseService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com/posts';

  // ── READ ──────────────────────────────────────────────────────────────────
  Future<List<Course>> fetchCourses() async {
    final response = await http.get(Uri.parse('$_baseUrl?_limit=10'));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Course.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load courses (${response.statusCode})');
    }
  }

  // ── CREATE ────────────────────────────────────────────────────────────────
  Future<Course> addCourse({
    required String title,
    required String body,
    int userId = 1,
  }) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: json.encode({'title': title, 'body': body, 'userId': userId}),
    );

    if (response.statusCode == 201) {
      return Course.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to add course (${response.statusCode})');
    }
  }

  // ── UPDATE ────────────────────────────────────────────────────────────────
  Future<Course> updateCourse(Course course) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/${course.id}'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: json.encode(course.toJson()),
    );

    if (response.statusCode == 200) {
      return Course.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to update course (${response.statusCode})');
    }
  }

  // ── DELETE ────────────────────────────────────────────────────────────────
  Future<void> deleteCourse(int id) async {
    final response = await http.delete(Uri.parse('$_baseUrl/$id'));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete course (${response.statusCode})');
    }
  }
}
