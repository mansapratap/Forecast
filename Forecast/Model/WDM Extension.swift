//
//  WDM Extension.swift
//  Forecast
//
//  Created by Mansa Pratap Singh on 05/06/21.
//

import Foundation

// MARK: - Extension for Weather Icon

extension WeatherDataModel.Condition {

    var iconImage: String {
        switch code {
        case 1000:
            return "sun.max.fill"

        case 1003:
            return "cloud.sun.fill"

        case 1006, 1009:
            return "cloud.fill"

        case 1030, 1135, 1147:
            return "cloud.fog.fill"

        case 1063, 1150, 1153, 1168, 1171:
            return "cloud.drizzle.fill"

        case 1066, 1069, 1072, 1114, 1117,
             1210, 1213, 1216, 1219, 1222, 1225:
            return "snow"

        case 1087, 1273, 1276, 1279, 1282:
            return "cloud.bolt.rain.fill"

        case 1180, 1183, 1186, 1189, 1192, 1195,
             1198, 1201, 1240, 1243, 1246:
            return "cloud.rain.fill"

        case 1064, 1204, 1207, 1249, 1252, 1255, 1258:
            return "cloud.sleet.fill"

        case 1237, 1261, 1264:
            return "cloud.hail.fill"

        default:
            return "cloud.fill"
        }
    }
}

// MARK: - Extension for Current Weather

extension WeatherDataModel.Current {

    var windSpeedWithDirection: String {

        let windSpeed = "\(windKph.roundedString(to: 1)) km/h"

        switch windDegree {
        case 0..<23, 338...360:
            return "N \(windSpeed)"

        case 23..<68:
            return "NE \(windSpeed)"

        case 68..<113:
            return "E \(windSpeed)"

        case 113..<158:
            return "SE \(windSpeed)"

        case 158..<203:
            return "S \(windSpeed)"

        case 203..<248:
            return "SW \(windSpeed)"

        case 248..<293:
            return "W \(windSpeed)"

        case 293..<338:
            return "NW \(windSpeed)"

        default:
            return "\(windDir) \(windSpeed)"
        }
    }
}
