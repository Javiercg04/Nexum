# 🧟 PGV — Supervivencia por rondas contra zombies

> Portfolio personal de **Javier Calvo Gómez** dentro del proyecto de equipo PGV.

PGV es un videojuego de supervivencia por rondas: el jugador resiste oleadas de zombies cada vez más numerosas y peligrosas, consigue armas y objetos de cofres y del loot de los enemigos, y suma puntuación mientras aguanta con vida.

Este README recoge **mi parte del desarrollo**. El proyecto es un trabajo en equipo y al final están los créditos del resto de compañeros.

---

## 👋 Sobre mí

Soy **Javier Calvo Gómez**, Ingeniero Informático. En PGV me he encargado sobre todo del **núcleo jugable**: qué enemigos aparecen, cuándo, por dónde y cómo se mueven hacia el jugador. Es decir, el sistema que convierte el mapa en una partida por rondas.

---

## 🛠️ Mi aportación

| Área | Estado |
|---|---|
| Lógica del juego (rondas, enemigos por ronda, tipo de enemigos por ronda) | ✅ |
| IA de movimiento de los enemigos | ✅ |
| Spawn de enemigos | ✅ |
| Rutas de spawn | ✅ |
| Tutorial | ✅ |

### 🔁 Lógica del juego: sistema de rondas
El ciclo principal de la partida:
- **Progresión por rondas**: cada ronda empieza, se juega y termina, y la dificultad sube en la siguiente.
- **Enemigos por ronda**: el número de zombies crece según avanza la partida.
- **Tipo de enemigos por ronda**: según la ronda cambia qué enemigos aparecen, así que más adelante surgen amenazas nuevas.

### 🧠 IA de movimiento
Lo que decide cómo se mueven los zombies por el mapa para **perseguir al jugador** y llegar hasta él, de forma que la presión sea constante durante cada ronda.

### 🧟 Spawn de enemigos
El sistema que genera a los enemigos durante la partida, conectado con la lógica de rondas para respetar cuántos y de qué tipo tienen que aparecer.

### 🗺️ Rutas de spawn
Los puntos y recorridos de aparición. Sirven para que los enemigos entren al mapa por zonas concretas y no aparezcan de golpe encima del jugador.

### 🎓 Tutorial
La introducción para jugadores nuevos, que enseña lo básico antes de empezar las rondas.

---

## 🎮 Cómo encaja todo

```
 Lógica de rondas ──► ¿Cuántos y qué tipo de enemigos?
        │
        ▼
 Spawn de enemigos ──► ¿Por dónde aparecen? ──► Rutas de spawn
        │
        ▼
 IA de movimiento ──► Persecución del jugador
        │
        ▼
 Ronda superada ──► Siguiente ronda (más difícil)
```

---

## 👥 Equipo

| Miembro | Responsabilidades |
|---|---|
| **Javier Calvo Gómez** (yo) | Lógica de rondas, IA de movimiento, spawn de enemigos, rutas de spawn, tutorial |
| Jorge Ródenas Samaniego | Sistema de disparo, diversidad de armas, sistema de puntuación |
| Juan Carlos Vílchez Muñoz | Diversidad de enemigos, cámara que atraviesa paredes, pulido del mapa, interfaz |
| Martin Barreto Calzadilla | Logros, volumen, controles, sonidos |
| Germán Álvarez Gavilán | Cofres y generación de objetos, diversidad de objetos, loot de enemigos |

