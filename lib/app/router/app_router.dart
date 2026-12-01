import 'package:auto_route/auto_route.dart';
import 'package:climbing_app/app/router/app_router.gr.dart';
import 'package:climbing_app/app/router/guards/auth_guard.dart';
import 'package:climbing_app/app/router/restored_page.dart';
import 'package:climbing_app/app/router/routes_data_loaders.dart';
import 'package:climbing_app/features/add_ascent/presentation/pages/add_ascent_page.dart';
import 'package:climbing_app/features/rating/presentation/pages/user_rating_page.dart';
import 'package:climbing_app/features/routes/presentation/pages/route_details_page.dart';
import 'package:climbing_app/features/routes/presentation/pages/route_images_page.dart';
import 'package:climbing_app/features/update_route/presentation/pages/update_route_page.dart';
export 'app_router.gr.dart';

export 'routes_links.dart';

@AutoRouterConfig(replaceInRouteName: 'Page,Route')
class AppRouter extends RootStackRouter {
  AuthGuard authGuard;

  AppRouter({required this.authGuard});

  @override
  RouteType get defaultRouteType => const RouteType.adaptive();

  @override
  List<AutoRoute> get routes => [
    AutoRoute(
      page: restorablePage(
        AddAscentRoute.page,
        loadRoute,
        (route) => AddAscentPage(route: route),
      ),
      guards: [authGuard],
    ),
    AutoRoute(page: AddCompetitionRoute.page, guards: [authGuard]),
    AutoRoute(
      page: AddRouteRootRoute.page,
      guards: [authGuard],
      children: [
        AutoRoute(page: AddRouteBasicsStepRoute.page, initial: true),
        AutoRoute(page: AddRouteCategoryStepRoute.page),
        AutoRoute(page: AddRouteImagesStepRoute.page),
      ],
    ),
    AutoRoute(page: ActivityFeedRoute.page),
    AutoRoute(page: ExpiringAscentsRoute.page, guards: [authGuard]),
    AutoRoute(page: MyCompetitionsRoute.page, guards: [authGuard]),
    AutoRoute(page: MyRoutesRoute.page, guards: [authGuard]),
    AutoRoute(page: ProfileRoute.page, guards: [authGuard]),
    AutoRoute(page: RegisterRoute.page),
    AutoRoute(page: ForgotPasswordRoute.page),
    AutoRoute(path: '/password-reset/:token', page: ResetPasswordRoute.page),
    AutoRoute(
      initial: true,
      page: RootRoute.page,
      children: [
        AutoRoute(
          page: RatingRouterRoute.page,
          children: [
            AutoRoute(initial: true, page: RatingRoute.page),
            AutoRoute(
              page: restorablePage(
                UserRatingRoute.page,
                loadScore,
                (score) => UserRatingPage(score: score),
              ),
            ),
          ],
        ),
        AutoRoute(
          page: RoutesRouterRoute.page,
          initial: true,
          children: [AutoRoute(initial: true, page: RoutesRoute.page)],
        ),
      ],
    ),
    AutoRoute(
      path: '/routes/:id',
      page: restorablePage(
        RouteDetailsRoute.page,
        loadRoute,
        (route) => RouteDetailsPage(route: route),
      ),
    ),
    AutoRoute(
      page: restorablePage(
        UpdateRouteRoute.page,
        loadRoute,
        (route) => UpdateRoutePage(route),
      ),
    ),
    AutoRoute(
      path: '/routes/:id/images',
      page: restorablePage(
        RouteImagesRoute.page,
        loadRoute,
        (route) => RouteImagesPage(images: route.images),
      ),
    ),
    AutoRoute(page: SignInRoute.page),
    AutoRoute(page: AccountDeletionRoute.page),
  ];
}
