# WeatherWise

WeatherWise is a native iOS application built with SwiftUI that combines weather forecasting with activity suitability analysis.

The application allows users to search for a destination and explore its upcoming seven-day weather conditions. Based on the forecast, it evaluates the suitability of different outdoor and indoor activities, helping users make more informed decisions when planning their time.

## Overview

The application integrates weather and marine forecast data to provide a consolidated view of daily conditions and activity recommendations.

### Key Features

- **Location Search:** Search for cities and retrieve geographical coordinates using the Open-Meteo Geocoding API.
- **Seven-Day Forecast:** Display daily maximum and minimum temperatures, precipitation, precipitation probability, snowfall, wind speed, cloud cover and weather conditions.
- **Marine Conditions:** Retrieve wave height, wave period and swell information where marine forecast data is available.
- **Activity Suitability:** Evaluate weather conditions against four activities:
  - Skiing
  - Surfing
  - Outdoor sightseeing
  - Indoor sightseeing
- **Daily Recommendations:** Identify the most suitable activity for each forecast day, supported by suitability scores and explanatory information.
- **Adaptive Interface:** Support system Light and Dark appearances.

## Technical Implementation

| Area | Implementation |
|---|---|
| Language | Swift |
| UI Framework | SwiftUI |
| Architecture | MVVM |
| Networking | URLSession |
| Concurrency | Swift async/await |
| Data Parsing | Codable |
| Testing | XCTest |

### Architecture

The project follows the Model-View-ViewModel pattern, with networking and business logic separated from the presentation layer.

**Models**

Define the application's core data structures, including city information, weather responses, marine responses and daily forecast data.

**Views**

Implement the search interface, forecast presentation and activity summaries using SwiftUI.

**ViewModels**

Manage application state, coordinate service operations and expose data to the views.

**Services**

Handle API requests, response decoding and communication with the external data sources.

**Suitability Engine**

Evaluates daily forecast conditions and calculates suitability scores for the supported activities.

This separation keeps the application components independently testable and easier to maintain.

## Data Sources

The application uses the Open-Meteo APIs:

- [Geocoding API](https://open-meteo.com/en/docs/geocoding-api) — Location search and coordinate retrieval.
- [Weather Forecast API](https://open-meteo.com/en/docs) — Daily weather forecast data.
- [Marine API](https://open-meteo.com/en/docs/marine-weather-api) — Wave and swell forecast data.

Weather and marine information are retrieved separately. Marine data is treated as optional so that unavailable marine forecasts do not prevent the weather forecast from being displayed.

## Testing

The project includes XCTest coverage for the activity suitability engine and ViewModel behaviour.

The current test suite contains 17 passing unit tests.

Testing covers:

- Activity suitability calculations and score boundaries.
- Handling of missing snowfall and marine data.
- City search results and empty responses.
- Search service failures.
- Forecast loading and data mapping.
- Weather service error handling.

Tests use mock services where appropriate to avoid relying on live API responses.

To execute the test suite:

1. Open `WeatherWise.xcodeproj` in Xcode.
2. Select the WeatherWise scheme.
3. Choose an available iOS Simulator.
4. Run the tests using `Command + U`.

## Project Setup

### Requirements

- macOS
- Xcode
- iOS Simulator

### Installation

Clone the repository:

```bash
git clone https://github.com/GuptaNisha-dev/WeatherWise.git
```

Navigate to the project directory:

```bash
cd WeatherWise
```

Open the Xcode project:

```bash
open WeatherWise.xcodeproj
```

Select the WeatherWise scheme and an available simulator, then run the application using `Command + R`.

## Repository

**GitHub:** https://github.com/GuptaNisha-dev/WeatherWise

---

Developed by **Nisha Gupta**
