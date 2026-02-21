import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/constants/app_colors.dart';
import 'core/network/api_client.dart';
import 'data/datasources/stocks_remote_data_source.dart';
import 'data/repositories/stock_repository_impl.dart';
import 'domain/usecases/get_stocks.dart';
import 'presentation/bloc/stocks_bloc.dart';
import 'presentation/pages/stocks_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StockApp());
}

class StockApp extends StatelessWidget {
  const StockApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiClient = ApiClient();
    final remoteDataSource = StocksRemoteDataSource(apiClient);
    final repository = StockRepositoryImpl(remoteDataSource);
    final getStocks = GetStocks(repository);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: repository),
        RepositoryProvider.value(value: getStocks),
      ],
      child: BlocProvider(
        create: (_) => StocksBloc(getStocks),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Stock Investments',
          theme: ThemeData(
            scaffoldBackgroundColor: AppColors.background,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.textPrimary,
            ),
            useMaterial3: true,
          ),
          home: const StocksPage(),
        ),
      ),
    );
  }
}
