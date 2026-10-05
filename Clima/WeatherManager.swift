
import Foundation
import CoreLocation
protocol WeatherManagerDelegate {
    func didUpdateWeather(_weatherManager: WeatherManager, weather: WeatherModel)
    func didFailWithError(error: Error)
}
struct WeatherManager {
    let weatherURL = "url here"
    var delegate: WeatherManagerDelegate?
    func fetchWeather(cityname: String){
        let urlString = "\(weatherURL)&q=\(cityname)"
        performRequest(with: urlString)
    }
    func fetchWeather(latitude: CLLocationDegrees, longitude: CLLocationDegrees){
        let urlString = "\(weatherURL)&lat=\(latitude)&lon=\(longitude)"

    }
    
    func performRequest(with urlString: String){
        //1. create url
        if let url = URL(string: urlString){
            //2. Create urlsession
            let session = URLSession(configuration: .default)
            //3. give session a task
            let task = session.dataTask(with: url) { (data, response, error)  in
                if error != nil
                {
                    self.delegate?.didFailWithError(error: error!)
                    return
                }
                if let safeData = data{
                    if let weather = self.parseJSON(safeData){
                        self.delegate?.didUpdateWeather(_weatherManager: self, weather: weather)
                    }
                }
                
            }
            //4. start the task
            task.resume()
            
        }
        
    }
    func parseJSON(_ weatherData: Data) -> WeatherModel? {
        let decoder = JSONDecoder()
        do{
            let decodedData = try decoder.decode(WeatherData.self, from:weatherData )
            let temp = decodedData.main.temp
           let id = decodedData.weather[0].id
            let name = decodedData.name
            let weather = WeatherModel(conditionId: id, cityName: name, temperature: temp)
            return weather
        }catch{
            delegate?.didFailWithError(error: error)
            return nil
            
        }
        
    }
    
    
}
