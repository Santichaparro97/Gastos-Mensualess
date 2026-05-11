# Convivio — Gastos compartidos

App web de una sola página para llevar los gastos compartidos de una pareja. Persiste los datos en Supabase para que ambos usuarios vean los mismos gastos en tiempo real desde cualquier dispositivo.

## Setup en Supabase (obligatorio antes de usar)

La app guarda todo en una tabla `agenda_data`. Antes de abrirla, ejecutá este SQL en el **SQL Editor** de Supabase:

```sql
create table if not exists public.agenda_data (
  user_key   text primary key,
  data       jsonb not null,
  updated_at timestamptz not null default now()
);

-- Habilitamos RLS y dejamos acceso anónimo (proyecto compartido entre 2 personas).
alter table public.agenda_data enable row level security;

create policy "anon read"   on public.agenda_data for select using (true);
create policy "anon insert" on public.agenda_data for insert with check (true);
create policy "anon update" on public.agenda_data for update using (true) with check (true);

-- Habilitar Realtime para sincronización en vivo
alter publication supabase_realtime add table public.agenda_data;
```

> **Nota:** la app usa la clave `user_key = 'convivio-shared'`, por lo que ambos usuarios comparten la misma fila.

## Cómo abrirla

⚠️ **No abrir con doble clic en `index.html`.** El protocolo `file://` bloquea las conexiones a Supabase (Chrome marca cada archivo local como origen único). Tenés dos opciones:

### Localmente (rápido para probar)

Doble clic en `start.bat`. Lanza un servidor en `http://localhost:8765` y abre el navegador automáticamente. Requiere Python instalado (Windows 11 suele traerlo; si no, [python.org](https://python.org)).

### En internet (para usarla con tu pareja)

Cualquier hosting estático sirve. La forma más rápida con GitHub:

1. Crear repo en GitHub, subir estos archivos.
2. Settings → Pages → Source: `main` / `(root)`.
3. La URL queda como `https://<usuario>.github.io/<repo>/`.

También sirve Netlify, Vercel, Cloudflare Pages, o abrir directamente el `index.html` localmente.

## Archivos

- `index.html` — la app completa (HTML + CSS + JS).
- `start.bat` — lanza un servidor local para probar (necesario en Windows; el `file://` no funciona con Supabase).
- `README.md` — este archivo.
