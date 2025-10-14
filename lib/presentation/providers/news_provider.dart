import 'package:flutter/material.dart';
import '../../domain/entities/article.dart';
import '../../domain/usecases/get_top_headlines.dart';

enum NewsStatus { initial, loading, loadingMore, success, error }

class NewsProvider with ChangeNotifier {
  final GetTopHeadlines getTopHeadlines;

  NewsProvider({required this.getTopHeadlines});

  List<Article> _articles = [];
  NewsStatus _status = NewsStatus.initial;
  String _errorMessage = '';
  int _currentPage = 1;
  bool _hasMore = true;
  String _searchQuery = '';

  List<Article> get articles => _articles;
  NewsStatus get status => _status;
  String get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  String get searchQuery => _searchQuery;

  void setSearchQuery(String query) {
    if (_searchQuery != query) {
      _searchQuery = query;
      _articles = [];
      _currentPage = 1;
      _hasMore = true;
      loadNews();
    }
  }

  Future<void> loadNews({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _articles = [];
      _hasMore = true;
      _status = NewsStatus.loading;
    } else if (_status == NewsStatus.loading ||
        _status == NewsStatus.loadingMore) {
      return;
    } else {
      _status = _currentPage == 1 ? NewsStatus.loading : NewsStatus.loadingMore;
    }

    notifyListeners();

    final result = await getTopHeadlines(
      GetTopHeadlinesParams(
        page: _currentPage,
        query: _searchQuery.isEmpty ? null : _searchQuery,
      ),
    );

    result.fold(
      (failure) {
        _status = NewsStatus.error;
        _errorMessage = failure.message;
        notifyListeners();
      },
      (newArticles) {
        if (newArticles.isEmpty) {
          _hasMore = false;
        } else {
          _articles.addAll(newArticles);
          _currentPage++;
        }
        _status = NewsStatus.success;
        notifyListeners();
      },
    );
  }

  void clearSearch() {
    _searchQuery = '';
    _articles = [];
    _currentPage = 1;
    _hasMore = true;
    loadNews();
  }
}
