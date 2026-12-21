-- Seguridad de la tabla "leads" del cotizador
-- ------------------------------------------------------------------
-- Problema: la clave pública del cotizador (la que está en index.html) hoy permite LEER todos
-- los leads (nombres y celulares de tus clientes). Cualquiera que abra el código de la página
-- puede descargarlos. La contraseña del panel admin estaba escrita en el mismo archivo.
--
-- Qué hace este script:
--   1. Activa la seguridad por filas (RLS): con la clave pública ya no se puede leer ni tocar la tabla.
--   2. Crea dos funciones que el cotizador usa para guardar y completar un lead, sin poder leer nada.
--   3. Deja leer la tabla solo a usuarios logueados (el panel admin).
--
-- Cómo usarlo:
--   a) Supabase > SQL Editor > New query > pegá todo esto > Run.
--   b) Supabase > Authentication > Users > Add user: creá tu usuario (email y contraseña).
--      Con ese email y contraseña entrás al panel (calculadora con ?admin al final de la URL).
--   c) Supabase > Authentication > Sign In / Providers: desactivá "Allow new users to sign up"
--      para que nadie más pueda crearse un usuario.
-- ------------------------------------------------------------------

alter table public.leads enable row level security;

-- Sacar las políticas abiertas anteriores
drop policy if exists "insert publico" on public.leads;
drop policy if exists "lectura publica anon" on public.leads;
drop policy if exists "leads_lectura_admin" on public.leads;

-- Solo usuarios logueados pueden leer
create policy "leads_lectura_admin" on public.leads
  for select to authenticated using (true);

-- La clave pública no tiene acceso directo a la tabla
revoke all on public.leads from anon;

-- Guarda un lead nuevo y devuelve solo su id
create or replace function public.crear_lead(p_nombre text, p_celular text)
returns json
language plpgsql
security definer
set search_path = public
as $$
declare
  nuevo_id public.leads.id%type;
begin
  if coalesce(trim(p_nombre), '') = '' or coalesce(trim(p_celular), '') = '' then
    raise exception 'Faltan nombre o celular';
  end if;
  insert into public.leads (nombre, celular)
  values (left(trim(p_nombre), 120), left(trim(p_celular), 40))
  returning id into nuevo_id;
  return json_build_object('id', nuevo_id);
end;
$$;

-- Completa los datos del cálculo de un lead recién creado (solo durante las primeras 2 horas)
create or replace function public.actualizar_lead(
  p_id text,
  p_sistema text,
  p_paneles text,
  p_bateria text,
  p_kwh_bimestral numeric,
  p_ahorro_mensual_ars numeric,
  p_amortizacion_anos numeric
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.leads set
    sistema = left(p_sistema, 20),
    paneles = left(p_paneles, 10),
    bateria = left(p_bateria, 20),
    kwh_bimestral = p_kwh_bimestral,
    ahorro_mensual_ars = p_ahorro_mensual_ars,
    amortizacion_anos = p_amortizacion_anos
  where id::text = p_id
    and created_at > now() - interval '2 hours';
end;
$$;

revoke all on function public.crear_lead(text, text) from public;
revoke all on function public.actualizar_lead(text, text, text, text, numeric, numeric, numeric) from public;
grant execute on function public.crear_lead(text, text) to anon, authenticated;
grant execute on function public.actualizar_lead(text, text, text, text, numeric, numeric, numeric) to anon, authenticated;
