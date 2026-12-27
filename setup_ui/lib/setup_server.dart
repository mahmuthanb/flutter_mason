import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:yaml/yaml.dart';

/// Runs mason with [arguments] in [workingDirectory].
typedef MasonRunner = Future<Process> Function(
  List<String> arguments,
  String workingDirectory,
);

/// Serves the setup form on this computer only and runs mason with the answers.
class SetupServer {
  SetupServer._(this._server, this._brick, this._page, this._runMason);

  final HttpServer _server;
  final Directory _brick;
  final File _page;
  final MasonRunner _runMason;

  /// Other websites cannot read this, so they cannot start a setup.
  final token = base64Url.encode(
    List.generate(24, (_) => Random.secure().nextInt(256)),
  );
  bool _isRunning = false;

  Uri get url => Uri.parse('http://127.0.0.1:${_server.port}/');

  static Future<SetupServer> start({
    required Directory brick,
    required File page,
    MasonRunner runMason = _runGlobalMason,
  }) async {
    final http = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final server = SetupServer._(http, brick, page, runMason);
    http.listen(server._handle);
    return server;
  }

  Future<void> stop() => _server.close(force: true);

  Future<void> _handle(HttpRequest request) async {
    try {
      // A foreign host name means the request came through DNS rebinding.
      if (request.headers.value('host') != url.authority) {
        await _reply(request, HttpStatus.forbidden, 'Forbidden');
      } else if (request.method == 'GET' && request.uri.path == '/') {
        request.response.headers.contentType = ContentType.html;
        await _reply(request, HttpStatus.ok, _renderPage());
      } else if (request.method == 'POST' && request.uri.path == '/create') {
        if (request.headers.value('x-setup-token') != token) {
          await _reply(request, HttpStatus.forbidden, 'Forbidden');
        } else {
          await _create(request);
        }
      } else {
        await _reply(request, HttpStatus.notFound, 'Not found');
      }
    } catch (error) {
      stderr.writeln(error);
      try {
        await _reply(request, HttpStatus.internalServerError, '$error');
      } catch (_) {
        // The response has already started or the browser is gone.
      }
    }
  }

  Future<void> _reply(HttpRequest request, int status, String body) {
    request.response
      ..statusCode = status
      ..write(body);
    return request.response.close();
  }

  String _renderPage() {
    final brickYaml = File.fromUri(_brick.uri.resolve('brick.yaml'));
    final config = jsonEncode({
      'token': token,
      'directory': Directory.current.path,
      'separator': Platform.pathSeparator,
      'vars': (loadYaml(brickYaml.readAsStringSync()) as YamlMap)['vars'],
    });
    return _page
        .readAsStringSync()
        // Escaped so that a value can never close the script element.
        .replaceFirst('__CONFIG__', config.replaceAll('<', r'\u003c'));
  }

  /// Streams the output of mason. The last line is `exit:<code>`.
  Future<void> _create(HttpRequest request) async {
    final body = jsonDecode(await utf8.decoder.bind(request).join())
        as Map<String, dynamic>;
    final output = Directory(_expandHome('${body['output']}'.trim())).absolute;

    if ('${body['output']}'.trim().isEmpty) {
      return _reply(request, HttpStatus.badRequest, 'Choose a folder.');
    }
    if (FileSystemEntity.isFileSync(output.path) ||
        output.existsSync() && output.listSync().isNotEmpty) {
      return _reply(request, HttpStatus.badRequest,
          'This folder is not empty: ${output.path}');
    }
    if (_isRunning) {
      return _reply(
          request, HttpStatus.conflict, 'Another setup is still running.');
    }

    _isRunning = true;
    final workspace = Directory.systemTemp.createTempSync('flutter_mason');
    try {
      final files = workspace.uri;
      // Dart refuses to run hooks inside the pub cache, so mason gets a copy.
      _copy(_brick, Directory.fromUri(files.resolve('core/')));
      File.fromUri(files.resolve('mason.yaml')).writeAsStringSync(
        jsonEncode({
          'bricks': {
            'core': {'path': 'core'},
          },
        }),
      );
      final answers = File.fromUri(files.resolve('answers.json'))
        ..writeAsStringSync(jsonEncode(body['vars']));

      final response = request.response
        ..bufferOutput = false
        ..headers.contentType = ContentType('text', 'plain', charset: 'utf-8');
      // The setup must finish even if the browser tab is closed.
      response.done.ignore();
      void send(String text) {
        try {
          response.write(text);
        } catch (_) {}
      }

      var code = await _run(['get'], workspace.path, send);
      if (code == 0) {
        code = await _run(
          ['make', 'core', '-q', '-c', answers.path, '-o', output.path],
          workspace.path,
          send,
        );
      }
      send('\nexit:$code');
      await response.close();
    } finally {
      _isRunning = false;
      workspace.deleteSync(recursive: true);
    }
  }

  Future<int> _run(
    List<String> arguments,
    String directory,
    void Function(String) send,
  ) async {
    final process = await _runMason(arguments, directory);
    await process.stdin.close();
    await Future.wait([
      for (final stream in [process.stdout, process.stderr])
        stream.transform(utf8.decoder).forEach((text) => send(_plain(text))),
    ]);
    return process.exitCode;
  }

  static Future<Process> _runGlobalMason(
    List<String> arguments,
    String directory,
  ) =>
      Process.start(
        'dart',
        ['pub', 'global', 'run', 'mason_cli:mason', ...arguments],
        workingDirectory: directory,
        runInShell: Platform.isWindows,
      );

  static void _copy(Directory from, Directory to) {
    to.createSync(recursive: true);
    for (final entity in from.listSync()) {
      final name = entity.uri.pathSegments.lastWhere((part) => part.isNotEmpty);
      if (entity is File) {
        entity.copySync(to.uri.resolveUri(Uri(path: name)).toFilePath());
      } else if (entity is Directory && name != '.dart_tool') {
        _copy(
            entity, Directory.fromUri(to.uri.resolveUri(Uri(path: '$name/'))));
      }
    }
  }

  static String _plain(String text) =>
      text.replaceAll(RegExp(r'\x1B\[[0-9;?]*[A-Za-z]|\r'), '');

  static String _expandHome(String path) {
    final home =
        Platform.environment[Platform.isWindows ? 'USERPROFILE' : 'HOME'];
    return home != null && (path == '~' || path.startsWith('~/'))
        ? home + path.substring(1)
        : path;
  }
}
