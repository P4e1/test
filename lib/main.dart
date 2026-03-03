// Пример правильной инициализации в main.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

// Импорты
import 'core/api/api_client.dart';
import 'data/api/car_wash_api_service.dart';
import 'providers/user_provider.dart'; 
import 'providers/cars_provider.dart';
import 'providers/car_wash_provider.dart';
import 'theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/main/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  
  runApp(const LuxAutoApp());
}

class LuxAutoApp extends StatelessWidget {
  const LuxAutoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => CarsProvider()),
        
        // ✅ ПРАВИЛЬНАЯ ИНИЦИАЛИЗАЦИЯ CarWashProvider
        ChangeNotifierProvider(
          create: (_) {
            final carWashService = CarWashApiService(ApiClient.dio);
            return CarWashProvider(carWashService);
          },
        ),
      ],
      child: MaterialApp(
        title: 'Lux Auto App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('ru', 'RU'),
          Locale('en', 'US'),
        ],
        locale: const Locale('ru', 'RU'),
        
        initialRoute: '/auth',
        
        routes: {
          '/auth': (context) => const AuthScreen(),
          '/home': (context) => const MainScreen(),
        },
      ),
    );
  }
}
