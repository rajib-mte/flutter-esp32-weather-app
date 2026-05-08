#include <WiFi.h>
#include <HTTPClient.h>
#include <DHT.h>

// WiFi
#define WIFI_SSID "Rajib Hasan"
#define WIFI_PASSWORD "ra7282ju"

// Firebase URL
String baseURL = "https://flutter-esp32-weather-app-default-rtdb.firebaseio.com/sensor/";

#define DHTPIN 4
#define DHTTYPE DHT11

DHT dht(DHTPIN, DHTTYPE);

void setup() {
  Serial.begin(115200);
  dht.begin();

  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);

  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }

  Serial.println("\nWiFi Connected");
}

void loop() {

  float temp = dht.readTemperature();
  float hum = dht.readHumidity();

  if (isnan(temp) || isnan(hum)) {
    Serial.println("DHT error");
    delay(2000);
    return;
  }

  Serial.print("Temp: ");
  Serial.println(temp);

  Serial.print("Hum: ");
  Serial.println(hum);

  sendToFirebase("weather/temperature", String(temp));
  sendToFirebase("weather/humidity", String(hum));

  delay(5000);
}

void sendToFirebase(String path, String value) {

  if (WiFi.status() == WL_CONNECTED) {

    HTTPClient http;

    String url = baseURL + path + ".json";

    http.begin(url);
    http.addHeader("Content-Type", "application/json");

    int httpResponseCode = http.PUT(value);

    if (httpResponseCode > 0) {
      Serial.println("Sent: " + value);
    } else {
      Serial.println("Failed HTTP");
    }

    http.end();
  }
}