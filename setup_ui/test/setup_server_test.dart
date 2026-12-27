import 'dart:convert';
import 'dart:io';

import 'package:flutter_mason/setup_server.dart';
import 'package:test/test.dart';

void main() {
  late SetupServer server;
  late Directory temp;
  late List<List<String>> calls;

  setUp(() async {
    temp = Directory.systemTemp.createTempSync();
    calls = [];
    server = await SetupServer.start(
      brick: Directory('../bricks/core/'),
      page: File('lib/setup.html'),
      runMason: (arguments, directory) {
        calls.add(arguments);
        return Process.start('dart', ['--version']);
      },
    );
  });
  tearDown(() async {
    await server.stop();
    temp.deleteSync(recursive: true);
  });

  Future<(int, String)> send(
    String method,
    String path, {
    Map<String, String> headers = const {},
    Object? body,
  }) async {
    final client = HttpClient();
    final request = await client.openUrl(method, server.url.resolve(path));
    headers.forEach(request.headers.set);
    if (body != null) request.write(jsonEncode(body));
    final response = await request.close();
    final text = await utf8.decoder.bind(response).join();
    client.close();
    return (response.statusCode, text);
  }

  Future<(int, String)> create(String output, {String? token}) => send(
        'POST',
        '/create',
        headers: {'x-setup-token': token ?? server.token},
        body: {
          'vars': {'name': 'My App'},
          'output': output,
        },
      );

  test('the page asks for every variable of the brick', () async {
    final (status, page) = await send('GET', '/');
    expect(status, 200);
    for (final name in ['name', 'org', 'state_management', 'font']) {
      expect(page, contains('"$name":{"type"'));
    }
    expect(page, isNot(contains('__CONFIG__')));
  });

  test('creates the app in an empty folder', () async {
    final (status, log) = await create('${temp.path}/app');
    expect(status, 200);
    expect(log, endsWith('\nexit:0'));
    expect(calls.first, ['get']);
    expect(calls.last, containsAllInOrder(['make', 'core', '-o']));
    expect(calls.last.last, '${temp.path}/app');
  });

  test('never writes into a folder with files', () async {
    File('${temp.path}/file').writeAsStringSync('');
    final (status, message) = await create(temp.path);
    expect(status, 400);
    expect(message, contains('not empty'));
    expect(calls, isEmpty);
  });

  test('rejects requests from other websites', () async {
    expect((await create('${temp.path}/app', token: 'guess')).$1, 403);
    expect((await send('GET', '/', headers: {'host': 'evil.example'})).$1, 403);
    expect(calls, isEmpty);
  });
}
