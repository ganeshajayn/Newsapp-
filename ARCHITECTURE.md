# News App - Clean Architecture Overview

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                     Presentation Layer                       │
│  ┌────────────┐  ┌────────────┐  ┌─────────────────────┐   │
│  │  Screens   │  │  Widgets   │  │  Providers (State)  │   │
│  └────────────┘  └────────────┘  └─────────────────────┘   │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ↓
┌─────────────────────────────────────────────────────────────┐
│                      Domain Layer                            │
│  ┌────────────┐  ┌──────────────┐  ┌──────────────────┐    │
│  │  Entities  │  │  Use Cases   │  │   Repositories   │    │
│  │            │  │              │  │   (Interface)    │    │
│  └────────────┘  └──────────────┘  └──────────────────┘    │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ↓
┌─────────────────────────────────────────────────────────────┐
│                       Data Layer                             │
│  ┌────────────┐  ┌──────────────┐  ┌──────────────────┐    │
│  │   Models   │  │ Data Sources │  │   Repositories   │    │
│  │            │  │  (Remote)    │  │ (Implementation) │    │
│  └────────────┘  └──────────────┘  └──────────────────┘    │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ↓
                  ┌─────────────┐
                  │   NewsAPI   │
                  └─────────────┘
```

## Data Flow

### Getting News Articles

1. **User Action** → User opens app or scrolls down
2. **Presentation** → NewsProvider calls GetTopHeadlines use case
3. **Domain** → Use case validates and forwards request to repository
4. **Data** → Repository calls remote data source
5. **Network** → Data source makes HTTP request to NewsAPI
6. **Response** → Data flows back through layers:
   - JSON → ArticleModel (Data)
   - ArticleModel → Article Entity (Domain)
   - Article → UI State (Presentation)
7. **UI Update** → Provider notifies listeners, UI rebuilds

## Layer Responsibilities

### Presentation Layer
**Location**: `lib/presentation/`

**Responsibilities**:
- Display UI
- Handle user interactions
- Manage UI state with Provider
- Navigate between screens

**Components**:
- **Screens**: NewsFeedScreen, ArticleDetailScreen
- **Widgets**: ArticleCard, LoadingShimmer
- **Providers**: NewsProvider (manages state)

**Dependencies**: 
- Domain layer (uses entities and use cases)
- Flutter/Material packages

---

### Domain Layer
**Location**: `lib/domain/`

**Responsibilities**:
- Define business entities
- Implement business rules
- Declare repository contracts
- Contain use cases (business logic)

**Components**:
- **Entities**: Article (plain Dart classes)
- **Use Cases**: GetTopHeadlines
- **Repository Interfaces**: NewsRepository

**Dependencies**: 
- None (pure Dart, no framework dependencies)
- Only Dartz for functional programming

---

### Data Layer
**Location**: `lib/data/`

**Responsibilities**:
- Implement repository interfaces
- Handle data sources (API, Cache)
- Transform models to entities
- Handle errors and exceptions

**Components**:
- **Models**: ArticleModel, NewsResponseModel (with JSON serialization)
- **Data Sources**: NewsRemoteDataSource
- **Repository Implementation**: NewsRepositoryImpl

**Dependencies**: 
- Domain layer (implements interfaces)
- HTTP package for networking
- JSON serialization packages

---

### Core Layer
**Location**: `lib/core/`

**Responsibilities**:
- Provide shared utilities
- Define base classes
- Handle errors uniformly
- Store constants

**Components**:
- **Error**: Failures, Exceptions
- **Network**: API constants
- **UseCase**: Base use case class
- **Utils**: Date formatter, helpers

## Dependency Injection

**File**: `lib/injection_container.dart`

**Setup using GetIt**:

```dart
// Providers (Factory - new instance each time)
sl.registerFactory(() => NewsProvider(...))

// Use Cases (Lazy Singleton - created when first used)
sl.registerLazySingleton(() => GetTopHeadlines(...))

// Repositories (Lazy Singleton)
sl.registerLazySingleton<NewsRepository>(() => NewsRepositoryImpl(...))

// Data Sources (Lazy Singleton)
sl.registerLazySingleton<NewsRemoteDataSource>(() => NewsRemoteDataSourceImpl(...))

// External Dependencies (Lazy Singleton)
sl.registerLazySingleton(() => http.Client())
```

## State Management with Provider

### NewsProvider States

```dart
enum NewsStatus {
  initial,      // App just started
  loading,      // Loading first page
  loadingMore,  // Loading more articles
  success,      // Data loaded successfully
  error         // Error occurred
}
```

### State Flow

1. **Initial State**: `NewsStatus.initial`
2. **User Opens App**: Load first page → `NewsStatus.loading`
3. **Data Loaded**: Articles displayed → `NewsStatus.success`
4. **User Scrolls**: Load more → `NewsStatus.loadingMore`
5. **Error Occurs**: Show error → `NewsStatus.error`
6. **User Refreshes**: Clear and reload → `NewsStatus.loading`

## Error Handling Strategy

### Error Types

1. **ServerException** → **ServerFailure**
   - API returns error response
   - Invalid API key
   - Rate limit exceeded

2. **NetworkException** → **NetworkFailure**
   - No internet connection
   - Request timeout
   - DNS resolution failed

3. **CacheException** → **CacheFailure**
   - Local storage errors

### Error Flow

```
Data Source → Exception → Repository → Failure → Use Case → Provider → UI
```

### User Experience

- **Loading State**: Show shimmer loading animation
- **Error State**: Display error message with retry button
- **Empty State**: Show "No articles found" message
- **Network Error**: Suggest checking internet connection

## Features Implementation

### 1. Infinite Scrolling

**How it works**:
- ScrollController listens to scroll position
- When user reaches 200px from bottom
- Provider checks if more data available
- Loads next page automatically

**Code Location**: `presentation/screens/news_feed_screen.dart`

```dart
_scrollController.addListener(() {
  if (position >= maxExtent - 200) {
    provider.loadNews(); // Load next page
  }
});
```

### 2. Pull to Refresh

**Implementation**: RefreshIndicator widget
**Behavior**: 
- User pulls down on list
- Clears existing articles
- Resets to page 1
- Fetches fresh data

### 3. Search Functionality

**Features**:
- Toggle search bar in app bar
- Real-time API search
- Clear search to return to headlines
- Resets pagination on new search

**State Management**:
- Stores search query in provider
- Clears articles when query changes
- Passes query to API call

### 4. Hero Animations

**Implementation**:
- Wraps article images in Hero widget
- Uses unique tag: `article-image-${article.url}`
- Smooth transition from list to detail
- Automatically animated by Flutter

## API Integration

### NewsAPI Configuration

**Endpoint**: `GET https://newsapi.org/v2/top-headlines`

**Query Parameters**:
- `country`: us (default)
- `apiKey`: Your API key
- `page`: Page number (1, 2, 3...)
- `pageSize`: 20 articles per page
- `q`: Search query (optional)

**Response Structure**:
```json
{
  "status": "ok",
  "totalResults": 38,
  "articles": [
    {
      "author": "Author Name",
      "title": "Article Title",
      "description": "Article description",
      "url": "https://...",
      "urlToImage": "https://...",
      "publishedAt": "2025-10-14T12:00:00Z",
      "content": "Article content..."
    }
  ]
}
```

## Best Practices Applied

1. **Separation of Concerns**: Each layer has distinct responsibilities
2. **Dependency Inversion**: High-level modules don't depend on low-level ones
3. **Single Responsibility**: Each class has one reason to change
4. **Open/Closed Principle**: Open for extension, closed for modification
5. **Interface Segregation**: Small, focused interfaces
6. **Testability**: Easy to unit test each layer independently

## Testing Strategy

### Unit Tests
- Test use cases with mock repositories
- Test providers with mock use cases
- Test repository with mock data sources

### Widget Tests
- Test individual widgets
- Test screen layouts
- Test user interactions

### Integration Tests
- Test complete user flows
- Test API integration
- Test navigation

## Performance Considerations

1. **Image Caching**: CachedNetworkImage reduces bandwidth
2. **Lazy Loading**: Load data only when needed
3. **State Management**: Efficient rebuilds with Provider
4. **Pagination**: Load 20 articles at a time
5. **Async Operations**: Non-blocking UI

## Future Architecture Improvements

1. **Local Caching**: Add local data source with sqflite
2. **Offline Mode**: Implement cache-first strategy
3. **Unit Tests**: Add comprehensive test coverage
4. **CI/CD**: Automated testing and deployment
5. **Analytics**: Track user behavior
6. **Crash Reporting**: Implement error tracking

---

**Last Updated**: October 14, 2025
