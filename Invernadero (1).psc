// INVERNADERO INTELIGENTE (version PSeInt)
// Los sensores y actuadores estan simulados.
// Cada vuelta del ciclo principal equivale a 1 segundo.

Funcion porcentaje <- CalcularHumedad(lectura)
	Definir porcentaje Como Entero
	// 3800 = suelo seco (0 %), 2601 = suelo humedo (100 %)
	porcentaje <- trunc((lectura - 3800) * 100 / (2601 - 3800))
	Si porcentaje < 0 Entonces
		porcentaje <- 0
	FinSi
	Si porcentaje > 100 Entonces
		porcentaje <- 100
	FinSi
FinFuncion

Funcion mensaje <- TextoEstado(activo)
	Definir mensaje Como Caracter
	Si activo Entonces
		mensaje <- "ON"
	SiNo
		mensaje <- "OFF"
	FinSi
FinFuncion

SubProceso ControlarBomba(sueloRaw, hayAgua, bomba Por Referencia)
	Si NO hayAgua Entonces
		bomba <- Falso
	SiNo
		Si sueloRaw >= 3800 Entonces
			bomba <- Verdadero
		FinSi
		Si sueloRaw <= 2601 Entonces
			bomba <- Falso
		FinSi
	FinSi
FinSubProceso

// La tierra se humedece al regar y se seca poco a poco
SubProceso SimularSuelo(sueloRaw Por Referencia, regando)
	Si regando Entonces
		sueloRaw <- sueloRaw - 120
	SiNo
		sueloRaw <- sueloRaw + 40
	FinSi
	Si sueloRaw < 2400 Entonces
		sueloRaw <- 2400
	FinSi
	Si sueloRaw > 4095 Entonces
		sueloRaw <- 4095
	FinSi
FinSubProceso

SubProceso DibujarPantalla(numPantalla, suelo1, suelo2, agua, bomba1, bomba2, ventilador, buzzer)
	Escribir "+----- LCD ------+"
	Segun numPantalla Hacer
		0:
			Escribir "Suelo 1:", suelo1
			Escribir "Suelo 2:", suelo2
		1:
			Escribir "Agua:", agua
			Escribir ""
		2:
			Escribir "Bomba 1:", TextoEstado(bomba1)
			Escribir "Bomba 2:", TextoEstado(bomba2)
		3:
			Escribir "Ventilador:", TextoEstado(ventilador)
			Escribir "Buzzer:", TextoEstado(buzzer)
	FinSegun
	Escribir "+----------------+"
FinSubProceso

Algoritmo Invernadero
	Definir sueloRaw1, sueloRaw2, aguaRaw Como Entero
	Definir humedadSuelo1, humedadSuelo2 Como Entero
	Definir duracion, reloj, numPantalla Como Entero
	Definir tiempoVentilador, ultimoCambioLCD Como Entero
	Definir hayAgua, bomba1, bomba2, ventilador, buzzer Como Logico

	// Valores iniciales
	sueloRaw1 <- 3850
	sueloRaw2 <- 3300
	aguaRaw <- 2200
	bomba1 <- Falso
	bomba2 <- Falso
	ventilador <- Falso
	buzzer <- Falso

	Repetir
		Escribir "Cuantos segundos desea simular? (minimo 1)"
		Leer duracion
	Hasta Que duracion >= 1

	Escribir "INVERNADERO"
	Escribir "INTELIGENTE"
	Esperar 2 Segundos

	// Mostrar los sensores antes de activar los actuadores
	Para numPantalla <- 0 Hasta 1 Hacer
		DibujarPantalla(numPantalla, sueloRaw1, sueloRaw2, aguaRaw, bomba1, bomba2, ventilador, buzzer)
		Esperar 3 Segundos
	FinPara

	numPantalla <- 0
	tiempoVentilador <- 0
	ultimoCambioLCD <- 0

	Para reloj <- 1 Hasta duracion Hacer
		// Leer sensores
		humedadSuelo1 <- CalcularHumedad(sueloRaw1)
		humedadSuelo2 <- CalcularHumedad(sueloRaw2)
		hayAgua <- aguaRaw >= 1500

		// Bombas
		ControlarBomba(sueloRaw1, hayAgua, bomba1)
		ControlarBomba(sueloRaw2, hayAgua, bomba2)

		// Buzzer
		buzzer <- sueloRaw1 >= 3800 O sueloRaw2 >= 3800

		// Ventilador: 10 segundos encendido y 4 apagado
		Si ventilador Entonces
			Si reloj - tiempoVentilador >= 10 Entonces
				ventilador <- Falso
				tiempoVentilador <- reloj
			FinSi
		SiNo
			Si reloj - tiempoVentilador >= 4 Entonces
				ventilador <- Verdadero
				tiempoVentilador <- reloj
			FinSi
		FinSi

		// Cambiar de pantalla cada 3 segundos
		Si reloj - ultimoCambioLCD >= 3 Entonces
			ultimoCambioLCD <- reloj
			numPantalla <- (numPantalla + 1) MOD 4
		FinSi

		Escribir ""
		Escribir "Segundo ", reloj
		DibujarPantalla(numPantalla, sueloRaw1, sueloRaw2, aguaRaw, bomba1, bomba2, ventilador, buzzer)

		// Monitor serial cada 2 segundos
		Si reloj MOD 2 = 0 Entonces
			Escribir "-----------------------"
			Escribir "Suelo 1: ", sueloRaw1
			Escribir "Humedad 1: ", humedadSuelo1
			Escribir "Suelo 2: ", sueloRaw2
			Escribir "Humedad 2: ", humedadSuelo2
			Escribir "Agua: ", aguaRaw
			Si hayAgua Entonces
				Escribir "Agua detectada: SI"
			SiNo
				Escribir "Agua detectada: NO"
			FinSi
			Escribir "Bomba 1: ", TextoEstado(bomba1)
			Escribir "Bomba 2: ", TextoEstado(bomba2)
			Escribir "Ventilador: ", TextoEstado(ventilador)
		FinSi

		Esperar 1 Segundos

		SimularSuelo(sueloRaw1, bomba1)
		SimularSuelo(sueloRaw2, bomba2)
	FinPara

	Escribir "Fin de la simulacion"
FinAlgoritmo
