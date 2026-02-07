# WeatherAppDemo

A feature-rich iOS weather application built with **SwiftUI**, inspired by Apple's native Weather app. Features real-time weather data, animated weather backgrounds, city management, and home screen widgets.

## Screenshots

<p align="center">
  <img src="Screenshots/IMG_2817.PNG" width="230" alt="Rain Animation">
  <img src="Screenshots/IMG_2820.PNG" width="230" alt="Sunny Weather">
  <img src="Screenshots/IMG_2821.PNG" width="230" alt="Weather Details">
</p>

<p align="center">
  <img src="Screenshots/IMG_2818.PNG" width="230" alt="City List">
  <img src="Screenshots/IMG_2819.PNG" width="230" alt="City Search">
  <img src="Screenshots/IMG_2816.PNG" width="230" alt="Location Permission">
</p>

<p align="center">
  <img src="Screenshots/IMG_2815.PNG" width="300" alt="Home Screen Widgets">
</p>

## Features

- **Real-time Weather Data** - Current conditions, hourly and 7-day forecasts via WeatherAPI.com
- **Animated Backgrounds** - Dynamic weather animations matching current conditions:
  - Rain (light, moderate, heavy) with realistic raindrop physics
  - Snow with wobble and drift effects
  - Thunderstorm with lightning bolt generation and screen flash
  - Clouds (few, scattered, overcast) with horizontal drift
  - Sunny with rotating rays and pulse effects
  - Mist/Fog with layered parallax movement
  - Starry night with twinkling stars and moon
- **Location-based Weather** - Automatic weather for current location via CoreLocation
- **City Search & Management** - Search and add cities worldwide, swipe between them
- **iOS Weather-style UI** - Glass morphism cards, temperature gradient bars, weather detail grid
- **Home Screen Widgets** - Small and medium WidgetKit widgets with live weather data
- **Dark Mode** - Full dark mode support throughout the app

## Architecture

The project follows **Clean Architecture** with **MVVM** pattern:

```
WeatherAppDemo/
├── App/
│   └── DI/
│       └── DIContainer.swift              # Swinject dependency injection
├── Domain/
│   ├── Entities/
│   │   ├── WeatherEntity.swift            # Weather data models
│   │   ├── ForecastEntity.swift           # Forecast & hourly models
│   │   └── CityEntity.swift              # City & search models
│   ├── Repositories/
│   │   ├── WeatherRepositoryProtocol.swift
│   │   └── CityRepositoryProtocol.swift
│   └── UseCases/
│       ├── GetCurrentWeatherUseCase.swift
│       ├── GetForecastUseCase.swift
│       └── SearchCityUseCase.swift
├── Data/
│   ├── Network/
│   │   ├── APIEndpoint.swift              # URL builder
│   │   ├── WeatherAPIService.swift        # Combine-based networking
│   │   └── DTOs/
│   │       └── WeatherResponseDTO.swift   # API response models + mappers
│   ├── Repositories/
│   │   ├── WeatherRepositoryImpl.swift
│   │   └── CityRepositoryImpl.swift
│   └── Local/
│       └── CityStorageService.swift       # UserDefaults + App Groups
├── Presentation/
│   ├── Weather/
│   │   ├── WeatherViewModel.swift         # Main weather MVVM
│   │   └── WeatherView.swift             # Paged weather display
│   ├── CityList/
│   │   ├── CityListViewModel.swift
│   │   └── CityListView.swift            # City management
│   ├── Search/
│   │   ├── SearchViewModel.swift          # Debounced search
│   │   └── SearchView.swift
│   └── CustomViews/
│       ├── Animations/
│       │   ├── WeatherAnimationView.swift # Animation orchestrator
│       │   ├── RainAnimationView.swift    # Canvas-based rain
│       │   ├── SnowAnimationView.swift    # Snowflake physics
│       │   ├── ThunderstormAnimationView.swift # Lightning + flash
│       │   ├── CloudAnimationView.swift   # Drifting clouds
│       │   ├── SunnyAnimationView.swift   # Sun rays + glow
│       │   ├── MistAnimationView.swift    # Fog layers
│       │   └── StarryNightView.swift      # Stars + moon
│       ├── HourlyForecastRow.swift        # Horizontal hourly scroll
│       ├── DailyForecastRow.swift         # Daily forecast + temp bars
│       └── WeatherInfoCard.swift          # UV, wind, humidity cards
├── Services/
│   ├── LocationManager.swift              # CoreLocation wrapper
│   └── WidgetDataService.swift            # Widget data bridge
└── Shared/
    ├── WeatherConditionMapper.swift       # Condition code -> type + colors
    └── Extensions.swift                   # View, Color, Date extensions

WeatherWidgetExtension/
└── WeatherWidget.swift                    # WidgetKit (small + medium)
```

## Tech Stack

| Technology | Usage |
|---|---|
| **SwiftUI** | Declarative UI framework |
| **Combine** | Reactive data streams, API calls, debounced search |
| **Swinject** | Dependency injection container |
| **CoreLocation** | User location tracking |
| **WidgetKit** | Home screen widgets |
| **Canvas API** | High-performance weather animations (rain, snow, stars) |
| **App Groups** | Data sharing between app and widget |
| **os.log** | Structured logging for debugging |

## Technical Highlights

### Clean Architecture Layers

- **Domain Layer** - Pure Swift entities, repository protocols, and use cases with zero framework dependencies
- **Data Layer** - Combine-based `WeatherAPIService` with proper DTO-to-Entity mapping, `CityStorageService` with App Groups for widget sharing
- **Presentation Layer** - MVVM with `@Published` properties driving SwiftUI views reactively

### Weather Animations (Canvas API)

All weather animations use SwiftUI's `Canvas` API for 60fps GPU-accelerated rendering:

- **Rain**: Each raindrop has individual speed, length, thickness, and opacity. Drops fall with slight wind angle and respawn at top when leaving screen
- **Snow**: Snowflakes use sinusoidal wobble motion (`sin(time * wobbleSpeed + phase)`) for realistic drift
- **Lightning**: Procedurally generated bolt paths with random segments, branch bolts, and a multi-stage flash sequence (bright → dim → bright → fade)
- **Clouds**: Overlapping circles composited to form cloud shapes, drifting horizontally with independent speeds

### Combine Integration

- `WeatherAPIService.fetch<T>()` returns `AnyPublisher<T, Error>` — generic Combine-based network layer
- `SearchViewModel` uses `.debounce(for: .milliseconds(400))` + `.removeDuplicates()` to throttle API calls
- `WeatherViewModel` subscribes to `LocationManager.$currentLocation` with `.compactMap { $0 }.first()` for one-shot location capture

### Swinject DI

All dependencies are registered in `DIContainer`:
```swift
container.register(WeatherRepositoryProtocol.self) { resolver in
    WeatherRepositoryImpl(
        apiService: resolver.resolve(WeatherAPIServiceProtocol.self)!
    )
}.inObjectScope(.container)
```

ViewModels are resolved with full dependency trees:
```swift
@StateObject private var viewModel = DIContainer.shared.resolve(WeatherViewModel.self)
```

## Requirements

- **Xcode** 16.4+
- **iOS** 18.5+
- **Swift** 5.0
- **WeatherAPI.com** API key (free tier available)

## Setup & Run

### 1. Clone the repository

```bash
git clone https://github.com/YOUR_USERNAME/WeatherAppDemo.git
cd WeatherAppDemo
```

### 2. Get an API key

1. Go to [weatherapi.com](https://www.weatherapi.com/signup.aspx)
2. Sign up for a free account
3. Copy your API key from the dashboard

### 3. Add your API key

Open `WeatherAppDemo/Data/Network/APIEndpoint.swift` and replace the placeholder:

```swift
static let apiKey = "YOUR_API_KEY_HERE"  // <-- paste your key here
```

### 4. Open in Xcode

```bash
open WeatherAppDemo.xcodeproj
```

Xcode will automatically resolve the Swinject SPM dependency.

### 5. Configure signing

1. Select the **WeatherAppDemo** target
2. Go to **Signing & Capabilities**
3. Change the **Team** to your Apple Developer account
4. Change the **Bundle Identifier** to something unique (e.g., `com.yourname.WeatherAppDemo`)
5. Repeat for the **WeatherWidgetExtension** target

### 6. Run

- Select an iPhone simulator (iPhone 16 Pro recommended)
- Press `Cmd + R` to build and run
- For location testing: **Simulator menu > Features > Location > Apple** (or custom coordinates)

## API Reference

This app uses [WeatherAPI.com](https://www.weatherapi.com/) with the following endpoints:

| Endpoint | Description |
|---|---|
| `GET /v1/current.json` | Current weather conditions |
| `GET /v1/forecast.json` | Hourly and daily forecast (up to 7 days) |
| `GET /v1/search.json` | City search / autocomplete |

## License

This project is for educational and demonstration purposes.
