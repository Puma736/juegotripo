# Salvando la Navidad

Prototipo 3D en Godot 4.x con GDScript y modelos GLB exportados de Tripo.

## Abrir

Abre `project.godot` desde Godot 4.x y ejecuta la escena principal. Godot importará los archivos GLB al abrir el proyecto por primera vez.

## Controles

- `WASD` o flechas: mover al niño.
- `E` o `Espacio`: interactuar con el objetivo dorado más cercano.
- `Esc`: salir.

## Recorrido incluido

1. Reparar tres luces de la plaza.
2. Recoger cuatro adornos en la calle.
3. Encontrar y reunir al reno en el parque.
4. Reparar tres piezas del trineo en el taller.
5. Encontrar la bolsa de Santa en el callejón.

El prototipo conecta plaza, calle, parque, taller y callejón en una ruta continua. El nivel del Polo Norte y el rescate final no se incluyen en esta entrega jugable.

## Nota sobre la animación

El GLB del niño es una malla única sin esqueleto ni clips de animación. El prototipo usa movimiento corporal procedural al caminar. Para animar brazos y piernas de forma independiente hace falta un personaje riggeado o una hoja de sprites 2D.
