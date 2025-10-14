import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/article.dart';

abstract class NewsRepository {
  Future<Either<Failure, List<Article>>> getTopHeadlines({
    required int page,
    String? query,
  });
}
