
Algoritmo InvernaderoInteligente
	
    Definir sueloRaw1, sueloRaw2, aguaRaw Como Entero
    Definir humedadSuelo1, humedadSuelo2 Como Entero
    Definir porcentaje Como Entero
	
    Definir bomba1Activa, bomba2Activa Como Logico
    Definir ventiladorActivo, buzzerActivo Como Logico
    Definir hayAgua Como Logico
	
    Definir opcion Como Entero
	
    Definir SUELO_SECO, SUELO_HUMEDO Como Entero
    Definir AGUA_MINIMA Como Entero
	
    SUELO_SECO <- 3800
    SUELO_HUMEDO <- 2601
    AGUA_MINIMA <- 1500
	
    bomba1Activa <- Falso
    bomba2Activa <- Falso
    ventiladorActivo <- Falso
    buzzerActivo <- Falso
	
    Repetir
		
        Escribir "================================"
        Escribir "    INVERNADERO INTELIGENTE"
        Escribir "================================"
        Escribir "1. Leer sensores y controlar sistema"
        Escribir "2. Cambiar estado del ventilador"
        Escribir "3. Salir"
        Escribir "Seleccione una opcion:"
        Leer opcion
		
        Segun opcion Hacer
			
            1:
                Escribir "Ingrese lectura del sensor de suelo 1:"
                Leer sueloRaw1
				
                Escribir "Ingrese lectura del sensor de suelo 2:"
                Leer sueloRaw2
				
                Escribir "Ingrese lectura del sensor de agua:"
                Leer aguaRaw
				
                // CALCULAR HUMEDAD DEL SUELO 1
				
                porcentaje <- Trunc((sueloRaw1 - SUELO_SECO) * 100 / (SUELO_HUMEDO - SUELO_SECO))
				
                Si porcentaje < 0 Entonces
                    porcentaje <- 0
                FinSi
				
                Si porcentaje > 100 Entonces
                    porcentaje <- 100
                FinSi
				
                humedadSuelo1 <- porcentaje
				
                // CALCULAR HUMEDAD DEL SUELO 2
				
                porcentaje <- Trunc((sueloRaw2 - SUELO_SECO) * 100 / (SUELO_HUMEDO - SUELO_SECO))
				
                Si porcentaje < 0 Entonces
                    porcentaje <- 0
                FinSi
				
                Si porcentaje > 100 Entonces
                    porcentaje <- 100
                FinSi
				
                humedadSuelo2 <- porcentaje
				
                // DETECTAR AGUA
				
                Si aguaRaw >= AGUA_MINIMA Entonces
                    hayAgua <- Verdadero
                Sino
                    hayAgua <- Falso
                FinSi
				
                // CONTROLAR BOMBAS
				
                Si hayAgua = Falso Entonces
					
                    bomba1Activa <- Falso
                    bomba2Activa <- Falso
					
                Sino
					
                    // BOMBA 1
					
                    Si sueloRaw1 >= SUELO_SECO Entonces
                        bomba1Activa <- Verdadero
                    FinSi
					
                    Si sueloRaw1 <= SUELO_HUMEDO Entonces
                        bomba1Activa <- Falso
                    FinSi
					
                    // BOMBA 2
					
                    Si sueloRaw2 >= SUELO_SECO Entonces
                        bomba2Activa <- Verdadero
                    FinSi
					
                    Si sueloRaw2 <= SUELO_HUMEDO Entonces
                        bomba2Activa <- Falso
                    FinSi
					
                FinSi
				
                // CONTROLAR BUZZER
				
                Si sueloRaw1 >= SUELO_SECO O sueloRaw2 >= SUELO_SECO Entonces
                    buzzerActivo <- Verdadero
                Sino
                    buzzerActivo <- Falso
                FinSi
				
                // MOSTRAR RESULTADOS
				
                Escribir "================================"
                Escribir "       LECTURAS DEL SISTEMA"
                Escribir "================================"
				
                Escribir "Lectura suelo 1: ", sueloRaw1
                Escribir "Humedad suelo 1: ", humedadSuelo1, "%"
				
                Escribir "Lectura suelo 2: ", sueloRaw2
                Escribir "Humedad suelo 2: ", humedadSuelo2, "%"
				
                Escribir "Lectura del agua: ", aguaRaw
				
                Si hayAgua Entonces
                    Escribir "Agua detectada: SI"
                Sino
                    Escribir "Agua detectada: NO"
                FinSi
				
                Si bomba1Activa Entonces
                    Escribir "Bomba 1: ENCENDIDA"
                Sino
                    Escribir "Bomba 1: APAGADA"
                FinSi
				
                Si bomba2Activa Entonces
                    Escribir "Bomba 2: ENCENDIDA"
                Sino
                    Escribir "Bomba 2: APAGADA"
                FinSi
				
                Si buzzerActivo Entonces
                    Escribir "Buzzer: ENCENDIDO"
                Sino
                    Escribir "Buzzer: APAGADO"
                FinSi
				
                Si ventiladorActivo Entonces
                    Escribir "Ventilador: ENCENDIDO"
                Sino
                    Escribir "Ventilador: APAGADO"
                FinSi
				
            2:
                ventiladorActivo <- NO ventiladorActivo
				
                Si ventiladorActivo Entonces
                    Escribir "Ventilador: ENCENDIDO"
                Sino
                    Escribir "Ventilador: APAGADO"
                FinSi
				
            3:
                Escribir "Sistema finalizado."
				
            De Otro Modo:
                Escribir "Opcion incorrecta."
				
        FinSegun
		
    Hasta Que opcion = 3
	
FinAlgoritmo
