import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

PageInfo restorablePage<T extends Object>(
  PageInfo page,
  Future<T?> Function(String, Parameters) load,
  Widget Function(T) buildPage,
) => page.copyWith(
  builder: (data) {
    if (data.args != null) return page.builder(data);
    final query = data.queryParams;
    final id = data.pathParams.get('id') ?? query.get('id');
    return _RestoredPage<T>(
      key: ValueKey((id, query)),
      load: id is String && id.isNotEmpty ? () => load(id, query) : null,
      buildPage: buildPage,
    );
  },
);

class _RestoredPage<T extends Object> extends StatefulWidget {
  final Future<T?> Function()? load;
  final Widget Function(T) buildPage;

  const _RestoredPage({super.key, required this.load, required this.buildPage});

  @override
  State<_RestoredPage<T>> createState() => _RestoredPageState<T>();
}

class _RestoredPageState<T extends Object> extends State<_RestoredPage<T>> {
  late Future<T?>? result = widget.load?.call();

  @override
  Widget build(BuildContext context) => FutureBuilder<T?>(
    future: result,
    builder: (context, snapshot) {
      final value = snapshot.data;
      if (value != null) return widget.buildPage(value);
      return Scaffold(
        body: Center(
          child: snapshot.connectionState == ConnectionState.waiting
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      snapshot.hasError
                          ? 'Не удалось загрузить данные'
                          : 'Страница не найдена',
                    ),
                    if (snapshot.hasError)
                      TextButton(
                        onPressed: () =>
                            setState(() => result = widget.load?.call()),
                        child: const Text('Повторить'),
                      ),
                    TextButton(
                      onPressed: () => context.router.root.replacePath('/'),
                      child: const Text('На главную'),
                    ),
                  ],
                ),
        ),
      );
    },
  );
}
