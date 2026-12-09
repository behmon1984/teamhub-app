import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:teamhub_app/api/api_exception.dart';
import 'package:teamhub_app/api/models.dart';
import 'package:teamhub_app/features/bug_report/data/bug_report_models.dart';
import 'package:teamhub_app/features/bug_report/data/bug_report_repository.dart';
import 'package:yaml/yaml.dart';

import '../../support/fakes.dart';

const _projectId = 'p-1';

Map<String, dynamic> _createdJson() => {
  'id': 'w-1',
  'project_id': _projectId,
  'plane_issue_id': null,
  'kind': 'bug',
  'title': 'Gold widget stale',
  'description': '',
  'repro_steps': null,
  'state_group': 'backlog',
  'state_name': 'Backlog',
  'priority': 'urgent',
  'plane_url': 'https://plane.test/w-1',
  'live_status': 'synced',
};

void main() {
  late Harness h;
  late BugReportRepository repo;

  setUp(() async {
    h = Harness((o) => jsonBody(_createdJson(), 201));
    await h.signIn('access-1', 'refresh-1');
    repo = BugReportRepository(h.api);
  });

  group('BugReportCreate JSON (contract field names)', () {
    test('omits null optional fields and sends the server defaults', () {
      expect(const BugReportCreate(title: 'x').toJson(), {
        'kind': 'bug',
        'title': 'x',
        'priority': 'medium',
        'attachment_ids': <String>[],
        'create_in_plane': true,
        'email_assignee': false,
        'blocked_by_ids': <String>[],
      });
    });

    test('uses repro_steps, attachment_ids, voice_id, assignee_id', () {
      final json = const BugReportCreate(
        title: 'x',
        kind: BugKind.task,
        reproSteps: '1. a',
        assigneeId: 'u-1',
        attachmentIds: ['a-1'],
        voiceId: 'v-1',
        emailAssignee: true,
      ).toJson();
      expect(json['repro_steps'], '1. a');
      expect(json['assignee_id'], 'u-1');
      expect(json['attachment_ids'], ['a-1']);
      expect(json['voice_id'], 'v-1');
      expect(json['email_assignee'], isTrue);
      expect(json['kind'], 'task');
      expect(json.containsKey('reproSteps'), isFalse);
    });
  });

  group('submit', () {
    test('POSTs to /v1/projects/{id}/bug-reports with the body', () async {
      final created = await repo.submit(
        _projectId,
        const BugReportCreate(
          title: 'Gold widget stale',
          description: 'desc',
          reproSteps: '1. open',
          priority: Priority.urgent,
          assigneeId: 'u-1',
          attachmentIds: ['a-1'],
          voiceId: 'v-1',
        ),
      );

      final r = h.adapter.requests.single;
      expect(r.method, 'POST');
      expect(r.path, '/v1/projects/p-1/bug-reports');
      expect(r.headers['Authorization'], 'Bearer access-1');
      expect(r.data, {
        'kind': 'bug',
        'title': 'Gold widget stale',
        'description': 'desc',
        'repro_steps': '1. open',
        'priority': 'urgent',
        'assignee_id': 'u-1',
        'attachment_ids': ['a-1'],
        'voice_id': 'v-1',
        'create_in_plane': true,
        'email_assignee': false,
        'blocked_by_ids': <String>[],
      });

      expect(created.id, 'w-1');
      expect(created.projectId, _projectId);
      expect(created.kind, BugKind.bug);
      expect(created.planeUrl, 'https://plane.test/w-1');
    });

    test('an API error is thrown as ApiException with its code', () async {
      h = Harness((o) => jsonBody(problem(400, 'validation_error'), 400));
      await h.signIn('access-1', 'refresh-1');
      repo = BugReportRepository(h.api);

      await expectLater(
        repo.submit(_projectId, const BugReportCreate(title: 'x')),
        throwsA(
          isA<ApiException>().having(
            (e) => e.code,
            'code',
            ErrorCode.validationError,
          ),
        ),
      );
    });
  });

  group('contract conformance', () {
    final spec = loadYaml(File('contract/openapi.yaml').readAsStringSync());
    final schemas = (spec['components'] as YamlMap)['schemas'] as YamlMap;

    test('every key of the body is a property of BugReportCreate', () {
      final schema = schemas['BugReportCreate'] as YamlMap;
      final props = (schema['properties'] as YamlMap).keys.cast<String>();
      final json = BugReportCreate(
        title: 'x',
        description: 'd',
        reproSteps: 's',
        assigneeId: 'u',
        voiceId: 'v',
        attachmentIds: const ['a'],
        blockedByIds: const ['b'],
      ).toJson();
      expect(props.toSet(), containsAll(json.keys));
      final required = (schema['required'] as YamlList).cast<String>();
      expect(json.keys.toSet(), containsAll(required));
    });

    test('Priority values match the contract enum', () {
      final values = ((schemas['Priority'] as YamlMap)['enum'] as YamlList)
          .cast<String>();
      expect(Priority.values.map((p) => p.name).toList(), values);
    });

    test('title limits match the contract', () {
      final title =
          ((schemas['BugReportCreate'] as YamlMap)['properties']
                  as YamlMap)['title']
              as YamlMap;
      expect(title['minLength'], 1);
      expect(title['maxLength'], BugReportCreate.titleMaxLength);
    });
  });
}
