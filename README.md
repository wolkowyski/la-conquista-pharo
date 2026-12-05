# La Conquista

[![CI](https://github.com/wolkowyski/la-conquista-pharo/actions/workflows/ci.yml/badge.svg)](https://github.com/wolkowyski/la-conquista-pharo/actions/workflows/ci.yml)
![Pharo 9](https://img.shields.io/badge/Pharo-9.0-3E9FDA)
![Smalltalk](https://img.shields.io/badge/lenguaje-Smalltalk-orange)
![Paradigma](https://img.shields.io/badge/paradigma-orientado%20a%20objetos-6f42c1)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Juego de preguntas por turnos en el que los jugadores conquistan territorio ganando duelos contra reloj. Escrito en **Pharo 9 (Smalltalk)** como Trabajo Práctico Integrador de *Paradigmas de Programación* (UTN FRRe, 2024).

**Grupo Los Imaginadores** · [Braian Wolkowyski](https://github.com/wolkowyski)

**[⬇ Descargar para Windows](https://github.com/wolkowyski/la-conquista-pharo/releases/latest)**: descomprimí el zip y hacé doble clic en `Jugar.bat`. Pharo viene incluido, no hay nada que instalar.

<p align="center">
  <img src="screenshots/main-menu.png" width="49%" alt="Menú principal">
  <img src="screenshots/instructions.png" width="49%" alt="Ventana de instrucciones">
</p>

## Cómo se juega

- El tablero tiene **16 jugadores** y cada uno arranca en una casilla con un **tema** (Matemáticas, Historia Argentina, Física, Cine Argentino…).
- En cada turno un jugador al azar es el **retador** y elige un rival en una casilla vecina (arriba, abajo, izquierda o derecha de cualquier casilla suya).
- El duelo usa preguntas del **tema del defensor**. Los dos responden por turnos escribiendo el número de la opción.
- Cada uno empieza el duelo con un **reloj de 45 segundos**. Se le descuenta el tiempo que tarda en responder, y una respuesta incorrecta le resta **5 segundos más**.
- Pierde el primero que se queda sin tiempo. El ganador se lleva **todas las casillas del perdedor y su tema**, y el perdedor queda eliminado.
- El ganador de cada **décimo duelo** obtiene una ventaja: **3 errores sin penalización**.
- Después del duelo, el ganador puede retar a otro vecino o pasar el turno a un jugador al azar.

El juego corre dentro del entorno de Pharo. Un menú hecho con Morphic (iniciar, configuración, instrucciones, sobre nosotros, salir) abre la partida; los duelos se juegan con cuadros de diálogo y los resultados se ven en el **Transcript**.

### Así se ve un duelo

Salida real del Transcript (recortada) de un duelo jugado con la versión de Windows y respuestas automáticas (siempre la opción 2):

```text
Duelo número: 1
El jugador 9 puede desafiar a:
1) Jugador 5
2) Jugador 13
3) Jugador 10
Duelo iniciado entre el jugador 9 y el jugador 5
El tema a defender es: Literatura Argentina
Turno del jugador 9:
Pregunta: ¿Qué género literario caracteriza a Borges?
1) Realismo mágico
2) Fantasía
3) Ensayo y cuento
4) Poesía romántica
¡Incorrecto! La respuesta correcta era: 3
Se restan 5 segundos al jugador 9
Tiempo restante del jugador 9: 40 segundos
...
El jugador 9 se quedó sin tiempo. El jugador 5 gana el duelo.
El jugador 5 ganó el duelo y tomó el territorio del jugador 9
Territorio actual del jugador 5: an OrderedCollection(#(2 1) #(3 1))
El jugador 5 ahora posee el tema: Biología
El jugador 5 puede:
1) Retar a otro jugador cercano
2) Pasar el turno
```

## Diseño

```mermaid
classDiagram
    class Tablero {
        grilla
        listaJugadores
        contadorDuelos
        iniciarDuelo()
        jugadoresCercanosPara(jugador)
        realizarDueloEntre(ganador, perdedor)
    }
    class Casilla {
        jugador
        posx
        posy
    }
    class Jugador {
        idjugador
        estado
        territorio
        tema
        tiempoRestante
        ganoDueloextra
        ganarTerritorio(perdedor)
    }
    class Tema {
        id
        nombre
        preguntas
        cargarPreguntasDesdeArchivo(archivo)
    }
    class Pregunta {
        enunciado
        opciones
        correcta
    }
    class Duelo {
        atacante
        defensor
    }
    class WelcomeInterface {
        open()
        startGame()
        showInstructions()
        showAbout()
    }
    class MyProgressBarMorph {
        updateProgress(valor)
    }
    Tablero "1" *-- "16" Casilla : grilla
    Tablero "1" o-- "16" Jugador : listaJugadores
    Casilla --> Jugador : ocupada por
    Jugador --> Tema : defiende
    Tema "1" *-- "*" Pregunta
    Duelo --> Jugador : atacante / defensor
    WelcomeInterface ..> Tablero : crea
    WelcomeInterface ..> MyProgressBarMorph : pantalla de carga
```

`Tablero` tiene la lógica del juego: arma la grilla, reparte un tema por jugador, busca los vecinos que un jugador puede desafiar y lleva el ciclo de duelos. Cada `Tema` carga sus preguntas de un archivo de texto de `temas/`: la primera línea es el nombre del tema y cada una de las demás es `pregunta;opción 1;opción 2;opción 3;opción 4;número de la opción correcta`.

## Cómo ejecutarlo

### Versión para Windows

1. Bajá `LaConquista-Windows-x64.zip` de la [última release](https://github.com/wolkowyski/la-conquista-pharo/releases/latest) y descomprimilo.
2. Doble clic en `Jugar.bat`. El menú del juego se abre dentro de Pharo.
3. Abrí el Transcript (`Ctrl+O` `Ctrl+T`) para seguir los duelos y hacé clic en **Iniciar Juego**.

El zip trae la máquina virtual oficial de Pharo 9.0.22, una imagen limpia de Pharo 9.0 con el juego cargado desde `src/` y los temas. Si abrís la máquina virtual a mano, `--interactive` va **después** del nombre de la imagen (`Pharo.exe LaConquista.image --interactive`); si no, Pharo 9 arranca sin ventana.

### Desde el código

Hace falta [Pharo Launcher](https://pharo.org/download).

1. En Pharo Launcher, creá una imagen nueva desde **Official distributions → Pharo 9.0 - 64bit** y abrila.
2. Abrí un Playground (`Ctrl+O` `Ctrl+W`) y ejecutá:

   ```smalltalk
   Metacello new
       baseline: 'LaConquista';
       repository: 'github://wolkowyski/la-conquista-pharo:main/src';
       load.
   ```

3. Copiá el contenido de [`assets/`](assets) (la carpeta `temas` y los tres `.png`) a la carpeta de la imagen. En Pharo Launcher: clic derecho sobre la imagen → **Show in folder**.
4. Abrí el Transcript (`Ctrl+O` `Ctrl+T`) e iniciá el juego desde el Playground:

   ```smalltalk
   WelcomeInterface open.
   ```

5. Clic en **Iniciar Juego** y seguí los cuadros de diálogo.

Si no querés usar Metacello, arrastrá [`fileouts/A-TRABAJOPARADIGMAS.st`](fileouts/A-TRABAJOPARADIGMAS.st) sobre la ventana de Pharo y elegí **File in** (es la versión entregada, sin las correcciones de abajo).

### Armar el zip

[`scripts/construir.sh`](scripts/construir.sh) arma el mismo zip que se publica, en Linux o WSL:

```bash
scripts/construir.sh          # deja build/LaConquista-Windows-x64.zip
```

Baja la imagen de Pharo 9.0 y la máquina virtual 9.0.22 con su SHA-256 verificado, carga `src/` con Metacello, corre las pruebas, guarda la imagen con el menú abierto y empaqueta la versión de Windows.

## Pruebas

Diez pruebas SUnit en [`src/A-TRABAJOPARADIGMAS-Tests/`](src/A-TRABAJOPARADIGMAS-Tests):

- **`TableroTest`**: 16 jugadores con temas distintos, cada casilla con su dueño, vecinos de una esquina (2), de un borde (3) y del centro (4), qué pasa al ganar un duelo (casillas, tema, eliminación) y cómo crecen los vecinos con el territorio. También que cancelar un diálogo o escribir algo que no es un número no rompa el juego.
- **`JugadorTest`**: estado inicial y la ventaja de los 3 errores.
- **`TemaTest`**: los 16 temas del tablero se cargan, y cada pregunta tiene 4 opciones y una respuesta correcta entre 1 y 4.

En cada push y PR, GitHub Actions arma el zip con `scripts/construir.sh` (que corre las pruebas) y después lo abre en Windows: comprueba que la imagen tenga el menú de 800×600 y los 16 temas, y juega un turno cancelando los diálogos. Un tag `v*` publica el zip en una release borrador con `SHA256SUMS.txt`.

## Estructura

| Ruta | Contenido |
|---|---|
| [`src/`](src) | El paquete `A-TRABAJOPARADIGMAS` en formato Tonel, sus pruebas y la baseline de Metacello |
| [`fileouts/`](fileouts) | Los file-outs `.st` originales de la entrega. `Temas.st` es un prototipo anterior del sistema de preguntas |
| [`assets/temas/`](assets/temas) | Bancos de preguntas: 16 temas de unas 20 preguntas cada uno (los archivos 17 a 64 los repiten, pensados para un tablero de 8×8) |
| [`assets/*.png`](assets) | Fondos del menú principal, de las instrucciones y de "Sobre nosotros" |
| [`scripts/`](scripts) | El script que arma el zip y los archivos que van en él (`Jugar.bat`, `LEEME.txt`) |
| [`docs/`](docs) | Los informes del proyecto y los documentos del equipo |
| [`screenshots/`](screenshots) | Capturas de este README |

## Documentación

- [`docs/propuesta.pdf`](docs/propuesta.pdf): primera entrega, con la propuesta del juego y sus reglas.
- [`docs/paper-final.pdf`](docs/paper-final.pdf): informe final, con las clases, sus relaciones y las conclusiones.
- [`docs/bitacora.pdf`](docs/bitacora.pdf): bitácora del equipo, con reuniones, roles y decisiones.
- [`docs/matriz-de-habilidades.pdf`](docs/matriz-de-habilidades.pdf): matriz de habilidades del equipo.

## Cambios respecto de la entrega

El juego es el que se entregó en noviembre de 2024. Lo único que cambió en el código:

- **Cancelar un cuadro de diálogo ya no rompe el juego.** Antes, cancelar o escribir algo que no era un número (por ejemplo al elegir a quién desafiar) terminaba en `#asInteger was sent to nil`. Ahora cuenta como una elección inválida, que termina el turno, o como una respuesta incorrecta.
- Se agregaron las pruebas y el script que arma el zip.

## Límites

- La propuesta original describe un **tablero de 8×8**, pero el código arma uno de **4×4 con 16 jugadores**. El botón *Configuración* guarda un tamaño que el juego no usa.
- El tablero no se dibuja: se juega con cuadros de diálogo y el Transcript.
- `Duelo` es parte del modelo pero todavía no se usa: `Tablero` lleva los duelos por su cuenta.
- La versión jugable es solo para Windows y `Pharo.exe` no está firmado, así que Windows SmartScreen puede advertir. En Linux o macOS se juega desde el código.
- Como dice la bibliografía del informe, ChatGPT ayudó a escribir los bancos de preguntas y la interfaz de Morphic.

Cátedra: Rubén Bernal. Universidad Tecnológica Nacional, Facultad Regional Resistencia.

## Licencia

[MIT](LICENSE) © 2024 Los Imaginadores.

---

Parte del portafolio de [Braian Wolkowyski](https://github.com/wolkowyski).
