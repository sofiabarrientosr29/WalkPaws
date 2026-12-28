# WalkPaws_User

App iOS en SwiftUI con Supabase.

```
WalkPaws/
├── App/            Entrada, sesión y vista raíz
├── Core/           Cliente de Supabase y utilidades
├── Models/         Datos (Profile, Shelter, Dog, Walk, reseñas y follows)
├── Requests/       Llamadas a Supabase
├── DesignSystem/   Colores, fuentes y componentes reutilizables
├── Features/       Pantallas: Auth, Main, Home, Search, ShelterDetail, Dogs, Walk, Reviews, Social, Calendar, Notices, Profile, UserProfile, ShelterArea (cuentas de refugio)
└── Resources/      Imágenes, fuentes y pantalla de carga
```

Las carpetas son grupos de Xcode: crea y mueve los archivos desde Xcode para que el proyecto los encuentre.

El estilo dibujado está en `DesignSystem/Theme/SketchStyle.swift` y las ilustraciones en `Assets.xcassets/Doodles`.

`supabase/permisos_social.sql` contiene los permisos de usuarios y reseñas, ya aplicados en Supabase.

`supabase/perros_y_paseos.sql` contiene las tablas y funciones de perros y paseos, ya aplicadas. El radio (200 m) y los puntos están también en `Models/Walk.swift`: si cambias uno, cambia el otro.

`supabase/donar_puntos.sql` contiene las donaciones de puntos, ya aplicadas. No hay dinero real.

`supabase/foto_perfil.sql` contiene la foto de perfil, ya aplicada.

`supabase/publicaciones.sql` contiene las publicaciones de Social, sus fotos y el recorrido de los paseos, ya aplicado.

`supabase/foto_en_publicaciones.sql` deja ver la foto de perfil a otros usuarios con sesión, ya aplicado.

`supabase/paseos_publicos.sql` contiene la opción de hacer públicos los paseos, desactivada por defecto, ya aplicada.

`supabase/proteger_tipo_cuenta.sql` impide cambiar el tipo de cuenta desde la app, ya aplicado.

`supabase/funciones_sociales.sql` contiene me gusta, comentarios, seguidores, favoritos, bio y operaciones de los perros, ya aplicado.

`supabase/cuentas_refugio.sql` contiene las cuentas de refugio, sus permisos, los cobros ficticios y las facturas, ya aplicado.

`supabase/visitas.sql` contiene el calendario: las visitas que propone un usuario y responde el refugio, ya aplicado.

`supabase/videos_en_publicaciones.sql` permite subir vídeos a las publicaciones, ya aplicado.

`supabase/datos_ejemplo.sql`, `supabase/fotos_perros_ejemplo.sql` y `supabase/datos_rescue_dogs.sql` contienen datos y fotos inventados. **Bórralos antes de publicar la app**: la cabecera del primero y la del último explican cómo.

## Notificaciones

La campana reúne los avisos que calcula `Features/Notices/NoticeStore.swift` con lo que ya hay en Supabase; lo leído se guarda en cada iPhone. Solo el recordatorio del día antes de una visita (`Core/VisitReminders.swift`) llega con la app cerrada. Para que lleguen los demás hacen falta notificaciones push de Apple y un servidor.

## Cuentas de refugio

Quien se registra como refugio envía sus datos, el CIF y un documento. La cuenta no se activa hasta que alguien la aprueba desde el editor SQL de Supabase:

```sql
select user_id, name, cif, city, document_path from public.shelter_requests where status = 'pending';
select public.approve_shelter('user_id');
select public.reject_shelter('user_id', 'Motivo que verá en la app');
```

El documento está en Storage, en `shelter-documents`. Al completar una operación, el refugio la cobra de forma ficticia (1 punto = 1 € simbólico) y tiene 15 días para subir la factura. Si no lo hace, deja de recibir donaciones. Para rechazar una factura: `select public.reject_invoice('id', 'Motivo');`.

## Idiomas

La app está en español, francés, alemán e inglés. Las traducciones están en `WalkPaws/Resources/Localizable.xcstrings` (se editan desde Xcode). Los textos nuevos se escriben en español: dentro de `Text("…")` se traducen solos y en el resto se usa `tr("…")`. Los textos de Supabase no se traducen.
