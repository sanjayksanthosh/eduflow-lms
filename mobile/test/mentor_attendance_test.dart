import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:asquare_campus_mobile/core/api_client.dart';
import 'package:asquare_campus_mobile/core/theme.dart';
import 'package:asquare_campus_mobile/repos/mentor_repository.dart';
import 'package:asquare_campus_mobile/screens/mentor/mentor_attendance_screen.dart';

MockClient _mockApi(List<http.Request> requests) {
  return MockClient((request) async {
    requests.add(request);
    final path = request.url.path;

    if (path.endsWith('/mentor/batches')) {
      return http.Response(
        jsonEncode({
          'success': true,
          'data': [
            {
              'id': 'b1',
              'name': 'Advanced Power BI and Analytics Cohort',
              'code': 'PBI-2026',
              '_count': {'students': 1},
            },
            {
              'id': 'b2',
              'name': 'Flutter Mobile Engineering',
              'code': 'FLT-2026',
              '_count': {'students': 0},
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    }

    if (path.endsWith('/attendance')) {
      return http.Response(
        jsonEncode({
          'success': true,
          'data': {
            'batch': {'name': 'Advanced Power BI and Analytics Cohort'},
            'date': '2026-12-07',
            'students': [
              {
                'id': 's1',
                'name': 'Alice Student',
                'admissionNumber': 'EDF-2026-0001',
                'email': 'student.alice@asquare-campus.app',
                'attendance': {'status': 'PRESENT'},
              },
            ],
          },
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    }

    return http.Response(
      jsonEncode({'success': false, 'message': 'Not found'}),
      404,
      headers: {'content-type': 'application/json'},
    );
  });
}

MentorRepository _repo(http.Client client) {
  final api = ApiClient(client: client)..baseUrl = 'http://api.test/api';
  return MentorRepository(api);
}

Widget _host(MentorRepository repo) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: MentorAttendanceScreen(repo: repo)),
  );
}

void main() {
  testWidgets('attendance dropdown and status chip fit a narrow phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320 * 3, 700 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final requests = <http.Request>[];
    await tester.pumpWidget(_host(_repo(_mockApi(requests))));
    await tester.pumpAndSettle();

    // Any RenderFlex overflow inside the batch dropdown or status chip is
    // reported as a test exception.
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Advanced Power BI'), findsOneWidget);
    expect(find.text('Alice Student'), findsOneWidget);
    expect(find.text('Present'), findsOneWidget);

    // The batch dropdown keeps the selected label inside the field.
    expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);

    // Change a status through the compact popup menu.
    await tester.tap(find.text('Present'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Late'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Late'), findsOneWidget);
    expect(find.text('Present'), findsNothing);
  });
}
