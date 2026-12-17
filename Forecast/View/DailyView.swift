//
//  DailyView.swift
//  Forecast
//
//  Created by Mansa Pratap Singh on 05/06/21.
//

import SwiftUI

struct DailyView: View {
    @ObservedObject var weatherVM: WeatherViewModel
    
    var body: some View {
        let daily = weatherVM.weather!.forecast.forecastday
        Divider()
        VStack(alignment: .leading) {
            Text("Daily Forecast").bold()
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(daily, id: \.date) { day in
                        ZStack {
                            VStack {
                                Text(daily[0].date == day.date ? "Today" : day.dateEpoch.dayDateMonth).font(.title)
                                HStack {
                                    Text("Max \(day.day.maxtempC.roundedString(to: 0))°")
                                    Divider()
                                    Divider()
                                    Text("Min \(day.day.mintempC.roundedString(to: 0))°")
                                }
                                Image(systemName: day.day.condition.iconImage)
                                    .renderingMode(.original)
                                    .font(.system(size: 25))
                                    .padding(4)
                                HStack {
                                    Text("Rain: \(day.day.dailyChanceOfRain)%")
                                    Divider()
                                    Divider()
                                    Text("Humidity: \(day.day.avghumidity)%")
                                }
                            }.padding()
                        }
                        .background(Color(.red).opacity(0.35))
                        .cornerRadius(12)
                    }
                }
            }
        }.padding(.horizontal,8)
    }
}
