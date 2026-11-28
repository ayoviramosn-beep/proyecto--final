/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package invernaderointeligente;

/**
 *
 * @author Administrador
 */


import java.util.Scanner;

public class InvernaderoInteligente {

    // CALIBRACION DE SENSORES
    static final int SUELO_SECO = 3800;
    static final int SUELO_HUMEDO = 2601;
    static final int AGUA_MINIMA = 1500;

    // ESTADOS DE LOS COMPONENTES
    static boolean bomba1Activa = false;
    static boolean bomba2Activa = false;
    static boolean ventiladorActivo = false;
    static boolean buzzerActivo = false;

    // CALCULAR HUMEDAD DEL SUELO
    public static int calcularHumedad(int lectura) {

        int porcentaje = (lectura - SUELO_SECO) * 100
                / (SUELO_HUMEDO - SUELO_SECO);

        return Math.max(0, Math.min(100, porcentaje));
    }

    // CONTROL DE LAS BOMBAS
    public static void controlarBombas(
            int sueloRaw1, int sueloRaw2, boolean hayAgua) {

        if (!hayAgua) {

            bomba1Activa = false;
            bomba2Activa = false;

        } else {

            if (sueloRaw1 >= SUELO_SECO) {
                bomba1Activa = true;
            }

            if (sueloRaw1 <= SUELO_HUMEDO) {
                bomba1Activa = false;
            }

            if (sueloRaw2 >= SUELO_SECO) {
                bomba2Activa = true;
            }

            if (sueloRaw2 <= SUELO_HUMEDO) {
                bomba2Activa = false;
            }
        }
    }

    // CONTROL DEL BUZZER
    public static void controlarBuzzer(int sueloRaw1, int sueloRaw2) {

        buzzerActivo = sueloRaw1 >= SUELO_SECO
                || sueloRaw2 >= SUELO_SECO;
    }

    // CONTROL DEL VENTILADOR
    public static void controlarVentilador() {

        ventiladorActivo = !ventiladorActivo;
    }

    // MOSTRAR ESTADO DE LOS COMPONENTES
    public static void mostrarResultados(
            int sueloRaw1,
            int sueloRaw2,
            int aguaRaw,
            int humedadSuelo1,
            int humedadSuelo2,
            boolean hayAgua) {

        System.out.println("\n==================================");
        System.out.println("       INVERNADERO INTELIGENTE");
        System.out.println("==================================");

        System.out.println("\nLECTURAS DE LOS SENSORES");

        System.out.println("Suelo 1: " + sueloRaw1);
        System.out.println("Humedad 1: " + humedadSuelo1 + "%");

        System.out.println("Suelo 2: " + sueloRaw2);
        System.out.println("Humedad 2: " + humedadSuelo2 + "%");

        System.out.println("Nivel de agua: " + aguaRaw);

        System.out.println("\nESTADO DEL SISTEMA");

        System.out.println("Agua detectada: "
                + (hayAgua ? "SI" : "NO"));

        System.out.println("Bomba 1: "
                + (bomba1Activa ? "ENCENDIDA" : "APAGADA"));

        System.out.println("Bomba 2: "
                + (bomba2Activa ? "ENCENDIDA" : "APAGADA"));

        System.out.println("Ventilador: "
                + (ventiladorActivo ? "ENCENDIDO" : "APAGADO"));

        System.out.println("Buzzer: "
                + (buzzerActivo ? "ENCENDIDO" : "APAGADO"));

        System.out.println("==================================");
    }

    // LEER LOS VALORES DE LOS SENSORES
    public static void leerSensores(Scanner entrada) {

        System.out.print("\nIngrese lectura del sensor de suelo 1: ");
        int sueloRaw1 = entrada.nextInt();

        System.out.print("Ingrese lectura del sensor de suelo 2: ");
        int sueloRaw2 = entrada.nextInt();

        System.out.print("Ingrese lectura del sensor de agua: ");
        int aguaRaw = entrada.nextInt();

        int humedadSuelo1 = calcularHumedad(sueloRaw1);
        int humedadSuelo2 = calcularHumedad(sueloRaw2);

        boolean hayAgua = aguaRaw >= AGUA_MINIMA;

        controlarBombas(sueloRaw1, sueloRaw2, hayAgua);

        controlarBuzzer(sueloRaw1, sueloRaw2);

        mostrarResultados(
                sueloRaw1,
                sueloRaw2,
                aguaRaw,
                humedadSuelo1,
                humedadSuelo2,
                hayAgua
        );
    }

    // PROGRAMA PRINCIPAL
    public static void main(String[] args) {

        Scanner entrada = new Scanner(System.in);

        int opcion;

        do {

            System.out.println("\n==================================");
            System.out.println("       INVERNADERO INTELIGENTE");
            System.out.println("==================================");
            System.out.println("1. Leer sensores");
            System.out.println("2. Controlar ventilador");
            System.out.println("3. Mostrar estado del sistema");
            System.out.println("4. Salir");
            System.out.println("==================================");

            System.out.print("Seleccione una opcion: ");
            opcion = entrada.nextInt();

            switch (opcion) {

                case 1:

                    leerSensores(entrada);

                    break;

                case 2:

                    controlarVentilador();

                    System.out.println("\nVentilador: "
                            + (ventiladorActivo
                            ? "ENCENDIDO" : "APAGADO"));

                    break;

                case 3:

                    System.out.println("\nEstado actual del sistema");

                    System.out.println("Bomba 1: "
                            + (bomba1Activa ? "ENCENDIDA" : "APAGADA"));

                    System.out.println("Bomba 2: "
                            + (bomba2Activa ? "ENCENDIDA" : "APAGADA"));

                    System.out.println("Ventilador: "
                            + (ventiladorActivo ? "ENCENDIDO" : "APAGADO"));

                    System.out.println("Buzzer: "
                            + (buzzerActivo ? "ENCENDIDO" : "APAGADO"));

                    break;

                case 4:

                    System.out.println("\nSistema finalizado.");

                    break;

                default:

                    System.out.println("\nOpcion incorrecta.");

                    break;
            }

        } while (opcion != 4);

        entrada.close();
    }
}
