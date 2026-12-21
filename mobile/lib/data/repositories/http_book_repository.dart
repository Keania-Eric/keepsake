import 'dart:async';

import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../api/book_json.dart';
import '../models/book.dart';
import '../models/chapter.dart';
import '../models/name_ideas.dart';
import '../models/photo.dart';
import '../models/print_check.dart';
import '../models/spread.dart';
import 'book_repository.dart';
import 'photo_repository.dart';

/// [BookRepository] against the books API (openapi/paths/books.yaml). The
/// guided tour's demo runs on an in-memory mock and never reaches the server.
class HttpBookRepository implements BookRepository {
  HttpBookRepository({
    required this._api,
    required this._token,
    required PhotoRepository photos,
    this._clock,
  }) : _library = photos;

  final ApiClient _api;
  final Future<String?> Function() _token;
  final PhotoRepository _library;
  final DateTime Function()? _clock;

  final _photos = <String, Future<BookPhotos>>{};
  final _revisions = <String, int>{};
  MockBookRepository? _demo;

  /// The queued background uploads, for tests.
  @visibleForTesting
  Future<void> uploads = Future.value();

  Future<Map<String, dynamic>> _get(String path) async =>
      await _api.get(path, token: await _token()) ?? const {};

  /// Loads a book's photos once per launch and resumes the uploads of any
  /// still pending that this device has (an earlier try failed, or the app
  /// closed mid-way).
  Future<BookPhotos> _photosOf(String id) =>
      _photos[id] ??= _loadPhotos(id).catchError((Object e) {
        _photos.remove(id);
        throw e;
      });

  Future<BookPhotos> _loadPhotos(String id) async {
    final json = (await _get('books/$id/photos'))['photos'] as List;
    // Only this book's photos: reading the whole library would ask for
    // permission and load thousands of entries.
    final refs = {
      for (final j in json.cast<Map<String, dynamic>>())
        j['client_ref'] as String,
    };
    final library = (await Future.wait(refs.map(_library.find))).nonNulls
        .toList();
    final photos = BookPhotos.fromJson(json, library);
    final byRef = {for (final p in library) p.id: p};
    final pending = [
      for (final j in json.cast<Map<String, dynamic>>())
        if (j['status'] == 'pending' && byRef[j['client_ref']] != null)
          (byRef[j['client_ref']]!, j['id'] as String),
    ];
    if (pending.isNotEmpty) _queue(pending);
    return photos;
  }

  void _queue(List<(Photo, String)> photos) {
    uploads = uploads.then((_) => _uploadAll(photos));
  }

  Future<Book> _book(Map<String, dynamic>? json) async {
    final j = json ?? const <String, dynamic>{};
    final id = j['id'] as String;
    _revisions[id] = j['revision'] as int;
    return BookJson.book(j, await _photosOf(id));
  }

  @override
  Future<List<Book>> shelf() async {
    if (_demo case final d?) return d.shelf();
    final books = (await _get('books'))['books'] as List;
    return Future.wait([
      for (final b in books.cast<Map<String, dynamic>>()) _book(b),
    ]);
  }

  @override
  Future<Book?> currentDraft() async {
    if (_demo case final d?) return d.currentDraft();
    final json = await _api.get('books/current-draft', token: await _token());
    return json == null ? null : _book(json);
  }

  @override
  Future<Book> startDraft(List<Photo> photos) async {
    if (_demo case final d?) return d.startDraft(photos);
    final json = await _api.post(
      'books',
      body: {'photos': photos.map(BookJson.photoInput).toList()},
      token: await _token(),
    );
    final created = (json?['photos'] as List).cast<Map<String, dynamic>>();
    final book = json?['book'] as Map<String, dynamic>;
    _photos[book['id'] as String] = Future.value(
      BookPhotos.fromJson(created, photos),
    );
    _queue([
      for (var i = 0; i < created.length; i++)
        (photos[i], created[i]['id'] as String),
    ]);
    return _book(book);
  }

  /// One at a time, in picked order. A failed photo is skipped; it stays
  /// pending on the server and is sent again on the next launch.
  Future<void> _uploadAll(List<(Photo, String)> photos) async {
    for (final (photo, id) in photos) {
      try {
        await _library.upload(photo, serverId: id);
      } on Object catch (e) {
        debugPrint('Upload of ${photo.id} failed: $e');
      }
    }
  }

  @override
  Future<List<Chapter>> chapters(Book book) async {
    if (_demo case final d?) return d.chapters(book);
    return BookJson.chapters(await _get('books/${book.id}/chapters'));
  }

  @override
  Future<NameIdeas> nameIdeas(Book book) async {
    if (_demo case final d?) return d.nameIdeas(book);
    return BookJson.nameIdeas(await _get('books/${book.id}/name-ideas'));
  }

  @override
  Future<PrintCheck> printCheck(Book book) async {
    if (_demo case final d?) return d.printCheck(book);
    final json = await _get('books/${book.id}/print-check');
    return BookJson.printCheck(json, await _photosOf(book.id));
  }

  @override
  Future<Book> saveTitle(
    Book book, {
    required String title,
    String? subtitle,
  }) async {
    if (_demo case final d?) {
      return d.saveTitle(book, title: title, subtitle: subtitle);
    }
    return _patch(book, {'title': title, 'subtitle': subtitle});
  }

  @override
  Future<Book> save(Book book) async {
    if (_demo case final d?) return d.save(book);
    return _patch(book, {
      'title': book.title,
      'subtitle': book.subtitle,
      'spine_text': book.spineText,
      'format': BookJson.snake(book.format),
      'cover': BookJson.cover(book.cover, await _photosOf(book.id)),
    });
  }

  Future<Book> _patch(Book book, Map<String, dynamic> changes) async => _book(
    await _api.patch('books/${book.id}', body: changes, token: await _token()),
  );

  @override
  Future<List<Spread>> spreads(Book book) async {
    if (_demo case final d?) return d.spreads(book);
    final json = await _get('books/${book.id}/spreads');
    _revisions[book.id] = json['revision'] as int;
    return BookJson.spreads(json, await _photosOf(book.id));
  }

  /// Throws an [ApiException] with status 409 when another device changed
  /// the book since its spreads were loaded.
  @override
  Future<void> saveSpreads(Book book, List<Spread> spreads) async {
    if (_demo case final d?) return d.saveSpreads(book, spreads);
    final revision = _revisions[book.id] ?? 1;
    final json = await _api.put(
      'books/${book.id}/spreads',
      body: BookJson.spreadsBody(revision, spreads, await _photosOf(book.id)),
      token: await _token(),
    );
    _revisions[book.id] = json?['revision'] as int? ?? revision + 1;
  }

  @override
  Future<Book> duplicate(Book book) async {
    if (_demo case final d?) return d.duplicate(book);
    final photos = await _photosOf(book.id);
    final json = await _api.post(
      'books/${book.id}/copies',
      token: await _token(),
    );
    _photos[json?['id'] as String] = Future.value(photos);
    return _book(json);
  }

  @override
  Future<void> delete(Book book) async {
    if (_demo case final d?) return d.delete(book);
    await _api.delete('books/${book.id}', token: await _token());
    _photos.remove(book.id)?.ignore();
    _revisions.remove(book.id);
  }

  @override
  Future<void> beginDemo() async {
    _demo = MockBookRepository(clock: _clock);
  }

  @override
  Future<void> endDemo() async {
    _demo = null;
  }
}
