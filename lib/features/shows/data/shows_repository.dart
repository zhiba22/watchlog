import 'package:watchlog/features/shows/data/shows_page.dart';
import 'package:watchlog/features/shows/models/show.dart';

/// The catalogue of shows (public API). Every method throws only
/// `ApiException` subclasses.
abstract interface class ShowsRepository {
  /// One page of the whole catalogue, counted from 0.
  Future<ShowsPage> getPage(int page);

  /// Searches through the API's own query, not in a list fetched whole (R22).
  Future<ShowsPage> search(String query);

  Future<Show> getById(int id);
}
