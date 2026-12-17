//
//  WeatherViewModel.swift
//  Forecast
//
//  Created by Mansa Pratap Singh on 31/05/21.
//

import SwiftUI
import CoreLocation

@MainActor
final class WeatherViewModel: NSObject, ObservableObject {

    // MARK: - Published Properties

    @Published var isLoading = true
    @Published var showAlert = false
    @Published var appError: AppError?

    @Published var searchedCityName = ""

    @Published var weather: WeatherDataModel?

    // MARK: - Dependencies

    private let apiService = APIService.shared
    private let locationManager = CLLocationManager()

    // MARK: - Private Properties

    private var isLocationUpdating = false
    private var activeRequestID = UUID()

    // MARK: - API Configuration

    private let forecastDays = 7

    // MARK: - Initialization

    override init() {
        super.init()

        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
        locationManager.distanceFilter = 1000

        locationManager.requestWhenInUseAuthorization()
    }

    // MARK: - Location Permission

    private func requestLocationPermission() {

        switch locationManager.authorizationStatus {

        case .notDetermined:
            break

        case .authorizedWhenInUse, .authorizedAlways:
            requestLocation()

        case .denied:
            isLoading = false
            showAlert = true

        case .restricted:
            isLoading = false
            appError = AppError(
                errorString: "Location access is restricted."
            )

        @unknown default:
            isLoading = false
        }
    }

    // MARK: - Request Location

    private func requestLocation() {

        guard !isLocationUpdating else { return }

        isLoading = true
        isLocationUpdating = true

        locationManager.startUpdatingLocation()
    }

    // MARK: - Stop Location

    private func stopLocationUpdates() {

        locationManager.stopUpdatingLocation()
        isLocationUpdating = false
    }

    // MARK: - Current Weather

    func getWeather() {

        requestLocationPermission()
    }

    // MARK: - Search City

    func fetchWeatherByCityName() {

        let city = searchedCityName.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !city.isEmpty else {

            appError = AppError(
                errorString: "Please enter a city name."
            )
            return
        }

        fetchWeather(query: city)
    }

    // MARK: - Fetch Weather

    private func fetchWeather(query: String) {

        activeRequestID = UUID()
        let requestID = activeRequestID

        isLoading = true
        appError = nil

        var components = URLComponents(
            string: "https://api.weatherapi.com/v1/forecast.json"
        )

        components?.queryItems = [

            URLQueryItem(
                name: "key",
                value: API.key
            ),

            URLQueryItem(
                name: "q",
                value: query
            ),

            URLQueryItem(
                name: "days",
                value: String(forecastDays)
            ),

            URLQueryItem(
                name: "aqi",
                value: "no"
            ),

            URLQueryItem(
                name: "alerts",
                value: "no"
            )
        ]

        guard let urlString = components?.url?.absoluteString else {

            isLoading = false

            appError = AppError(
                errorString: "Unable to create weather URL."
            )

            return
        }

        apiService.getJSON(urlString: urlString) {
            [weak self] (result: Result<
                WeatherDataModel,
                APIService.APIError
            >) in

            Task { @MainActor in

                guard let self = self,
                      self.activeRequestID == requestID else {
                    return
                }

                switch result {

                case .success(let weatherData):

                    self.weather = weatherData
                    self.searchedCityName = ""
                    self.isLoading = false

                case .failure(let error):

                    self.isLoading = false

                    self.appError = AppError(
                        errorString: error.localizedDescription
                    )

                    print(
                        "Weather API Error: \(error.localizedDescription)"
                    )
                }
            }
        }
    }

    // MARK: - Retry Location

    func retryLocationRequest() {

        appError = nil
        showAlert = false

        requestLocationPermission()
    }

    // MARK: - Clear Error

    func clearError() {

        appError = nil
        showAlert = false
    }
}

// MARK: - CLLocationManagerDelegate

extension WeatherViewModel: CLLocationManagerDelegate {

    func locationManagerDidChangeAuthorization(
        _ manager: CLLocationManager
    ) {

        requestLocationPermission()
    }

    func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {

        guard let location = locations.last else { return }

        guard location.horizontalAccuracy >= 0,
              location.horizontalAccuracy <= 10000,
              abs(location.timestamp.timeIntervalSinceNow) < 60 else {
            return
        }

        stopLocationUpdates()

        let query = "\(location.coordinate.latitude),\(location.coordinate.longitude)"

        fetchWeather(query: query)
    }

    func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {

        if let locationError = error as? CLError,
           locationError.code == .locationUnknown {

            print("Waiting for a valid location...")
            return
        }

        stopLocationUpdates()

        isLoading = false

        appError = AppError(
            errorString: error.localizedDescription
        )

        print("Location Error: \(error.localizedDescription)")
    }
}
