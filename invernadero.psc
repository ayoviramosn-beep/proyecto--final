// INVERNADERO INTELIGENTE
// Simulacion en PSeInt del programa del ESP32.
// Las lecturas de los sensores se ingresan por teclado
// y cada vuelta del ciclo representa 1 segundo.

// Convierte la lectura del suelo en porcentaje
// 3800 = seco (0%), 2601 = humedo (100%)
Funcion porcentaje <- calcularHumedad(lectura)
	Definir porcentaje Como Entero;
	porcentaje <- trunc((lectura - 3800) * 100 / (2601 - 3800));
	Si porcentaje < 0 Entonces
		porcentaje <- 0;
	FinSi
	Si porcentaje > 100 Entonces
		porcentaje <- 100;
	FinSi
FinFuncion

Funcion etiqueta <- estadoTexto(activo)
	Definir etiqueta Como Caracter;
	Si activo Entonces
		etiqueta <- "ON";
	SiNo
		etiqueta <- "OFF";
	FinSi
FinFuncion

// La bomba enciende con suelo seco, se apaga con suelo
// humedo y entre ambos valores mantiene su estado
SubProceso controlarBomba(sueloRaw, hayAgua, bomba Por Referencia)
	Si No hayAgua Entonces
		bomba <- Falso;
	SiNo
		Si sueloRaw >= 3800 Entonces
			bomba <- Verdadero;
		FinSi
		Si sueloRaw <= 2601 Entonces
			bomba <- Falso;
		FinSi
	FinSi
FinSubProceso

// 10 segundos encendido y 4 segundos apagado
SubProceso controlarVentilador(tiempo, ventilador Por Referencia, tiempoVentilador Por Referencia)
	Si ventilador Entonces
		Si tiempo - tiempoVentilador >= 10 Entonces
			ventilador <- Falso;
			tiempoVentilador <- tiempo;
		FinSi
	SiNo
		Si tiempo - tiempoVentilador >= 4 Entonces
			ventilador <- Verdadero;
			tiempoVentilador <- tiempo;
		FinSi
	FinSi
FinSubProceso

SubProceso dibujarPantalla(numPantalla, sueloRaw1, sueloRaw2, aguaRaw, bomba1, bomba2, ventilador, buzzer)
	Escribir "------ LCD ------";
	Segun numPantalla Hacer
		0:
			Escribir "Suelo 1:", sueloRaw1;
			Escribir "Suelo 2:", sueloRaw2;
		1:
			Escribir "Agua:", aguaRaw;
			Escribir "";
		2:
			Escribir "Bomba 1:", estadoTexto(bomba1);
			Escribir "Bomba 2:", estadoTexto(bomba2);
		3:
			Escribir "Ventilador:", estadoTexto(ventilador);
			Escribir "Buzzer:", estadoTexto(buzzer);
	FinSegun
	Escribir "-----------------";
FinSubProceso

// Reemplaza a la pagina web y al monitor serial
SubProceso mostrarPanel(sueloRaw1, sueloRaw2, aguaRaw, hayAgua, bomba1, bomba2, ventilador, buzzer)
	Escribir "=== INVERNADERO INTELIGENTE ===";
	Escribir "Suelo 1: ", sueloRaw1, "  Humedad: ", calcularHumedad(sueloRaw1), "%";
	Escribir "Suelo 2: ", sueloRaw2, "  Humedad: ", calcularHumedad(sueloRaw2), "%";
	Escribir "Agua: ", aguaRaw;
	Si hayAgua Entonces
		Escribir "Agua detectada: SI";
	SiNo
		Escribir "Agua detectada: NO";
	FinSi
	Escribir "Bomba 1: ", estadoTexto(bomba1);
	Escribir "Bomba 2: ", estadoTexto(bomba2);
	Escribir "Ventilador: ", estadoTexto(ventilador);
	Escribir "Buzzer: ", estadoTexto(buzzer);
FinSubProceso

Algoritmo InvernaderoInteligente
	Definir sueloRaw1, sueloRaw2, aguaRaw Como Entero;
	Definir tiempo, tiempoVentilador, ultimoCambioLCD Como Entero;
	Definir numPantalla, duracion, i Como Entero;
	Definir hayAgua, bomba1, bomba2, ventilador, buzzer Como Logico;
	Definir respuesta Como Caracter;

	// CONFIGURACION INICIAL
	bomba1 <- Falso;
	bomba2 <- Falso;
	ventilador <- Falso;
	buzzer <- Falso;

	Escribir "INVERNADERO";
	Escribir "INTELIGENTE";
	Esperar 2 Segundos;

	Escribir "Conectando WiFi";
	Escribir "Se logro conectar? (S/N)";
	Leer respuesta;
	Si respuesta = "S" O respuesta = "s" Entonces
		Escribir "WiFi conectado";
		Escribir "Sistema listo";
	SiNo
		Escribir "Error de WiFi";
		Escribir "Modo local activo";
	FinSi
	Esperar 1 Segundos;

	tiempo <- 0;
	tiempoVentilador <- 0;
	ultimoCambioLCD <- 0;
	numPantalla <- 0;

	// BUCLE PRINCIPAL
	Escribir "Segundos a simular (0 para salir):";
	Leer duracion;

	Mientras duracion > 0 Hacer
		Escribir "Lectura del sensor de suelo 1 (0 a 4095):";
		Leer sueloRaw1;
		Escribir "Lectura del sensor de suelo 2 (0 a 4095):";
		Leer sueloRaw2;
		Escribir "Lectura del sensor de agua (0 a 4095):";
		Leer aguaRaw;

		Para i <- 1 Hasta duracion Con Paso 1 Hacer
			tiempo <- tiempo + 1;

			hayAgua <- aguaRaw >= 1500;

			controlarBomba(sueloRaw1, hayAgua, bomba1);
			controlarBomba(sueloRaw2, hayAgua, bomba2);

			buzzer <- sueloRaw1 >= 3800 O sueloRaw2 >= 3800;

			controlarVentilador(tiempo, ventilador, tiempoVentilador);

			// La pantalla cambia cada 3 segundos
			Si tiempo - ultimoCambioLCD >= 3 Entonces
				ultimoCambioLCD <- tiempo;
				numPantalla <- (numPantalla + 1) MOD 4;
			FinSi

			Escribir "";
			Escribir "Tiempo: ", tiempo, " s";
			dibujarPantalla(numPantalla, sueloRaw1, sueloRaw2, aguaRaw, bomba1, bomba2, ventilador, buzzer);

			// El panel se actualiza cada 2 segundos
			Si tiempo MOD 2 = 0 Entonces
				mostrarPanel(sueloRaw1, sueloRaw2, aguaRaw, hayAgua, bomba1, bomba2, ventilador, buzzer);
			FinSi

			Esperar 1 Segundos;
		FinPara

		Escribir "";
		Escribir "Segundos a simular (0 para salir):";
		Leer duracion;
	FinMientras

	Escribir "Simulacion terminada";
FinAlgoritmo
