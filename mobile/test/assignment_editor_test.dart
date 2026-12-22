import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:asquare_campus_mobile/core/api_client.dart';
import 'package:asquare_campus_mobile/core/theme.dart';
import 'package:asquare_campus_mobile/repos/mentor_repository.dart';
import 'package:asquare_campus_mobile/screens/mentor/assignment_editor_screen.dart';

/// Serves the mentor endpoints used by the assignment composer.
MockClient _mockApi(
  List<http.Request> requests, {
  bool failBatches = false,
  bool failCreate = false,
}) {
  return MockClient((request) async {
    requests.add(request);
    final path = request.url.path;

    if (path.endsWith('/mentor/batches') && request.method == 'GET') {
      if (failBatches) {
        return http.Response(
          jsonEncode({'success': false, 'message': 'Could not load batches.'}),
          500,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response(
        jsonEncode({
          'success': true,
          'data': [
            {
              'id': 'b1',
              'name': 'Batch One',
              'code': 'B1',
              '_count': {'students': 3},
            },
            {
              'id': 'b2',
              'name': 'Batch Two',
              'code': 'B2',
              '_count': {'students': 5},
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    }

    if (path.endsWith('/mentor/assignments') && request.method == 'POST') {
      if (failCreate) {
        return http.Response(
          jsonEncode({'success': false, 'message': 'Batch is required'}),
          400,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response(
        jsonEncode({
          'success': true,
          'data': {'id': 'a1', 'title': 'Week 1 task'},
        }),
        201,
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
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AssignmentEditorScreen(repo: repo),
              ),
            ),
            child: const Text('open editor'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('editor loads batches without runtime exceptions', (
    tester,
  ) async {
    final requests = <http.Request>[];
    await tester.pumpWidget(_host(_repo(_mockApi(requests))));
    await tester.tap(find.text('open editor'));
    await tester.pumpAndSettle();

    // Regression: setState callbacks that returned a Future used to throw here.
    expect(tester.takeException(), isNull);

    expect(find.text('New assignment'), findsOneWidget);
    expect(find.text('Create assignment'), findsOneWidget);
    expect(find.textContaining('Batch One'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Publish assignment'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Publish assignment'), findsOneWidget);
  });

  testWidgets('publishing posts the payload and closes the editor', (
    tester,
  ) async {
    final requests = <http.Request>[];
    await tester.pumpWidget(_host(_repo(_mockApi(requests))));
    await tester.tap(find.text('open editor'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title'),
      'Week 1 task',
    );
    await tester.pump();

    final publish = find.text('Publish assignment');
    await tester.scrollUntilVisible(
      publish,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(publish);
    await tester.pumpAndSettle();

    final posts = requests.where(
      (request) =>
          request.method == 'POST' &&
          request.url.path.endsWith('/mentor/assignments'),
    );
    expect(posts, hasLength(1));

    final payload = jsonDecode(posts.single.body) as Map<String, dynamic>;
    expect(payload['title'], 'Week 1 task');
    expect(payload['batchId'], 'b1');
    expect(payload['maxMarks'], 100);
    expect(payload['status'], 'PUBLISHED');

    // The editor pops with `true` so the tasks list can refresh.
    expect(find.text('open editor'), findsOneWidget);
    expect(find.text('Create assignment'), findsNothing);
  });

  testWidgets('server validation errors are shown and the editor stays open', (
    tester,
  ) async {
    final requests = <http.Request>[];
    await tester.pumpWidget(_host(_repo(_mockApi(requests, failCreate: true))));
    await tester.tap(find.text('open editor'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title'),
      'Week 1 task',
    );
    await tester.pump();

    final publish = find.text('Publish assignment');
    await tester.scrollUntilVisible(
      publish,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(publish);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Batch is required'), findsOneWidget);
    expect(find.byType(AssignmentEditorScreen), findsOneWidget);
  });

  testWidgets('batch loading failures show a retry surface', (tester) async {
    final requests = <http.Request>[];
    await tester.pumpWidget(
      _host(_repo(_mockApi(requests, failBatches: true))),
    );
    await tester.tap(find.text('open editor'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Could not load batches.'), findsOneWidget);
  });
}
