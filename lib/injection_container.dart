import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'data/datasources/news_remote_data_source.dart';
import 'data/repositories/news_repository_impl.dart';
import 'domain/repositories/news_repository.dart';
import 'domain/usecases/get_top_headlines.dart';
import 'presentation/providers/news_provider.dart';

final sl = GetIt.instance;

Future<void> init() async {
  sl.registerFactory(() => NewsProvider(getTopHeadlines: sl()));

  sl.registerLazySingleton(() => GetTopHeadlines(sl()));

  sl.registerLazySingleton<NewsRepository>(
    () => NewsRepositoryImpl(remoteDataSource: sl()),
  );

  sl.registerLazySingleton<NewsRemoteDataSource>(
    () => NewsRemoteDataSourceImpl(client: sl()),
  );

  sl.registerLazySingleton(() => http.Client());
}
