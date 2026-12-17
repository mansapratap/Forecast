//
//  HourlyView.swift
//  Forecast
//
//  Created by Mansa Pratap Singh on 05/06/21.
//

import SwiftUI

struct HourlyView: View {
    @ObservedObject var weatherVM: WeatherViewModel
    
    var body: some View {
        if let forecast = weatherVM.weather?.forecast {
            let hourly = forecast.forecastday.flatMap(\.hour)
            Divider()
            VStack(alignment: .leading) {
                Text("Hourly Forecast").bold()
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(hourly, id: \.timeEpoch) { hour in
                            ZStack {
                                VStack {
                                    Text((hour.timeEpoch?.hourMinuteAmPm())!).font(.title)
                                    HStack {
                                        Text("\(hour.tempC.roundedString(to: 0))°")
                                        Divider()
                                        Divider()
                                        Image(systemName: hour.condition.iconImage).renderingMode(.original)
                                    }
                                    .font(.system(size: 24))
                                    .padding()
                                    HStack {
                                        Text("Rain: \(hour.chanceOfRain)%")
                                        Divider()
                                        Divider()
                                        Text("Cloud: \(hour.cloud)%")
                                    }
                                }.padding()
                            }
                            .background(Color(.systemPink).opacity(0.25))
                            .cornerRadius(12)
                        }
                    }
                }
            }.padding(.horizontal, 8)
        }
    }
}
