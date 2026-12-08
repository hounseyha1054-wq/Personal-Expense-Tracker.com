import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/core/network/api_client.dart';
import 'package:personal_expense_tracker/data/services/api_service.dart';

class _FakeApiClient implements ApiClient {
  @override
  Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'));
}

class _CapturingAdapter implements HttpClientAdapter {
  RequestOptions? options;
  List<int> body = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    this.options = options;
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        body.addAll(chunk);
      }
    }
    return ResponseBody.fromString(
      jsonEncode({
        'data': {'_id': 'u1', 'email': 'a@example.test', 'photoURL': '/uploads/avatars/a.png'},
      }),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('avatar is uploaded from bytes as multipart form data', () async {
    final client = _FakeApiClient();
    final adapter = _CapturingAdapter();
    client.dio.httpClientAdapter = adapter;

    final bytes = Uint8List.fromList([137, 80, 78, 71, 1, 2, 3, 4]);
    final user = await ApiService(client).uploadAvatar(bytes: bytes, fileName: 'me.png');

    expect(user.photoURL, '/uploads/avatars/a.png');
    expect(adapter.options!.method, 'POST');
    expect(adapter.options!.contentType, startsWith('multipart/form-data'));

    final sent = latin1.decode(adapter.body);
    expect(sent, contains('name="avatar"'));
    expect(sent, contains('filename="me.png"'));
    expect(sent, contains('content-type: image/png'));
    // The picture bytes themselves are in the request body.
    expect(sent, contains(latin1.decode(bytes)));
  });

  test('an empty file name falls back to avatar.jpg', () async {
    final client = _FakeApiClient();
    final adapter = _CapturingAdapter();
    client.dio.httpClientAdapter = adapter;

    await ApiService(client).uploadAvatar(bytes: Uint8List.fromList([1, 2, 3]), fileName: '');

    final sent = latin1.decode(adapter.body);
    expect(sent, contains('filename="avatar.jpg"'));
    expect(sent, contains('content-type: image/jpeg'));
  });

  test('image type is taken from the file extension', () {
    expect(ApiService.avatarSubType('a.PNG'), 'png');
    expect(ApiService.avatarSubType('a.webp'), 'webp');
    expect(ApiService.avatarSubType('a.jpg'), 'jpeg');
    expect(ApiService.avatarSubType('no-extension'), 'jpeg');
  });

  test('the upload path does not use dart:io, which browsers do not have', () {
    for (final path in [
      'lib/data/services/api_service.dart',
      'lib/data/repositories/auth_repository.dart',
      'lib/modules/profile/controllers/profile_controller.dart',
    ]) {
      expect(File(path).readAsStringSync(), isNot(contains("import 'dart:io'")), reason: path);
    }
  });
}
