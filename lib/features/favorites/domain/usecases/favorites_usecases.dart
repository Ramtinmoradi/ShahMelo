import 'package:shahmelo/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

class GetFavoriteIdsUseCase {
  const GetFavoriteIdsUseCase(this._repository);

  final FavoritesRepository _repository;

  Future<Set<String>> call() => _repository.getFavoriteIds();
}

class ToggleFavoriteUseCase {
  const ToggleFavoriteUseCase(this._repository);

  final FavoritesRepository _repository;

  Future<Set<String>> call(Track track) => _repository.toggleFavorite(track);
}
