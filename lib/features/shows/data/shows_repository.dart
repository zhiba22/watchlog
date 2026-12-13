import 'package:watchlog/features/shows/data/shows_page.dart';
import 'package:watchlog/features/shows/models/show.dart';

abstract interface class ShowsRepository {
  Future<ShowsPage> getPage(int page);

  Future<ShowsPage> search(String query);

  Future<Show> getById(int id);
}
