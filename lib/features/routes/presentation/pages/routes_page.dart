import 'package:auto_route/auto_route.dart';
import 'package:climbing_app/arch/custom_toast/custom_toast.dart';
import 'package:climbing_app/core/util/failure_to_text.dart';
import 'package:climbing_app/core/widgets/custom_progress_indicator.dart';
import 'package:climbing_app/core/widgets/custom_sliver_app_bar.dart';
import 'package:climbing_app/features/routes/domain/entities/category.dart';
import 'package:climbing_app/features/routes/presentation/bloc/routes_bloc.dart';
import 'package:climbing_app/features/routes/presentation/widgets/failure_widget.dart';
import 'package:climbing_app/features/routes/presentation/widgets/routes_list.dart';
import 'package:flutter/material.dart' hide Route;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:single_result_bloc/single_result_bloc.dart';

@RoutePage()
class RoutesPage extends StatefulWidget {
  const RoutesPage({super.key});

  @override
  State<RoutesPage> createState() => _RoutesPageState();
}

class _RoutesPageState extends State<RoutesPage> {
  static final fullRange = RangeValues(
    0,
    Category.values.last.index.toDouble(),
  );
  RangeValues range = fullRange;

  Future<void> selectCategories() async {
    var draft = range;
    final selected = await showDialog<RangeValues>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, updateDialog) {
          final from = Category.values[draft.start.round()].name;
          final to = Category.values[draft.end.round()].name;
          return AlertDialog(
            title: const Text('Фильтр по категориям'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(from == to ? from : '$from – $to'),
                RangeSlider(
                  values: draft,
                  max: fullRange.end,
                  divisions: Category.values.length - 1,
                  labels: RangeLabels(from, to),
                  semanticFormatterCallback: (value) =>
                      Category.values[value.round()].name,
                  onChanged: (value) => updateDialog(() => draft = value),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, fullRange),
                child: const Text('Сбросить'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, draft),
                child: const Text('Применить'),
              ),
            ],
          );
        },
      ),
    );
    if (mounted && selected != null) setState(() => range = selected);
  }

  void loadRoutes(BuildContext context) => BlocProvider.of<RoutesBloc>(
    context,
  ).add(const RoutesBlocEvent.loadRoutes());

  @override
  Widget build(BuildContext context) {
    return SingleResultBlocBuilder<
      RoutesBloc,
      RoutesBlocState,
      RoutesBlocSingleResult
    >(
      onSingleResult: (context, result) => handleSingleResult(context, result),
      builder: (context, state) => Center(
        child: switch (state) {
          RoutesBlocStateConnectionFailure() => FailureWidget(
            title: 'Нет подключения к интернету',
            body: 'Проверьте настройки интернета и попробуйте еще раз',
            onRetry: () => loadRoutes(context),
          ),
          RoutesBlocStateLoaded(:final routes) => RoutesList(
            routes: routes
                .where(
                  (route) =>
                      route.category.index >= range.start &&
                      route.category.index <= range.end,
                )
                .toList(),
            placeholderText: range == fullRange
                ? 'Нет трасс'
                : 'Нет трасс выбранных категорий',
            headerSliver: CustomSliverAppBar(
              text: 'Трассы',
              actions: [
                IconButton(
                  tooltip: 'Фильтр по категориям',
                  onPressed: selectCategories,
                  icon: const Icon(Icons.filter_list),
                  color: range == fullRange
                      ? null
                      : Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
            bodyWrapper: (child) => RefreshIndicator(
              onRefresh: () async => loadRoutes(context),
              child: child,
            ),
          ),
          RoutesBlocStateLoading() => const CustomProgressIndicator(),
          RoutesBlocStateServerFailure(:final serverFailure) => FailureWidget(
            title:
                'Упс! Сервер вернул неожиданный код ответа: ${serverFailure.statusCode}',
            onRetry: () => loadRoutes(context),
          ),
          RoutesBlocStateUnknownFailure() => FailureWidget(
            title: 'Упс! Произошла неожиданная ошибка!',
            body: 'Пожалуйста, свяжитесь с разработчиком',
            onRetry: () => loadRoutes(context),
          ),
        },
      ),
    );
  }

  void handleSingleResult(BuildContext context, RoutesBlocSingleResult result) {
    final customToast = CustomToast(context);
    final text = result is RoutesBlocSingleResultFailure
        ? failureToText(result.failure)
        : null;

    if (text != null) {
      customToast.showTextFailureToast(text);
    }
  }
}
