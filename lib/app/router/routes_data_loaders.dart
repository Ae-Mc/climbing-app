import 'package:auto_route/auto_route.dart';
import 'package:climbing_app/features/rating/domain/entities/score.dart';
import 'package:climbing_app/features/rating/domain/repositories/rating_repository.dart';
import 'package:climbing_app/features/routes/data/datasources/routes_remote_datasource_impl.dart';
import 'package:climbing_app/features/routes/domain/entities/route.dart';
import 'package:get_it/get_it.dart';

Future<Route> loadRoute(String id, Parameters _) =>
    GetIt.I<RoutesApi>().routeById(id);

Future<Score?> loadScore(String id, Parameters query) async {
  final result = await GetIt.I<RatingRepository>().getRating(
    query.get('student') == 'true',
    query.get('female') == 'true',
    query.get('tourists') == 'true',
  );
  return result.fold(
    (failure) => throw failure,
    (scores) => scores.where((score) => score.user.id == id).firstOrNull,
  );
}
