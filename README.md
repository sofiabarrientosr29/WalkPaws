<div align="center">

<img src="docs/images/logo.png" alt="Logo de WalkPaws" width="150">

# WalkPaws

**Pasea perros de refugio, gana puntos y ayuda a pagar sus operaciones.**

![iOS 26.2+](https://img.shields.io/badge/iOS-26.2%2B-315C4A?logo=apple&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-F18C3C?logo=swift&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-315C4A?logo=supabase&logoColor=white)
![4 idiomas](https://img.shields.io/badge/idiomas-ES%20%7C%20EN%20%7C%20FR%20%7C%20DE-F18C3C)

</div>

<p align="center">
  <img src="docs/images/inicio.png" alt="Pantalla de inicio" width="23%">
  <img src="docs/images/perro.png" alt="Ficha de un perro" width="23%">
  <img src="docs/images/social.png" alt="Publicaciones" width="23%">
  <img src="docs/images/perfil.png" alt="Perfil de una persona" width="23%">
</p>

## Qué es

WalkPaws une a las personas que quieren pasear perros con los refugios que los cuidan. Eliges un refugio, eliges un perro y sales a caminar. Cada paseo da puntos, y esos puntos se donan para las operaciones de los perros que lo necesitan.

> Proyecto en desarrollo. Los puntos y los cobros son ficticios: no se mueve dinero real.

## Funciones

**Para quien pasea**

- Buscador de refugios, perros y personas, con filtros y mapa.
- Paseos con recorrido, distancia y puntos.
- Donación de puntos a la operación de un perro, con su barra de progreso.
- Calendario para proponer visitas a un refugio.
- Publicaciones con fotos y vídeos, me gusta y comentarios.
- Mensajes con solicitud previa, confirmación de visto, fotos y vídeos.

**Para los refugios**

- Alta con revisión de la documentación.
- Gestión de los perros, con estadísticas de cada uno.
- Agenda para responder a las visitas.
- Donaciones, donantes y facturas.

**Seguridad**

- Bloqueo y reporte de cuentas, con revisión por administradores.
- Permisos comprobados en la base de datos (Row Level Security).

## Tecnología

| | |
|---|---|
| **App** | Swift y SwiftUI |
| **Arquitectura** | MVVM: `Screen`, `State` y `ViewModel` por pantalla |
| **Servidor** | Supabase: cuentas, PostgreSQL y archivos |
| **Diseño** | Estilo dibujado a mano, con iconos e ilustraciones propios |

## Estructura

```
WalkPaws/
├── Classes/
│   ├── Components/   Piezas reutilizables
│   ├── Models/       Datos
│   ├── Requests/     Llamadas a Supabase
│   ├── Screens/      Pantallas, por zonas
│   └── Utils/        Base, configuración y managers
└── Resources/        Imágenes, fuentes y textos
supabase/             Tablas, permisos y funciones
docs/                 Guía de desarrollo e imágenes
```

La [guía de desarrollo](docs/DESARROLLO.md) explica cada parte con detalle.

## Cómo abrirlo

1. Clona el repositorio y abre `WalkPaws.xcodeproj` con Xcode 26.2 o posterior.
2. Espera a que Xcode descargue los paquetes.
3. Elige un simulador de iPhone y pulsa *Run*.

## Autora

Sofía Barrientos · [@sofiabarrientosr29](https://github.com/sofiabarrientosr29)
