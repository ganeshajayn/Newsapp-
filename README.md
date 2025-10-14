# News App

A modern Flutter news application built with Clean Architecture and Provider state management. This app displays the latest news headlines from around the world using the NewsAPI.

## Features

### 🗞️ News Feed Screen
- **Latest Headlines**: Browse top news articles from various sources
- **Beautiful UI**: Each article displays:
  - Title
  - Description
  - Featured image
  - Author name
  - Published date (with smart formatting)
- **Infinite Scrolling**: Automatically loads more articles as you scroll
- **Pull to Refresh**: Swipe down to refresh the news feed
- **Loading States**: Elegant shimmer loading animations
- **Search Functionality**: Search for specific news topics or keywords
- **Error Handling**: Graceful error messages with retry options

### 📰 Article Detail Screen
- **Full Article View**: Read complete article content
- **Hero Animations**: Smooth image transitions from feed to detail
- **Rich Information**: 
  - Full article content
  - Author information
  - Detailed timestamp
  - Source URL
- **Responsive Design**: Optimized reading experience

### 🎨 UI/UX Features
- **Material Design 3**: Modern, clean interface
- **Smooth Animations**: Hero animations and transitions
- **Cached Images**: Fast image loading with caching
- **Responsive Layout**: Works on various screen sizes

## Architecture

### Clean Architecture

The project follows Clean Architecture principles with three main layers:

```
lib/
├── core/                      # Core utilities and base classes
│   ├── error/                # Error handling (failures, exceptions)
│   ├── network/              # API constants and network setup
│   ├── usecases/             # Base usecase class
│   └── utils/                # Utility classes (date formatter, etc.)
│
├── data/                      # Data layer
│   ├── datasources/          # Remote data sources (API calls)
│   ├── models/               # Data models with JSON serialization
│   └── repositories/         # Repository implementations
│
├── domain/                    # Domain layer (business logic)
│   ├── entities/             # Business entities
│   ├── repositories/         # Repository interfaces
│   └── usecases/             # Business use cases
│
├── presentation/              # Presentation layer
│   ├── providers/            # State management (Provider)
│   ├── screens/              # UI screens
│   └── widgets/              # Reusable widgets
│
└── injection_container.dart   # Dependency injection setup
```

### Key Design Patterns

1. **Repository Pattern**: Abstracts data sources
2. **Provider Pattern**: State management
3. **Dependency Injection**: Using GetIt for loose coupling
4. **Use Cases**: Single responsibility for business logic
5. **Either Pattern**: Functional error handling with Dartz

## Dependencies

### State Management
- `provider: ^6.1.1` - State management solution

### Networking
- `http: ^1.1.0` - HTTP client for API calls

### JSON Serialization
- `json_annotation: ^4.8.1` - JSON serialization annotations
- `json_serializable: ^6.7.1` - Code generation for JSON

### Dependency Injection
- `get_it: ^7.6.4` - Service locator for DI

### UI Components
- `cached_network_image: ^3.3.0` - Image caching
- `shimmer: ^3.0.0` - Loading animations

### Utilities
- `intl: ^0.19.0` - Internationalization and date formatting
- `equatable: ^2.0.5` - Value equality
- `dartz: ^0.10.1` - Functional programming utilities

## Setup & Installation

### Prerequisites
- Flutter SDK (^3.8.1)
- Dart SDK
- Android Studio / VS Code
- An Android or iOS device/emulator

### Installation Steps

1. **Clone the repository**
```bash
git clone <repository-url>
cd neewsapp
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Generate JSON serialization code**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. **Run the app**
```bash
flutter run
```

## API Configuration

The app uses [NewsAPI.org](https://newsapi.org/) for fetching news articles.

- **API Key**: Pre-configured in `lib/core/network/api_constants.dart`
- **Base URL**: `https://newsapi.org/v2`
- **Endpoint**: `/top-headlines`
- **Default Country**: US
- **Page Size**: 20 articles per page

### Free Tier Limitations
- 100 API requests per day
- Access to top headlines and search

## Usage Guide

### Browsing News
1. Launch the app to see the latest headlines
2. Scroll down to load more articles
3. Pull down to refresh the feed

### Searching for News
1. Tap the search icon in the app bar
2. Enter your search query
3. Press Enter to search
4. Tap the close icon to clear search

### Reading Articles
1. Tap on any article card
2. View the full article with details
3. Use the back button to return to the feed

## State Management

### NewsProvider

The `NewsProvider` manages the following states:

- **initial**: App just started
- **loading**: Loading first page
- **loadingMore**: Loading additional pages
- **success**: Data loaded successfully
- **error**: Error occurred

### Key Features

- **Pagination**: Automatic page management
- **Search**: Filter articles by keywords
- **Refresh**: Clear and reload data
- **Infinite Scroll**: Load more on scroll

## Error Handling

The app implements comprehensive error handling:

- **ServerFailure**: API errors
- **NetworkFailure**: Network connectivity issues
- **User-Friendly Messages**: Clear error descriptions
- **Retry Mechanism**: Easy retry on errors

## Performance Optimizations

1. **Image Caching**: Uses `cached_network_image` for efficient image loading
2. **Lazy Loading**: Articles loaded on demand
3. **State Preservation**: Maintains scroll position
4. **Efficient Rebuilds**: Provider optimizations

## Testing

The app is structured to support:
- Unit tests for use cases
- Widget tests for UI components
- Integration tests for complete flows

## Future Enhancements

- [ ] Save favorite articles
- [ ] Share articles
- [ ] Multiple news sources selection
- [ ] Category filtering
- [ ] Dark mode support
- [ ] Offline reading
- [ ] Push notifications for breaking news
- [ ] Multiple language support

## License

This project is open source and available under the MIT License.

## Credits

- **News API**: [NewsAPI.org](https://newsapi.org/)
- **Flutter**: [flutter.dev](https://flutter.dev/)

## Support

For issues, questions, or contributions, please open an issue on the repository.

---

**Built with ❤️ using Flutter**
