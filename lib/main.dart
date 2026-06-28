import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'providers/quote_provider.dart';
import 'screens/home_screen.dart';
import 'utils/constants.dart';

void main() {
  // Ensure that Flutter widget binding and platform channels are initialized before database startup
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => QuoteProvider()),
      ],
      child: Consumer<QuoteProvider>(
        builder: (context, provider, _) {
          return MaterialApp(
            title: 'SparkQuote',
            debugShowCheckedModeBanner: false,
            themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            theme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.light,
              primaryColor: AppColors.primaryLight,
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primaryLight,
                brightness: Brightness.light,
                surface: AppColors.surfaceLight,
              ),
              scaffoldBackgroundColor: AppColors.backgroundLight,
              appBarTheme: const AppBarTheme(
                centerTitle: false,
                iconTheme: IconThemeData(color: AppColors.primaryLight),
              ),
              textTheme: GoogleFonts.outfitTextTheme(
                ThemeData.light().textTheme,
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              primaryColor: AppColors.primaryDark,
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primaryLight, // Consistent color scheme seeding
                brightness: Brightness.dark,
                surface: AppColors.surfaceDark,
              ),
              scaffoldBackgroundColor: AppColors.backgroundDark,
              appBarTheme: const AppBarTheme(
                centerTitle: false,
                iconTheme: IconThemeData(color: AppColors.primaryDark),
              ),
              textTheme: GoogleFonts.outfitTextTheme(
                ThemeData.dark().textTheme,
              ),
            ),
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
