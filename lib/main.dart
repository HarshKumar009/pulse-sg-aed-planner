import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'injection_container.dart' as di;
import 'presentation/bloc/aed_bloc.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/widgets/safety_banner_widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize GetIt Service Locator
  await di.initServiceLocator();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AEDBloc>(
          create: (_) => di.sl<AEDBloc>(),
        ),
      ],
      child: MaterialApp(
        title: 'PulseSG - AED Planner',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        builder: (context, child) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            body: Column(
              children: [
                const SafetyBannerWidget(),
                Expanded(child: child ?? const SizedBox.shrink()),
              ],
            ),
          );
        },
        home: const HomeScreen(),
      ),
    );
  }
}