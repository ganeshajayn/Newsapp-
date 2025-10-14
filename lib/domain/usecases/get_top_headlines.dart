import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/article.dart';
import '../repositories/news_repository.dart';

class GetTopHeadlines implements UseCase<List<Article>, GetTopHeadlinesParams> {
  final NewsRepository repository;

  GetTopHeadlines(this.repository);

  @override
  Future<Either<Failure, List<Article>>> call(
    GetTopHeadlinesParams params,
  ) async {
    return await repository.getTopHeadlines(
      page: params.page,
      query: params.query,
    );
  }
}

class GetTopHeadlinesParams {
  final int page;
  final String? query;

  GetTopHeadlinesParams({required this.page, this.query});
}
