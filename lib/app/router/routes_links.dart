import 'package:auto_route/auto_route.dart';
import 'package:climbing_app/app/router/app_router.gr.dart';
import 'package:climbing_app/features/rating/domain/entities/score.dart';
import 'package:climbing_app/features/routes/domain/entities/route.dart';

PageRouteInfo routeDetailsLink(Route route) =>
    RouteDetailsRoute(route: route).copyWith(params: {'id': route.id});

PageRouteInfo updateRouteLink(Route route) =>
    UpdateRouteRoute(route: route).copyWith(queryParams: {'id': route.id});

PageRouteInfo routeImagesLink(Route route) =>
    RouteImagesRoute(images: route.images).copyWith(params: {'id': route.id});

PageRouteInfo addAscentLink(Route route) =>
    AddAscentRoute(route: route).copyWith(queryParams: {'id': route.id});

PageRouteInfo userRatingLink(
  Score score, {
  required bool mustBeStudent,
  required bool mustBeFemale,
  required bool onlyTourists,
}) =>
    UserRatingRoute(score: score).copyWith(queryParams: {
      'id': score.user.id,
      if (mustBeStudent) 'student': 'true',
      if (mustBeFemale) 'female': 'true',
      if (onlyTourists) 'tourists': 'true',
    });
