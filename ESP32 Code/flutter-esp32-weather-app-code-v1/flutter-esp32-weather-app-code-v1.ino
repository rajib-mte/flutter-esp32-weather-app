#include <WiFi.h>
#include <FirebaseESP32.h>
#include <DHT.h>

// WiFi
#define WIFI_SSID "Rajib Hasan"
#define WIFI_PASSWORD "ra7282ju"

// Firebase
#define FIREBASE_HOST "your-project.firebaseio.com"
#define FIREBASE_AUTH "your_database_secret"

// DHT11
#define DHTPIN 4
#define DHTTYPE DHT11

DHT dht(DHTPIN, DHTTYPE);
FirebaseData fbdo;

void setup() {
  Serial.begin(115200);

  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  Serial.print("Connecting WiFi");

  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }

  Serial.println("\nConnected to WiFi");

  Firebase.begin(FIREBASE_HOST, FIREBASE_AUTH);
  Firebase.reconnectWiFi(true);

  dht.begin();
}

void loop() {

  float temp = dht.readTemperature();
  float hum = dht.readHumidity();

  if (isnan(temp) || isnan(hum)) {
    Serial.println("Failed to read DHT!");
    delay(2000);
    return;
  }

  // Decide status
  String status = "Normal";
  if (temp > 35) status = "Hot";
  if (temp < 20) status = "Cold";

  // Send to Firebase
  Firebase.setFloat(fbdo, "/weather/temperature", temp);
  Firebase.setFloat(fbdo, "/weather/humidity", hum);
  Firebase.setString(fbdo, "/weather/status", status);

  Serial.println("Sent to Firebase");
  delay(3000);
}