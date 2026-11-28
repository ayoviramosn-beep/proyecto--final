
#include <WiFi.h>
#include <WebServer.h>
#include <Wire.h>
#include <LiquidCrystal_PCF8574.h>
#include <esp_system.h>

// =====================================
// CONFIGURACION WIFI
// =====================================

const char* ssid = "Tvcable-2007";
const char* password = "stefanie2018";


WebServer servidor(80);

// =====================================
// PINES DE LOS SENSORES
// =====================================

#define SENSOR_SUELO1 34
#define SENSOR_SUELO2 33
#define SENSOR_AGUA 35

// =====================================
// PINES DE LAS BOMBAS
// =====================================

#define BOMBA1 26
#define BOMBA2 27

// L298N:
// ENA y ENB con jumpers colocados
// IN1 -> GPIO 26
// IN2 -> GND
// IN3 -> GPIO 27
// IN4 -> GND

// =====================================
// RELE DEL VENTILADOR
// =====================================

#define RELE_VENTILADOR 32

#define RELE_ENCENDIDO HIGH
#define RELE_APAGADO LOW

// =====================================
// BUZZER
// =====================================

#define BUZZER 25

// =====================================
// PANTALLA LCD
// =====================================

#define SDA_LCD 21
#define SCL_LCD 22

// La direccion de la LCD puede ser 0x27 o 0x3F.
// El programa la detecta al encender.

LiquidCrystal_PCF8574 lcd27(0x27);
LiquidCrystal_PCF8574 lcd3F(0x3F);

LiquidCrystal_PCF8574 *lcd = &lcd27;

// =====================================
// CALIBRACION DE SENSORES
// =====================================

const int SUELO_SECO = 3800;
const int SUELO_HUMEDO = 2601;

const int AGUA_MINIMA = 1500;

// =====================================
// VARIABLES DE LECTURA
// =====================================

int sueloRaw1 = 0;
int sueloRaw2 = 0;
int aguaRaw = 0;

int humedadSuelo1 = 0;
int humedadSuelo2 = 0;

bool hayAgua = false;

bool bomba1Activa = false;
bool bomba2Activa = false;

bool ventiladorActivo = false;
bool buzzerActivo = false;

// =====================================
// TIEMPOS
// =====================================

unsigned long tiempoVentilador = 0;

const unsigned long TIEMPO_ENCENDIDO = 10000;
const unsigned long TIEMPO_APAGADO = 4000;

// =====================================
// TIEMPOS DE LA LCD
// =====================================

unsigned long ultimoCambioLCD = 0;
unsigned long ultimaActualizacionLCD = 0;

const unsigned long INTERVALO_PANTALLA = 3000;
const unsigned long INTERVALO_LCD = 500;

int pantallaActual = 0;

// =====================================
// CALCULAR HUMEDAD
// =====================================

int calcularHumedad(int lectura) {

  int porcentaje = map(
    lectura,
    SUELO_SECO,
    SUELO_HUMEDO,
    0,
    100
  );

  return constrain(porcentaje, 0, 100);
}

// =====================================
// LEER SENSORES
// =====================================

void leerSensores() {

  sueloRaw1 = analogRead(SENSOR_SUELO1);
  sueloRaw2 = analogRead(SENSOR_SUELO2);
  aguaRaw = analogRead(SENSOR_AGUA);

  humedadSuelo1 = calcularHumedad(sueloRaw1);
  humedadSuelo2 = calcularHumedad(sueloRaw2);

  // SUMERGIDO = aproximadamente 2200
  // FUERA DEL AGUA = aproximadamente 710

  hayAgua = (aguaRaw >= AGUA_MINIMA);
}

// =====================================
// CONTROL DE BOMBAS
// =====================================

void controlarBombas() {

  if (!hayAgua) {

    bomba1Activa = false;
    bomba2Activa = false;

  } else {

    // BOMBA 1

    if (sueloRaw1 >= SUELO_SECO) {
      bomba1Activa = true;
    }

    if (sueloRaw1 <= SUELO_HUMEDO) {
      bomba1Activa = false;
    }

    // BOMBA 2

    if (sueloRaw2 >= SUELO_SECO) {
      bomba2Activa = true;
    }

    if (sueloRaw2 <= SUELO_HUMEDO) {
      bomba2Activa = false;
    }
  }

  digitalWrite(BOMBA1, bomba1Activa ? HIGH : LOW);
  digitalWrite(BOMBA2, bomba2Activa ? HIGH : LOW);
}

// =====================================
// CONTROL DEL BUZZER
// =====================================

void controlarBuzzer() {

  buzzerActivo =
    (sueloRaw1 >= SUELO_SECO ||
     sueloRaw2 >= SUELO_SECO);

  digitalWrite(BUZZER, buzzerActivo ? HIGH : LOW);
}

// =====================================
// CONTROL DEL VENTILADOR
// 10 SEGUNDOS ENCENDIDO
// 4 SEGUNDOS APAGADO
// =====================================

void controlarVentilador() {

  unsigned long tiempoActual = millis();

  if (ventiladorActivo) {

    if (tiempoActual - tiempoVentilador >= TIEMPO_ENCENDIDO) {

      ventiladorActivo = false;
      tiempoVentilador = tiempoActual;

      digitalWrite(RELE_VENTILADOR, RELE_APAGADO);
    }

  } else {

    if (tiempoActual - tiempoVentilador >= TIEMPO_APAGADO) {

      ventiladorActivo = true;
      tiempoVentilador = tiempoActual;

      digitalWrite(RELE_VENTILADOR, RELE_ENCENDIDO);
    }
  }
}

// =====================================
// IMPRIMIR FILA COMPLETA EN LCD
// =====================================

void imprimirFila(int fila, String texto) {

  while (texto.length() < 16) {
    texto += " ";
  }

  lcd->setCursor(0, fila);
  lcd->print(texto.substring(0, 16));
}

// =====================================
// DETECTAR E INICIAR LA LCD
// =====================================

bool existeI2C(byte direccion) {

  Wire.beginTransmission(direccion);
  return Wire.endTransmission() == 0;
}

void detectarLCD() {

  if (existeI2C(0x27)) {

    lcd = &lcd27;
    Serial.println("LCD encontrada en 0x27");

  } else if (existeI2C(0x3F)) {

    lcd = &lcd3F;
    Serial.println("LCD encontrada en 0x3F");

  } else {

    Serial.println("ERROR: no se encuentra la LCD. Revise cables SDA, SCL, VCC y GND");
  }
}

// Tambien sirve para recuperar la pantalla si el
// ruido de las bombas o del rele la deja en blanco

void iniciarLCD() {

  lcd->begin(16, 2);
  lcd->setBacklight(255);
}

// =====================================
// PANTALLA LCD
// =====================================

void dibujarPantalla() {

  switch (pantallaActual) {

    // PANTALLA 1: HUMEDAD DE SUELO

    case 0:

      imprimirFila(
        0,
        "Suelo 1:" + String(sueloRaw1)
      );

      imprimirFila(
        1,
        "Suelo 2:" + String(sueloRaw2)
      );

      break;

    // PANTALLA 2: NIVEL DE AGUA

    case 1:

      imprimirFila(
        0,
        "Agua:" + String(aguaRaw)
      );

      // Se elimina solamente el texto Disponible:

      imprimirFila(1, "");

      break;

    // PANTALLA 3: BOMBAS

    case 2:

      imprimirFila(
        0,
        String("Bomba 1:") +
        (bomba1Activa ? "ON" : "OFF")
      );

      imprimirFila(
        1,
        String("Bomba 2:") +
        (bomba2Activa ? "ON" : "OFF")
      );

      break;

    // PANTALLA 4: VENTILADOR Y BUZZER

    case 3:

      imprimirFila(
        0,
        String("Ventilador:") +
        (ventiladorActivo ? "ON" : "OFF")
      );

      imprimirFila(
        1,
        String("Buzzer:") +
        (buzzerActivo ? "ON" : "OFF")
      );

      break;
  }
}

void mostrarLCD() {

  unsigned long tiempoActual = millis();

  // CAMBIAR PANTALLA CADA 3 SEGUNDOS

  if (tiempoActual - ultimoCambioLCD >= INTERVALO_PANTALLA) {

    ultimoCambioLCD = tiempoActual;
    ultimaActualizacionLCD = tiempoActual;

    pantallaActual++;

    if (pantallaActual > 3) {
      pantallaActual = 0;
    }

    iniciarLCD();
    dibujarPantalla();
  }

  // ACTUALIZAR DATOS CADA 500 MILISEGUNDOS

  if (tiempoActual - ultimaActualizacionLCD >= INTERVALO_LCD) {

    ultimaActualizacionLCD = tiempoActual;

    dibujarPantalla();
  }
}

// =====================================
// PAGINA WEB
// =====================================

void paginaPrincipal() {

  String pagina = R"rawliteral(
  <!DOCTYPE html>
  <html>
  <head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>Invernadero Inteligente</title>

    <style>

      body {
        font-family: Arial;
        background: #eef5ee;
        text-align: center;
        margin: 15px;
      }

      h1 {
        color: #24733b;
      }

      .contenedor {
        background: white;
        padding: 15px;
        margin: 12px auto;
        border-radius: 12px;
        max-width: 400px;
        box-shadow: 0 2px 7px #bbb;
      }

      .valor {
        font-size: 22px;
        font-weight: bold;
        color: #24733b;
      }

    </style>
  </head>

  <body>

    <h1>Invernadero Inteligente</h1>

    <div class="contenedor">
      <h3>Sensor de suelo 1</h3>
      <p>Lectura: <span id="s1" class="valor">0</span></p>
      <p>Humedad: <span id="h1">0</span>%</p>
      <p>Bomba 1: <span id="b1">OFF</span></p>
    </div>

    <div class="contenedor">
      <h3>Sensor de suelo 2</h3>
      <p>Lectura: <span id="s2" class="valor">0</span></p>
      <p>Humedad: <span id="h2">0</span>%</p>
      <p>Bomba 2: <span id="b2">OFF</span></p>
    </div>

    <div class="contenedor">
      <h3>Sensor de agua</h3>
      <p>Lectura: <span id="agua" class="valor">0</span></p>
    </div>

    <div class="contenedor">
      <h3>Otros componentes</h3>
      <p>Ventilador: <span id="ventilador">OFF</span></p>
      <p>Buzzer: <span id="buzzer">OFF</span></p>
    </div>

    <script>

      function actualizarDatos() {

        fetch('/datos')
        .then(respuesta => respuesta.json())
        .then(datos => {

          document.getElementById('s1').innerText = datos.sueloRaw1;
          document.getElementById('s2').innerText = datos.sueloRaw2;

          document.getElementById('h1').innerText = datos.humedadSuelo1;
          document.getElementById('h2').innerText = datos.humedadSuelo2;

          document.getElementById('agua').innerText = datos.aguaRaw;

          document.getElementById('b1').innerText =
            datos.bomba1 ? 'ENCENDIDA' : 'APAGADA';

          document.getElementById('b2').innerText =
            datos.bomba2 ? 'ENCENDIDA' : 'APAGADA';

          document.getElementById('ventilador').innerText =
            datos.ventilador ? 'ENCENDIDO' : 'APAGADO';

          document.getElementById('buzzer').innerText =
            datos.buzzer ? 'ENCENDIDO' : 'APAGADO';

        })
        .catch(error => console.log("Error:", error));
      }

      setInterval(actualizarDatos, 2000);
      actualizarDatos();

    </script>

  </body>
  </html>
  )rawliteral";

  servidor.send(200, "text/html", pagina);
}

// =====================================
// ENVIAR DATOS JSON
// =====================================

void enviarDatos() {

  String json = "{";

  json += "\"sueloRaw1\":" + String(sueloRaw1) + ",";
  json += "\"sueloRaw2\":" + String(sueloRaw2) + ",";
  json += "\"aguaRaw\":" + String(aguaRaw) + ",";

  json += "\"humedadSuelo1\":" + String(humedadSuelo1) + ",";
  json += "\"humedadSuelo2\":" + String(humedadSuelo2) + ",";

  json += "\"hayAgua\":";
  json += hayAgua ? "true" : "false";
  json += ",";

  json += "\"bomba1\":";
  json += bomba1Activa ? "true" : "false";
  json += ",";

  json += "\"bomba2\":";
  json += bomba2Activa ? "true" : "false";
  json += ",";

  json += "\"ventilador\":";
  json += ventiladorActivo ? "true" : "false";
  json += ",";

  json += "\"buzzer\":";
  json += buzzerActivo ? "true" : "false";

  json += "}";

  // Permite que la pagina web (otro origen) lea estos datos
  servidor.sendHeader("Access-Control-Allow-Origin", "*");
  servidor.sendHeader("Cache-Control", "no-store");
  servidor.send(200, "application/json", json);
}

// =====================================
// CONECTAR WIFI
// =====================================

void conectarWiFi() {

  WiFi.begin(ssid, password);

  imprimirFila(0, "Conectando WiFi");
  imprimirFila(1, "Espere...");

  Serial.print("Conectando al WiFi");

  unsigned long inicio = millis();

  while (WiFi.status() != WL_CONNECTED &&
         millis() - inicio < 15000) {

    delay(500);
    Serial.print(".");
  }

  if (WiFi.status() == WL_CONNECTED) {

    Serial.println();
    Serial.println("WiFi conectado");

    Serial.print("Direccion IP: ");
    Serial.println(WiFi.localIP());

    imprimirFila(0, "WiFi conectado");
    imprimirFila(1, "Sistema listo");

  } else {

    Serial.println();
    Serial.println("No se pudo conectar al WiFi");

    imprimirFila(0, "Error de WiFi");
    imprimirFila(1, "Modo local activo");
  }

  delay(1500);
}

// =====================================
// CONFIGURACION INICIAL
// =====================================

void setup() {

  Serial.begin(115200);

  // SENSORES

  pinMode(SENSOR_SUELO1, INPUT);
  pinMode(SENSOR_SUELO2, INPUT);
  pinMode(SENSOR_AGUA, INPUT);

  analogReadResolution(12);

  // BOMBAS

  pinMode(BOMBA1, OUTPUT);
  pinMode(BOMBA2, OUTPUT);

  digitalWrite(BOMBA1, LOW);
  digitalWrite(BOMBA2, LOW);

  // RELE

  pinMode(RELE_VENTILADOR, OUTPUT);
  digitalWrite(RELE_VENTILADOR, RELE_APAGADO);

  // BUZZER

  pinMode(BUZZER, OUTPUT);
  digitalWrite(BUZZER, LOW);

  // ===================================
  // INICIALIZAR LCD
  // ===================================

  Wire.begin(SDA_LCD, SCL_LCD);

  Wire.setClock(50000);

  detectarLCD();
  iniciarLCD();
  lcd->clear();

  // AVISAR SI EL ESP32 SE REINICIO POR FALTA DE ENERGIA

  if (esp_reset_reason() == ESP_RST_BROWNOUT) {

    Serial.println("AVISO: reinicio por bajo voltaje");

    imprimirFila(0, "Bajo voltaje");
    imprimirFila(1, "Revise la fuente");

    delay(3000);
  }

  imprimirFila(0, "INVERNADERO");
  imprimirFila(1, "INTELIGENTE");

  delay(2000);

  lcd->clear();

  // VENTILADOR

  ventiladorActivo = false;
  tiempoVentilador = millis();

  // WIFI

  conectarWiFi();

  // SERVIDOR WEB

  servidor.on("/", paginaPrincipal);
  servidor.on("/datos", enviarDatos);

  servidor.begin();

  Serial.println("Servidor web iniciado");

  // MOSTRAR LOS SENSORES ANTES DE ACTIVAR
  // LAS BOMBAS, EL BUZZER Y EL VENTILADOR

  iniciarLCD();

  for (pantallaActual = 0; pantallaActual <= 1; pantallaActual++) {

    leerSensores();
    dibujarPantalla();

    delay(3000);
  }

  pantallaActual = 0;
  leerSensores();
  dibujarPantalla();

  // INICIAR TIEMPOS

  tiempoVentilador = millis();
  ultimoCambioLCD = millis();
  ultimaActualizacionLCD = millis();
}

// =====================================
// BUCLE PRINCIPAL
// =====================================

void loop() {

  leerSensores();

  controlarBombas();

  controlarBuzzer();

  controlarVentilador();

  mostrarLCD();

  servidor.handleClient();

  // MONITOR SERIAL

  static unsigned long tiempoSerial = 0;

  if (millis() - tiempoSerial >= 2000) {

    tiempoSerial = millis();

    Serial.println("-----------------------");

    Serial.print("Suelo 1: ");
    Serial.println(sueloRaw1);

    Serial.print("Humedad 1: ");
    Serial.println(humedadSuelo1);

    Serial.print("Suelo 2: ");
    Serial.println(sueloRaw2);

    Serial.print("Humedad 2: ");
    Serial.println(humedadSuelo2);

    Serial.print("Agua: ");
    Serial.println(aguaRaw);

    Serial.print("Agua detectada: ");
    Serial.println(hayAgua ? "SI" : "NO");

    Serial.print("Bomba 1: ");
    Serial.println(bomba1Activa ? "ENCENDIDA" : "APAGADA");

    Serial.print("Bomba 2: ");
    Serial.println(bomba2Activa ? "ENCENDIDA" : "APAGADA");

    Serial.print("Ventilador: ");
    Serial.println(ventiladorActivo ? "ENCENDIDO" : "APAGADO");
  }
}
