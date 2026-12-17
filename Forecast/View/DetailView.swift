//
//  DetailView.swift
//  Forecast
//
//  Created by Mansa Pratap Singh on 05/06/21.
//

import SwiftUI

struct DetailView: View {
    @ObservedObject var weatherVM: WeatherViewModel
    
    var body: some View {
        if let weather = weatherVM.weather,
           let today = weather.forecast.forecastday.first {
            let current = weather.current

            Divider()
            VStack(alignment: .leading) {
                HStack {
                    VStack(alignment: .leading) {
                        DetailCell(title: "Sunrise", detail: today.astro.sunrise)
                        DetailCell(title: "Pressure", detail: "\(current.pressureMB) hPa")
                        DetailCell(title: "Visibility", detail: "\(current.visKM.roundedString(to: 1)) Km")
                    }
                    Divider()
                    VStack(alignment: .leading) {
                        DetailCell(title: "Sunset", detail: today.astro.sunset)
                        DetailCell(title: "Wind", detail: current.windSpeedWithDirection)
                        DetailCell(title: "UV Index", detail: current.uv.roundedString(to: 0))
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}
