import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:keepsake/core/theme/app_cover.dart';
import 'package:keepsake/data/api/api_client.dart';
import 'package:keepsake/data/models/book.dart';
import 'package:keepsake/data/models/cover_design.dart';
import 'package:keepsake/data/models/photo.dart';
import 'package:keepsake/data/models/spread.dart';
import 'package:keepsake/data/repositories/http_book_repository.dart';
import 'package:keepsake/data/repositories/mock_data.dart';
import 'package:keepsake/data/repositories/photo_repository.dart';

final _picked = MockData.library.take(20).toList();
String _sid(int i) =>
    '01a29700-0000-7000-8000-${i.toString().padLeft(12, '0')}';
const _bookId = '01a29700-0000-7000-8000-b00c00000001';

Map<String, dynamic> _photo(int i) => {
  'id': _sid(i),
  'client_ref': _picked[i].id,
  'taken_at': null,
  'width': 4032,
  'height': 3024,
  'status': 'pending',
  'url': null,
};

Map<String, dynamic> _book({int revision = 1, String status = 'draft'}) => {
  'id': _bookId,
  'status': status,
  'title': 'Untitled book',
  'subtitle': null,
  'spine_text': null,
  'format': 'hardcover',
  'cover': {
    'template': 'petal',
    'wrap_mode': 'full_photo',
    'shade': 'sage',
    'type': 'editorial',
    'wrap_photo_id': _sid(3),
  },
  'photo_count': 20,
  'page_count': 24,
  'print_ready': 0.96,
  'cover_photo_id': _sid(0),
  'edition': null,
  'edited_at': '2026-12-21T09:30:00Z',
  'revision': revision,
};

Map<String, dynamic> _page(String layout, List<int?> slots) => {
  'layout': layout,
  'slots': [
    for (final s in slots)
      s == null
          ? null
          : {
              'photo_id': _sid(s),
              'soft': s == 2,
              'adjust': {
                'zoom': 1,
                'offset_x': 0,
                'offset_y': 0,
                'quarter_turns': 0,
                'flipped': false,
                'fit': false,
              },
            },
  ],
  'caption': '',
  'place': 'below',
  'style': 'serif_italic',
  'heading': '',
  'soft_accepted': false,
};

http.Response _json(Object? body, [int status = 200]) => http.Response(
  body == null ? '' : jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

class _Uploads implements PhotoRepository {
  final sent = <(String, String)>[];

  @override
  Future<List<Photo>> recent() async => MockData.library;

  final looked = <String>[];

  @override
  Future<Photo?> find(String id) async {
    looked.add(id);
    return MockData.library.where((p) => p.id == id).firstOrNull;
  }

  @override
  Future<void> upload(Photo photo, {required String serverId}) async {
    if (photo == _picked[1]) throw Exception('network');
    sent.add((photo.id, serverId));
  }
}

void main() {
  late List<http.Request> requests;
  late _Uploads uploads;

  HttpBookRepository repo(Object? Function(http.Request r) answer) {
    requests = [];
    uploads = _Uploads();
    final client = MockClient((r) async {
      requests.add(r);
      return switch (answer(r)) {
        final http.Response res => res,
        final body => _json(body),
      };
    });
    return HttpBookRepository(
      api: ApiClient(baseUrl: 'http://api.test/v1', client: client),
      token: () async => 'kp_token',
      photos: uploads,
    );
  }

  test(
    'starting a draft sends photo metadata and uploads in the background',
    () async {
      final r = repo(
        (req) => {
          'book': _book(),
          'photos': [for (var i = 0; i < 20; i++) _photo(i)],
        },
      );

      final book = await r.startDraft(_picked);
      await r.uploads;

      final sent = requests.single;
      expect(sent.url.toString(), 'http://api.test/v1/books');
      expect(sent.headers['Authorization'], 'Bearer kp_token');
      final first =
          ((jsonDecode(sent.body) as Map)['photos'] as List).first as Map;
      expect(first['client_ref'], 'photo-1');
      expect(first['width'], 4032);
      expect(
        first['taken_at'],
        matches(RegExp(r'^2025-12-20T10:00:00[+-]\d\d:\d\d$')),
      );

      expect(book.id, _bookId);
      expect(book.photos, _picked);
      expect(book.coverPhoto, _picked[0].asset);
      expect(book.cover.template, CoverTemplate.petal);
      expect(book.cover.wrapPhoto, _picked[3].asset);
      expect(book.coverShade, AppCover.shades[CoverShade.sage]);
      expect(book.spine.width, 27);
      expect(book.spine.pattern, isNotNull);
      expect(book.printReady, 0.96);

      // Photo 2 failed; the rest still went, in picked order.
      expect(uploads.sent.length, 19);
      expect(uploads.sent.first, ('photo-1', _sid(0)));
      expect(uploads.sent[1], ('photo-3', _sid(2)));
    },
  );

  test('a restarted app matches photos by client_ref and saves spreads with their revision', () async {
    var revision = 3;
    final r = repo(
      (req) => switch ((req.method, req.url.path)) {
        ('GET', '/v1/books/current-draft') => _book(revision: revision),
        ('GET', '/v1/books/$_bookId/photos') => {
          'photos': [for (var i = 0; i < 20; i++) _photo(i)],
        },
        ('GET', '/v1/books/$_bookId/spreads') => {
          'revision': revision,
          'spreads': [
            for (var i = 0; i < 12; i++)
              {
                'number': 2 * i + 1,
                'chapter': '20 DEC',
                'left': _page('title', []),
                'right': _page('pair', [1, 2]),
              },
          ],
        },
        ('PUT', _) => {'revision': ++revision, 'spreads': <Object>[]},
        _ => http.Response('', 500),
      },
    );

    final book = (await r.currentDraft())!;
    final spreads = await r.spreads(book);
    expect(spreads.first.right.slots[0]!.asset, _picked[1].asset);
    expect(spreads.first.right.slots[1]!.soft, isTrue);
    expect(spreads.first.right.layout, PageLayout.pair);

    final moved = spreads.first.right.slots[0]!.copyWith(
      adjust: const PhotoAdjust(
        zoom: 2,
        offset: Offset(0.25, -0.1),
        quarterTurns: 1,
      ),
    );
    final edited = [
      spreads.first.withPage(
        false,
        spreads.first.right.copyWith(slots: [moved, null]),
      ),
      ...spreads.skip(1),
    ];
    await r.saveSpreads(book, edited);
    await r.saveSpreads(book, edited);

    final puts = requests.where((q) => q.method == 'PUT').toList();
    final body = jsonDecode(puts.first.body) as Map<String, dynamic>;
    expect(body['revision'], 3);
    expect((jsonDecode(puts.last.body) as Map)['revision'], 4);
    final right =
        ((body['spreads'] as List).first as Map)['right']
            as Map<String, dynamic>;
    final slots = right['slots'] as List;
    expect(right['layout'], 'pair');
    expect(right['style'], 'serif_italic');
    expect(slots[1], isNull);
    expect(slots[0], {
      'photo_id': _sid(1),
      'adjust': {
        'zoom': 2.0,
        'offset_x': 0.25,
        'offset_y': -0.1,
        'quarter_turns': 1,
        'flipped': false,
        'fit': false,
      },
    });
    expect(requests.where((q) => q.url.path.endsWith('/photos')).length, 1);
  });

  test(
    'saving the cover sends snake_case values and the wrap photo id',
    () async {
      final r = repo(
        (req) => switch (req.url.path) {
          '/v1/books/$_bookId/photos' => {
            'photos': [for (var i = 0; i < 20; i++) _photo(i)],
          },
          _ => _book(revision: 2),
        },
      );
      final book = (await r.currentDraft())!;
      await r.save(
        book.copyWith(
          spineText: 'DETTY',
          format: BookFormat.softcover,
          cover: book.cover.copyWith(
            template: CoverTemplate.boldShapes,
            wrapMode: PhotoWrapMode.aboveTitle,
            wrapPhoto: _picked[5].asset,
          ),
        ),
      );
      final patch = requests.last;
      expect(patch.method, 'PATCH');
      expect(jsonDecode(patch.body), {
        'title': 'Untitled book',
        'subtitle': null,
        'spine_text': 'DETTY',
        'format': 'softcover',
        'cover': {
          'template': 'bold_shapes',
          'wrap_mode': 'above_title',
          'shade': 'sage',
          'type': 'editorial',
          'wrap_photo_id': _sid(5),
        },
      });
    },
  );

  test(
    'pending photos this device has resume uploading after a restart',
    () async {
      final r = repo(
        (req) => switch (req.url.path) {
          '/v1/books/$_bookId/photos' => {
            'photos': [
              for (var i = 0; i < 20; i++)
                {..._photo(i), 'status': i < 15 ? 'uploaded' : 'pending'},
              {..._photo(0), 'id': _sid(99), 'client_ref': 'other-phone'},
            ],
          },
          '/v1/books' => {
            'books': [_book()],
          },
          _ => _book(),
        },
      );
      await Future.wait([r.currentDraft(), r.currentDraft(), r.shelf()]);
      await r.uploads;
      expect(requests.where((q) => q.url.path.endsWith('/photos')).length, 1);
      expect(uploads.sent, [
        for (var i = 15; i < 20; i++) (_picked[i].id, _sid(i)),
      ]);
      // Looks up only this book's photos, once each.
      expect(uploads.looked.toSet(), {
        for (var i = 0; i < 20; i++) _picked[i].id,
        'other-phone',
      });
      expect(uploads.looked, hasLength(21));
    },
  );

  test('no draft is null', () async {
    final r = repo((_) => http.Response('', 204));
    expect(await r.currentDraft(), isNull);
  });

  test('a stale save surfaces the conflict', () async {
    final r = repo(
      (req) => req.method == 'PUT'
          ? _json({'message': 'This book changed on another device.'}, 409)
          : {
              'photos': [for (var i = 0; i < 20; i++) _photo(i)],
            },
    );
    const book = Book(
      id: _bookId,
      title: 'x',
      status: BookStatus.draft,
      coverShade: AppCover.linenInk,
      spine: SpineDesign(
        board: AppCover.linenInk,
        ink: AppCover.linenInk,
        width: 30,
        height: 142,
      ),
    );
    await expectLater(
      r.saveSpreads(book, const []),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 409)),
    );
  });

  test('the demo tour never reaches the server', () async {
    final r = repo((_) => http.Response('', 500));
    await r.beginDemo();
    final draft = await r.startDraft(_picked);
    expect(await r.chapters(draft), isNotEmpty);
    expect((await r.shelf()).last.id, draft.id);
    await r.endDemo();
    expect(requests, isEmpty);
  });
}
