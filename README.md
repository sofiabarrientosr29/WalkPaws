# WalkPaws_User

App iOS en SwiftUI con Supabase.

```
WalkPaws/
├── App/            Entrada, sesión y vista raíz
├── Core/           Cliente de Supabase y utilidades
├── Models/         Datos (Profile, Shelter, Dog, Walk, reseñas y follows)
├── Requests/       Llamadas a Supabase
├── DesignSystem/   Colores, fuentes y componentes reutilizables
├── Features/       Pantallas: Auth, Main, Home, Search, ShelterDetail, Dogs, Walk, Reviews, Profile
└── Resources/      Imágenes, fuentes y pantalla de carga
```

Las carpetas son grupos de Xcode: crea y mueve los archivos desde Xcode para que el proyecto los encuentre.

El estilo dibujado está en `DesignSystem/Theme/SketchStyle.swift` y las ilustraciones en `Assets.xcassets/Doodles`.

`supabase/permisos_social.sql` contiene los permisos de usuarios y reseñas, ya aplicados en Supabase.

`supabase/perros_y_paseos.sql` contiene las tablas y funciones de perros y paseos, ya aplicadas. El radio (200 m) y los puntos están también en `Models/Walk.swift`: si cambias uno, cambia el otro.

`supabase/donar_puntos.sql` contiene las donaciones de puntos, ya aplicadas. No hay dinero real.

`supabase/foto_perfil.sql` contiene la foto de perfil privada, ya aplicada.

`supabase/proteger_tipo_cuenta.sql` impide cambiar el tipo de cuenta desde la app, ya aplicado.
