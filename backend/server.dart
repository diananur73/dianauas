import 'dart:convert';
import 'dart:io';
import 'package:mime/mime.dart';

// Data storage (Memory with JSON file sync)
Map<String, dynamic> db = {'menukantin': [], 'pemesanan': []};

final File dbFile = File('backend/database.json');

void main() async {
  _loadDatabase();

  final server = await HttpServer.bind(InternetAddress.anyIPv4, 8081);
  print(
    '🚀 Local REST API Server berjalan di http://${server.address.host}:${server.port}',
  );

  await for (HttpRequest request in server) {
    if (request.method == 'OPTIONS') {
      _handleCors(request);
      request.response.statusCode = HttpStatus.ok;
      request.response.close();
      continue;
    }

    try {
      if (request.uri.path.startsWith('/uploads/')) {
        await _serveStaticFile(request);
      } else {
        await _routeRequest(request);
      }
    } catch (e) {
      _sendResponse(request, HttpStatus.internalServerError, {
        'error': e.toString(),
      });
    }
  }
}

Future<void> _serveStaticFile(HttpRequest request) async {
  _handleCors(request);
  // request.uri.path gives the decoded path, e.g. /uploads/Logo_GoSend.png
  // Mapping /uploads/ to assets/images/
  final localPath = request.uri.path.replaceFirst('/uploads/', '/');
  final file = File('assets/images$localPath');

  if (await file.exists()) {
    final mimeType = lookupMimeType(file.path) ?? 'application/octet-stream';
    request.response.headers.contentType = ContentType.parse(mimeType);
    request.response.headers.contentLength = await file.length();
    await file.openRead().pipe(request.response);
  } else {
    _sendResponse(request, HttpStatus.notFound, {'error': 'File not found'});
  }
}

void _handleCors(HttpRequest request) {
  request.response.headers.add('Access-Control-Allow-Origin', '*');
  request.response.headers.add(
    'Access-Control-Allow-Methods',
    'GET, POST, PUT, DELETE, OPTIONS',
  );
  request.response.headers.add(
    'Access-Control-Allow-Headers',
    'Origin, Content-Type, Accept, Authorization, X-Requested-With',
  );
  request.response.headers.add('Access-Control-Allow-Private-Network', 'true');
}

Future<void> _routeRequest(HttpRequest request) async {
  _handleCors(request);

  final pathSegments = request.uri.pathSegments;
  if (pathSegments.isEmpty || pathSegments.first != 'api') {
    return _sendResponse(request, HttpStatus.notFound, {'error': 'Not Found'});
  }

  if (pathSegments.length < 2) {
    return _sendResponse(request, HttpStatus.badRequest, {
      'error': 'Invalid Endpoint',
    });
  }

  final collection = pathSegments[1];
  final id = pathSegments.length > 2 ? pathSegments[2] : null;

  if (collection == 'menukantin') {
    await _handleMenukantin(request, id);
  } else if (collection == 'pemesanan') {
    await _handlePemesanan(request, id);
  } else if (collection == 'upload') {
    await _handleUpload(request);
  } else {
    _sendResponse(request, HttpStatus.notFound, {
      'error': 'Collection Not Found',
    });
  }
}

Future<void> _handleUpload(HttpRequest request) async {
  if (request.method == 'POST') {
    final rawFilename =
        request.uri.queryParameters['filename'] ??
        'upload_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final filename = rawFilename.replaceAll(' ', '_');
    final uploadDir = Directory('assets/images');
    if (!await uploadDir.exists()) {
      await uploadDir.create(recursive: true);
    }

    final file = File('${uploadDir.path}/$filename');
    final sink = file.openWrite();
    await request.listen(sink.add).asFuture();
    await sink.close();

    final host = request.headers.host ?? 'localhost:8081';
    String baseUrl = 'http://$host';
    if (!baseUrl.contains(':8081')) baseUrl = '$baseUrl:8081';

    if (baseUrl.contains('127.0.0.1') ||
        baseUrl.contains('localhost') ||
        baseUrl.contains('::1') ||
        baseUrl.contains('0.0.0.0')) {
      baseUrl = 'http://10.174.250.21:8081'; // Fallback to network IP
    }

    return _sendResponse(request, HttpStatus.created, {
      'url': '$baseUrl/uploads/$filename',
    });
  }
  return _sendResponse(request, HttpStatus.methodNotAllowed, {
    'error': 'Method not allowed',
  });
}

Future<void> _handleMenukantin(HttpRequest request, String? id) async {
  List alatList = db['menukantin'];

  if (request.method == 'GET') {
    final kategori = request.uri.queryParameters['kategori'];
    if (kategori != null && kategori != 'Semua') {
      alatList = alatList.where((e) => e['kategori'] == kategori).toList();
    }
    _sendResponse(request, HttpStatus.ok, alatList);
  } else if (request.method == 'POST') {
    final body = await _readBody(request);
    body['id'] = DateTime.now().millisecondsSinceEpoch.toString();
    body['createdAt'] = DateTime.now().toIso8601String();
    db['menukantin'].add(body);
    _saveDatabase();
    _sendResponse(request, HttpStatus.created, body);
  } else if (request.method == 'PUT' && id != null) {
    final body = await _readBody(request);
    final index = alatList.indexWhere((e) => e['id'] == id);
    if (index != -1) {
      db['menukantin'][index] = body;
      _saveDatabase();
      _sendResponse(request, HttpStatus.ok, body);
    } else {
      _sendResponse(request, HttpStatus.notFound, {
        'error': 'Alat tidak ditemukan',
      });
    }
  } else if (request.method == 'DELETE' && id != null) {
    db['menukantin'].removeWhere((e) => e['id'] == id);
    _saveDatabase();
    _sendResponse(request, HttpStatus.ok, {'message': 'Dihapus'});
  } else {
    _sendResponse(request, HttpStatus.methodNotAllowed, {
      'error': 'Method tidak didukung',
    });
  }
}

Future<void> _handlePemesanan(HttpRequest request, String? id) async {
  List pemesananList = db['pemesanan'];

  if (request.method == 'GET') {
    final email = request.uri.queryParameters['userEmail'];
    if (email != null) {
      pemesananList = pemesananList
          .where((e) => e['userEmail'] == email)
          .toList();
    }
    _sendResponse(request, HttpStatus.ok, pemesananList);
  } else if (request.method == 'POST') {
    final body = await _readBody(request);
    body['id'] = DateTime.now().millisecondsSinceEpoch.toString();
    body['createdAt'] = DateTime.now().toIso8601String();
    db['pemesanan'].add(body);
    _saveDatabase();
    _sendResponse(request, HttpStatus.created, body);
  } else if (request.method == 'PUT' && id != null) {
    final body = await _readBody(request);
    final index = pemesananList.indexWhere((e) => e['id'] == id);
    if (index != -1) {
      db['pemesanan'][index]['status'] = body['status'];
      _saveDatabase();
      _sendResponse(request, HttpStatus.ok, db['pemesanan'][index]);
    } else {
      _sendResponse(request, HttpStatus.notFound, {
        'error': 'Pemesanan tidak ditemukan',
      });
    }
  } else if (request.method == 'DELETE' && id != null) {
    db['pemesanan'].removeWhere((e) => e['id'] == id);
    _saveDatabase();
    _sendResponse(request, HttpStatus.ok, {'message': 'Dihapus'});
  } else {
    _sendResponse(request, HttpStatus.methodNotAllowed, {
      'error': 'Method tidak didukung',
    });
  }
}

void _loadDatabase() {
  if (dbFile.existsSync()) {
    db = jsonDecode(dbFile.readAsStringSync());
  } else {
    _saveDatabase();
  }
}

void _saveDatabase() {
  dbFile.writeAsStringSync(jsonEncode(db));
}

Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
  final content = await utf8.decoder.bind(request).join();
  return content.isEmpty ? {} : jsonDecode(content);
}

void _sendResponse(HttpRequest request, int statusCode, dynamic data) {
  request.response
    ..statusCode = statusCode
    ..headers.contentType = ContentType.json
    ..write(jsonEncode(data))
    ..close();
}
