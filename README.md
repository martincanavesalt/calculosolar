# Calculadora solar Ecoenergy

Calculadora pública (`index.html`) con captura de leads en Supabase y panel admin (`?admin` al final de la URL).

## Seguridad (hacelo antes o después del merge, el cotizador funciona igual)
Corré `supabase/seguridad_leads.sql` en Supabase y creá tu usuario: las instrucciones están al principio del archivo.
Hasta entonces, la tabla de leads sigue legible con la clave pública.

## Google Ads
Completá el bloque `TRACKING` al principio de `index.html` con el ID de Google Ads y las etiquetas de conversión.
Se mide: el lead (nombre y celular) y los clics en WhatsApp o teléfono.

## Dominio
Se sirve en `calculadora.ecoenergyarg.com` (archivo `CNAME`). Antes del merge:
1. En el DNS de ecoenergyarg.com: registro CNAME `calculadora` → `martincanavesalt.github.io`.
2. Después del merge, en GitHub > Settings > Pages, tildar *Enforce HTTPS* cuando esté disponible.

Si se mergea sin el registro DNS, la calculadora deja de abrir hasta que se cargue.

`cotizador.html`, `cotizadorT.html`, `p.html` e `index_sinpanel.html` son internos y tienen `noindex`, pero siguen siendo públicos mientras estén en este repo.
