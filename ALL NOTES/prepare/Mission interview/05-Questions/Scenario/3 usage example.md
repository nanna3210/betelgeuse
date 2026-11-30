---
notion_page_id: 3f5db6aa-17a8-8124-94a7-dd4c10e0504e
---
Ah, got it ✅ — thanks for clarifying!  
Now the incompatibility is **two-fold**:

- **External service (Adaptee):**
    
    - Input: **city code**
        
    - Output: **temperature in Fahrenheit**
        
- **Your app (Client expects):**
    
    - Input: **city name**
        
    - Output: **temperature in Celsius**
        

So the adapter must handle **both**:

1. Map **city name → city code**
    
2. Convert **Fahrenheit → Celsius**
    

---

## 🟢 Example Implementation (Java)

### 1. Target Interface (your app expects)

```java
// Client-facing interface
interface WeatherService {
    double getTemperature(String cityName); // returns Celsius
}
```

### 2. External API (incompatible)

```java
// External library (we cannot modify)
class ExternalWeatherApi {
    public double getTempF(String cityCode) {
        // Mock data
        switch (cityCode) {
            case "NYC": return 98.6; // Fahrenheit
            case "LDN": return 77.0;
            default: return 86.0;
        }
    }
}
```

### 3. Adapter

```java
import java.util.HashMap;
import java.util.Map;

class WeatherAdapter implements WeatherService {
    private ExternalWeatherApi externalApi;
    private Map<String, String> cityMap; // maps cityName → cityCode

    public WeatherAdapter(ExternalWeatherApi externalApi) {
        this.externalApi = externalApi;

        // Mapping city names to codes
        cityMap = new HashMap<>();
        cityMap.put("New York", "NYC");
        cityMap.put("London", "LDN");
        cityMap.put("Delhi", "DEL");
    }

    @Override
    public double getTemperature(String cityName) {
        String cityCode = cityMap.get(cityName);
        if (cityCode == null) {
            throw new IllegalArgumentException("Unknown city: " + cityName);
        }
        double tempF = externalApi.getTempF(cityCode);
        return convertFtoC(tempF);
    }

    private double convertFtoC(double f) {
        return (f - 32) * 5.0 / 9.0;
    }
}
```

### 4. Client Code

```java
public class Main {
    public static void main(String[] args) {
        ExternalWeatherApi externalApi = new ExternalWeatherApi();
        WeatherService weatherService = new WeatherAdapter(externalApi);

        System.out.println("New York: " + weatherService.getTemperature("New York") + " °C");
        System.out.println("London: " + weatherService.getTemperature("London") + " °C");
    }
}
```

---

## 🔵 Sample Output

```
New York: 37.0 °C
London: 25.0 °C
```

---

## 📝 How It Works

- The **client** only knows about `WeatherService` (city name → Celsius).
    
- The **adapter** looks up the **city code**, calls the **external API**, and converts Fahrenheit → Celsius.
    
- The **external API** stays unchanged.
    

---

⚡ This is a textbook **Adapter Pattern** with **input translation (city name → code)** and **output translation (F → C)**.

Would you like me to also show you a **UML diagram** of this exact weather example? That would make the flow crystal clear.
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

