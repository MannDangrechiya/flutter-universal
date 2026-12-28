import 'dart:convert';
import 'dart:io';

const _packages = <String>[
  'flutter_book_viewer',
  'dart_api_response_kit',
  'dart_core_toolkit',
  'flutter_glass_ui',
  'flutter_universal_core',
  'flutter_universal_testing',
];

Future<Map<String, dynamic>> _getJson(HttpClient client, Uri uri) async {
  final req = await client.getUrl(uri);
  req.headers.set(HttpHeaders.userAgentHeader, 'flutter-universal-analytics');
  final token = Platform.environment['GITHUB_TOKEN'];
  if (token != null && token.isNotEmpty && uri.host == 'api.github.com') {
    req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
  }
  final res = await req.close();
  final body = await utf8.decoder.bind(res).join();
  if (res.statusCode < 200 || res.statusCode >= 300) {
    throw HttpException('HTTP ${res.statusCode} for $uri', uri: uri);
  }
  return jsonDecode(body) as Map<String, dynamic>;
}

Future<void> main(List<String> args) async {
  final outDir = Directory(args.isNotEmpty ? args.first : 'docs/metrics');
  if (!outDir.existsSync()) outDir.createSync(recursive: true);

  final client = HttpClient();
  final timestamp = DateTime.now().toUtc().toIso8601String();
  final pkgRows = <Map<String, Object?>>[];

  try {
    for (final pkg in _packages) {
      final info = await _getJson(
        client,
        Uri.parse('https://pub.dev/api/packages/$pkg'),
      );
      final score = await _getJson(
        client,
        Uri.parse('https://pub.dev/api/packages/$pkg/score'),
      );
      final latest = info['latest'] as Map<String, dynamic>;
      final versions = info['versions'] as List<dynamic>;
      pkgRows.add({
        'name': pkg,
        'version': latest['version'],
        'published': latest['published'],
        'versionCount': versions.length,
        'grantedPoints': score['grantedPoints'],
        'maxPoints': score['maxPoints'],
        'likeCount': score['likeCount'],
        'downloadCount30Days': score['downloadCount30Days'],
        'totalDownloads': null, // Unavailable via public pub.dev API
      });
    }

    final repo = await _getJson(
      client,
      Uri.parse('https://api.github.com/repos/MannDangrechiya/flutter-universal'),
    );

    final snapshot = {
      'collectedAtUtc': timestamp,
      'github': {
        'repo': repo['full_name'],
        'stars': repo['stargazers_count'],
        'forks': repo['forks_count'],
        'openIssuesAndPrs': repo['open_issues_count'],
      },
      'packages': pkgRows,
    };

    final jsonl = File('${outDir.path}/snapshots.jsonl');
    jsonl.writeAsStringSync('${jsonEncode(snapshot)}\n', mode: FileMode.append);

    final md = StringBuffer()
      ..writeln('# Flutter Universal — Ecosystem Growth Dashboard')
      ..writeln()
      ..writeln('**Last Collected (UTC):** `$timestamp`  ')
      ..writeln(
        '**GitHub (`MannDangrechiya/flutter-universal`):** '
        '${repo['stargazers_count']} stars · ${repo['forks_count']} forks · '
        '${repo['open_issues_count']} open issues/PRs',
      )
      ..writeln()
      ..writeln(
        '> Note: `downloadCount30Days` reflects pub.dev archive fetches (including CI/CD), not unique developers. Total lifetime downloads are not exposed by the public pub.dev API.',
      )
      ..writeln()
      ..writeln(
        '| Package | Version | Pub Points | Likes | 30d Downloads | Releases |',
      )
      ..writeln('|---|---:|---:|---:|---:|---:|');

    for (final p in pkgRows) {
      md.writeln(
        '| `${p['name']}` | ${p['version']} | '
        '${p['grantedPoints']}/${p['maxPoints']} | '
        '${p['likeCount']} | ${p['downloadCount30Days']} | ${p['versionCount']} |',
      );
    }

    File('${outDir.path}/WEEKLY_DASHBOARD.md').writeAsStringSync(md.toString());
    stdout.writeln('Collected metrics for ${pkgRows.length} packages at $timestamp');
  } finally {
    client.close();
  }
}
