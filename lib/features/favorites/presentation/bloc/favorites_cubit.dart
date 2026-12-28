import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shahmelo/features/favorites/domain/usecases/favorites_usecases.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

class FavoritesState extends Equatable {
  const FavoritesState({this.favoriteIds = const {}});

  final Set<String> favoriteIds;

  bool isFavorite(String trackId) => favoriteIds.contains(trackId);

  @override
  List<Object?> get props => [favoriteIds];
}

class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit({
    required GetFavoriteIdsUseCase getFavoriteIds,
    required ToggleFavoriteUseCase toggleFavorite,
  }) : _getFavoriteIds = getFavoriteIds,
       _toggleFavorite = toggleFavorite,
       super(const FavoritesState());

  final GetFavoriteIdsUseCase _getFavoriteIds;
  final ToggleFavoriteUseCase _toggleFavorite;

  Future<void> loadFavorites() async {
    final favoriteIds = await _getFavoriteIds();
    emit(FavoritesState(favoriteIds: favoriteIds));
  }

  Future<void> toggleFavorite(Track track) async {
    final favoriteIds = await _toggleFavorite(track);
    emit(FavoritesState(favoriteIds: favoriteIds));
  }
}
