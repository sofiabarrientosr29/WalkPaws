# Guía de desarrollo

Cómo está organizado el proyecto por dentro. La presentación está en el [README](../README.md).

## Estructura

```
WalkPaws/
├── Classes/
│   ├── WalkPawsApp.swift   Entrada de la app
│   ├── Components/         Piezas reutilizables: botones, campos, avisos, tarjetas...
│   ├── Models/             Datos, con `mapping` desde lo que devuelve Supabase
│   ├── Requests/           Llamadas a Supabase
│   ├── Screens/            Pantallas, por zonas
│   └── Utils/              Base, configuración, extensiones y managers
└── Resources/              Imágenes, fuentes, textos y pantalla de carga
```

## Pantallas

Cada pantalla tiene su carpeta en `Classes/Screens`:

- `XScreen.swift`: `XScreen` crea el ViewModel y une todo; `XView` es solo el dibujo, y recibe el estado y las acciones.
- `XState.swift`: los datos que se ven. No existe si la pantalla no guarda nada.
- `XViewModel.swift`: qué pasa al tocar algo, las peticiones y la navegación.
- `View/`: trozos que solo usa esa pantalla.

Todos los ViewModel heredan de `BaseViewModel` (`push`, `pop`, `showAlert`) y todas las pantallas se envuelven en `BaseScreen`, que enseña los avisos. Los datos que comparten varias pantallas están en `Utils/Managers`. Letras y colores de los textos: `Utils/Configuration/Styles.swift`.

Las carpetas son grupos de Xcode: crea y mueve los archivos desde Xcode para que el proyecto los encuentre.

El estilo dibujado está en `Classes/Components/Sketch/SketchStyle.swift` y las ilustraciones en `Assets.xcassets/Doodles`.

## Base de datos

`supabase/permisos_social.sql` contiene los permisos de usuarios y reseñas, ya aplicados en Supabase.

`supabase/perros_y_paseos.sql` contiene las tablas y funciones de perros y paseos, ya aplicadas. El radio (200 m) y los puntos están también en `Classes/Utils/Configuration/Constants.swift`: si cambias uno, cambia el otro.

`supabase/donar_puntos.sql` contiene las donaciones de puntos, ya aplicadas. No hay dinero real.

`supabase/foto_perfil.sql` contiene la foto de perfil, ya aplicada.

`supabase/portada_perfil.sql` contiene la portada del perfil, ya aplicada.

`supabase/publicaciones.sql` contiene las publicaciones de Social, sus fotos y el recorrido de los paseos, ya aplicado.

`supabase/foto_en_publicaciones.sql` deja ver la foto de perfil a otros usuarios con sesión, ya aplicado.

`supabase/paseos_publicos.sql` contiene la opción de hacer públicos los paseos, desactivada por defecto, ya aplicada.

`supabase/proteger_tipo_cuenta.sql` impide cambiar el tipo de cuenta desde la app, ya aplicado.

`supabase/funciones_sociales.sql` contiene me gusta, comentarios, seguidores, favoritos, bio y operaciones de los perros, ya aplicado.

`supabase/cuentas_refugio.sql` contiene las cuentas de refugio, sus permisos, los cobros ficticios y las facturas, ya aplicado.

`supabase/visitas.sql` contiene el calendario: las visitas que propone un usuario y responde el refugio, ya aplicado.

`supabase/videos_en_publicaciones.sql` permite subir vídeos a las publicaciones, ya aplicado.

`supabase/mensajes_y_donantes.sql` contiene los mensajes entre una persona y un refugio al que sigue, los seguidores de un refugio y quién dona a sus perros, ya aplicado.

`supabase/conversaciones_y_reportes.sql` contiene las conversaciones entre dos cuentas cualquiera (con solicitud previa, visto, fotos y vídeos), los bloqueos, los reportes y las listas de seguidores. Ya aplicado. La cabecera explica cómo nombrar a un administrador, que revisa los reportes en Perfil > Reportes.

`supabase/visitas_y_bloqueos.sql` impide proponer visitas entre cuentas bloqueadas, ya aplicado. Las visitas que ya existían no cambian.

`supabase/datos_ejemplo.sql`, `supabase/fotos_perros_ejemplo.sql`, `supabase/mas_fotos_perros_ejemplo.sql` y `supabase/datos_rescue_dogs.sql` contienen datos y fotos inventados. **Bórralos antes de publicar la app**: la cabecera del primero y la del último explican cómo.

## Previews

El código va con 2 espacios de sangría. Cada archivo con una vista termina con su `#Preview`. Los datos inventados están en `Classes/Utils/Preview/PreviewData.swift` y `PreviewBox` pone el fondo y los márgenes de la app a un componente suelto.

## Textos

La letra siempre sale de `Styles`, nunca de `.font(Fonts…)` en la vista. Si cambia el tamaño o el color, se ajusta ahí mismo sin crear otro estilo: `.style(Styles.button.size(17).color(Colors.beis))`.

## Peticiones

Todas las peticiones heredan de `Request`, y esta de `BaseRequest` (`Classes/Utils/Request`). `BaseRequest` hace la llamada, renueva la sesión si ha caducado y convierte cualquier fallo en un `AppError`. Los errores del servidor con su texto están en `ErrorCode`. En los ViewModel se enseñan con `showError`.

## Logo

`Classes/Components/Images/DogLogo.swift` dibuja el logo con los ojos cerrados, abiertos o guiñando uno. Lo usan la cabecera y la pantalla de carga; el icono de la app es una imagen con el mismo dibujo.

## Iconos

No se usan los iconos del sistema (`Image(systemName:)`): los propios están en `Assets.xcassets/Icons`, en SVG y de un solo color. Se usan con `Image(.icnHeart).iconSize(20)` y el color se pone con `foregroundStyle`. Para añadir uno, arrastra el SVG a esa carpeta y pon *Render As: Template Image*.

## Notificaciones

La campana reúne los avisos que calcula `Classes/Utils/Managers/NoticeManager.swift` con lo que ya hay en Supabase; lo leído se guarda en cada iPhone. Solo el recordatorio del día antes de una visita (`Classes/Utils/Managers/ReminderManager.swift`) llega con la app cerrada. Para que lleguen los demás hacen falta notificaciones push de Apple y un servidor.

## Cuentas de refugio

Quien se registra como refugio envía sus datos, el CIF y un documento. La cuenta no se activa hasta que alguien la aprueba desde el editor SQL de Supabase:

```sql
select user_id, name, cif, city, document_path from public.shelter_requests where status = 'pending';
select public.approve_shelter('user_id');
select public.reject_shelter('user_id', 'Motivo que verá en la app');
```

El documento está en Storage, en `shelter-documents`. Al completar una operación, el refugio la cobra de forma ficticia (1 punto = 1 € simbólico) y tiene 15 días para subir la factura. Si no lo hace, deja de recibir donaciones. Para rechazar una factura: `select public.reject_invoice('id', 'Motivo');`.

## Idiomas

La app está en español, francés, alemán e inglés. Las traducciones están en `WalkPaws/Resources/Localizable.xcstrings` (se editan desde Xcode). Para un texto nuevo, añade ahí una clave en inglés (`my_dogs`) con sus cuatro traducciones y úsala como `Text(.myDogs)`; Xcode crea el nombre al compilar. Donde haga falta un `String`, `tr(.myDogs)`. Lo que no se traduce va con `Text(verbatim:)`. Los textos de Supabase no se traducen.
