//
//  CurrentView.swift
//  Forecast
//
//  Created by Mansa Pratap Singh on 05/06/21.
//

import SwiftUI

struct CurrentView: View {
    @ObservedObject var weatherVM: WeatherViewModel
    var body: some View {
        if let weather = weatherVM.weather {
            let current = weather.current
            VStack(spacing: 2) {
                Text(weather.location.name)
                    .font(.largeTitle)
                    .multilineTextAlignment(.center)
                HStack {
                    Text(current.condition.text.capitalized)
                    Divider()
                    Divider()
                    Text("Feels Like: \(current.feelslikeC.roundedString(to: 0))°")
                }.fixedSize()
                HStack {
                    Text("\(current.tempC.roundedString(to: 0))°")
                    Divider()
                    Divider()
                    Image(systemName: current.condition.iconImage).renderingMode(.original)
                }.fixedSize().font(.system(size: 75)).padding()
                HStack {
                    Text("Cloud: \((current.cloud))%")
                    Divider()
                    Text("Humidity: \(current.humidity)%")
                }.fixedSize()
            }
        }
    }
}
