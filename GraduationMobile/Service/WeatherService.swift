//
//  WeatherService.swift
//  GraduationMobile
//
//  Created by cmStudent on 2025/11/28.
//

import Foundation
struct WeatherResponse: Codable {
    let weather: [Weather]
}

struct Weather: Codable {
    let main: String   // Rain, Snow, Clear
}
class WeatherService {
    private let apiKey = "e4d547d5610b6f62533a35df97a663a1"
    func fetchWeather(city: String,
                      completion: @escaping (Bool, String) -> Void) {
        
        let urlString =
        "https://api.openweathermap.org/data/2.5/weather?q=\(city)&appid=\(apiKey)"
        
        guard let url = URL(string: urlString) else { return }
        
        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data = data,
                  let result = try? JSONDecoder().decode(WeatherResponse.self, from: data),
                  let weather = result.weather.first else { return }
            
            let isBadWeather =
            weather.main == "Rain" || weather.main == "Snow"
            
            completion(isBadWeather, weather.main)
        }.resume()
    }
}
