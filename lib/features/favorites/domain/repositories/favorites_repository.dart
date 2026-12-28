import 'package:shahmelo/shared/domain/entities/track.dart';

abstract interface class FavoritesRepository {
  Future<Set<String>> getFavoriteIds();

  Future<Set<String>> toggleFavorite(Track track);
}
