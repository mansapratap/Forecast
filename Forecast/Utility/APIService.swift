//
//  APIService.swift
//  Forecast
//
//  Created by Mansa Pratap Singh on 31/05/21.
//

import Foundation

struct APIService {

    static let shared = APIService()

    // MARK: - API Errors

    enum APIError: Error, LocalizedError {

        case invalidURL
        case networkError(String)
        case invalidResponse
        case httpError(Int, String)
        case emptyData
        case decodingError(String)

        var errorDescription: String? {

            switch self {

            case .invalidURL:
                return "Invalid API URL."

            case .networkError(let message):
                return "Network error: \(message)"

            case .invalidResponse:
                return "Invalid server response."

            case .httpError(let code, let message):
                return "WeatherAPI Error \(code): \(message)"

            case .emptyData:
                return "WeatherAPI returned empty data."

            case .decodingError(let message):
                return "JSON decoding failed: \(message)"
            }
        }
    }

    private struct ErrorResponse: Decodable {
        struct APIMessage: Decodable {
            let code: Int?
            let message: String?
        }

        let error: APIMessage?
    }

    // MARK: - Fetch JSON

    func getJSON<T: Decodable>(
        urlString: String,
        dateDecodingStrategy: JSONDecoder.DateDecodingStrategy = .secondsSince1970,
        keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy = .useDefaultKeys,
        completion: @escaping (Result<T, APIError>) -> Void
    ) {

        guard let url = URL(string: urlString) else {
            completion(.failure(.invalidURL))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 30
        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        URLSession.shared.dataTask(with: request) {
            data, response, error in

            if let error = error {
                completion(
                    .failure(.networkError(error.localizedDescription))
                )
                return
            }

            guard let response = response as? HTTPURLResponse else {
                completion(.failure(.invalidResponse))
                return
            }

            guard let data = data, !data.isEmpty else {
                completion(.failure(.emptyData))
                return
            }

            guard (200...299).contains(response.statusCode) else {

                let serverError = try? JSONDecoder().decode(
                    ErrorResponse.self,
                    from: data
                )

                let message = serverError?.error?.message
                    ?? HTTPURLResponse.localizedString(
                        forStatusCode: response.statusCode
                    )

                completion(
                    .failure(
                        .httpError(response.statusCode, message)
                    )
                )
                return
            }

            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = dateDecodingStrategy
            decoder.keyDecodingStrategy = keyDecodingStrategy

            do {

                let result = try decoder.decode(T.self, from: data)
                completion(.success(result))

            } catch {

                completion(
                    .failure(
                        .decodingError(
                            Self.describeDecodingError(error)
                        )
                    )
                )
            }

        }.resume()
    }

    // MARK: - Decoding Diagnostics

    private static func describeDecodingError(_ error: Error) -> String {

        guard let decodingError = error as? DecodingError else {
            return error.localizedDescription
        }

        switch decodingError {

        case .keyNotFound(let key, let context):
            return "Missing key '\(key.stringValue)': \(context.debugDescription)"

        case .typeMismatch(let type, let context):
            return "Type mismatch for \(type): \(context.debugDescription)"

        case .valueNotFound(let type, let context):
            return "Missing value \(type): \(context.debugDescription)"

        case .dataCorrupted(let context):
            return "Corrupted data: \(context.debugDescription)"

        @unknown default:
            return error.localizedDescription
        }
    }
}
