import 'package:araee/bloc/SecurityBloc.dart';
import 'package:araee/bloc/VersionBloc.dart';
import 'package:flutter/widgets.dart';

class AppBlocProvider extends InheritedWidget {
  final SecurityBloc securityBloc = SecurityBloc();
  final VersionBloc versionBloc = VersionBloc();

  AppBlocProvider({super.key, required super.child});

  @override
  bool updateShouldNotify(InheritedWidget oldWidget) => true;

  static SecurityBloc securityBlocOf(BuildContext context) =>
      (context.dependOnInheritedWidgetOfExactType<AppBlocProvider>())!
          .securityBloc;

  static VersionBloc versionBlocOf(BuildContext context) =>
      (context.dependOnInheritedWidgetOfExactType<AppBlocProvider>())!
          .versionBloc;
}
