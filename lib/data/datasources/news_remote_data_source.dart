import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/error/exceptions.dart';
import '../../core/network/api_constants.dart';
import '../models/news_response_model.dart';

abstract class NewsRemoteDataSource {
  Future<NewsResponseModel> getTopHeadlines({required int page, String? query});
}

class NewsRemoteDataSourceImpl implements NewsRemoteDataSource {
  final http.Client client;

  NewsRemoteDataSourceImpl({required this.client});

  @override
  Future<NewsResponseModel> getTopHeadlines({
    required int page,
    String? query,
  }) async {
    try {
      final bool useEverything =
          ApiConstants.defaultCountry == 'in' ||
          (query != null && query.isNotEmpty);

      final Map<String, String> queryParameters = {
        'apiKey': ApiConstants.apiKey,
        'page': page.toString(),
        'pageSize': ApiConstants.pageSize.toString(),
      };

      if (useEverything) {
        queryParameters['language'] = 'en';
        if (query == null || query.isEmpty) {
          queryParameters['domains'] =
              'timesofindia.indiatimes.com,hindustantimes.com,ndtv.com,indianexpress.com,thehindu.com';
        } else {
          queryParameters['q'] = query;
        }
        queryParameters['sortBy'] = 'publishedAt';
      } else {
        queryParameters['country'] = ApiConstants.defaultCountry;
        if (query != null && query.isNotEmpty) {
          queryParameters['q'] = query;
        }
      }

      final endpoint = useEverything
          ? ApiConstants.everything
          : ApiConstants.topHeadlines;
      final uri = Uri.parse(
        ApiConstants.baseUrl + endpoint,
      ).replace(queryParameters: queryParameters);

      final response = await client.get(uri);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return NewsResponseModel.fromJson(jsonData);
      } else {
        final errorData = json.decode(response.body);
        throw ServerException(errorData['message'] ?? 'Failed to load news');
      }
    } catch (e) {
      if (e is ServerException) {
        rethrow;
      }
      throw NetworkException('Network error occurred: ${e.toString()}');
    }
  }
}
