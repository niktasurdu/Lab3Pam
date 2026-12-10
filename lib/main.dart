import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'data/repositories/health_repository.dart';
import 'logic/home/home_cubit.dart';
import 'presentation/screens/main_shell.dart';

void main() {
  runApp(const HealthApp(repository: AssetHealthRepository()));
}

class HealthApp extends StatelessWidget {
  const HealthApp({super.key, required this.repository});

  final HealthRepository repository;

  @override
  Widget build(BuildContext context) {
    // Repository-ul și Cubit-ul sunt furnizate deasupra MaterialApp,
    // deci sunt accesibile din toate rutele (Home, Favorites, Details).
    return RepositoryProvider<HealthRepository>.value(
      value: repository,
      child: BlocProvider(
        create: (context) =>
            HomeCubit(context.read<HealthRepository>())..loadData(),
        child: MaterialApp(
          title: 'Health App - Lab 3',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const MainShell(),
        ),
      ),
    );
  }
}
