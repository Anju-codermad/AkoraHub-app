-- ============================================================
-- AkoraHub - Patch Phase 314 : analyses de laboratoire (page
-- groupe-akora.com/analyses.html) + réglage des prix depuis l'admin
-- À exécuter une seule fois : Supabase Dashboard -> SQL Editor -> New query
-- (APRÈS phase217_patch_water_diagnostic_pricing.sql)
--
-- Demande du 01/12 : Akora propose des analyses de laboratoire en tant
-- que prestataire (laboratoires agréés partenaires, non nommés sur le
-- site). Les prix doivent pouvoir changer depuis l'admin :
--   1. lab_analysis_offers : formules d'analyses (eau de loisirs,
--      aliments, épices & export, cosmétiques…). Prix vide = « Tarif à
--      venir » sur le site, à renseigner plus tard dans l'admin.
--   2. lab_settings : réglages chiffrés (prix du flacon stérile, jusqu'ici
--      écrit en dur à 24 000 Ar dans le trigger de phase217).
--   3. water_analysis_packs : + description et ordre d'affichage, pour
--      modifier les packs eau (prix et texte) depuis l'admin.
--   4. water_analysis_tests : + ordre d'affichage (prix déjà modifiables).
-- Les demandes d'analyses utilisent la table existante
-- website_service_requests (service_slug « analyse-… ») : elles
-- apparaissent dans Admin -> Demandes de service, comme les autres.
--
-- Idempotent : peut être relancé sans risque.
-- ============================================================

-- 1) Formules d'analyses
create table if not exists public.lab_analysis_offers (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  title text not null,
  audience text,
  description text,
  analyses text,
  price numeric(14, 2),
  price_label text,
  delay text,
  active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists lab_analysis_offers_updated_at on public.lab_analysis_offers;
create trigger lab_analysis_offers_updated_at
  before update on public.lab_analysis_offers
  for each row execute function public.set_updated_at();

alter table public.lab_analysis_offers enable row level security;

drop policy if exists "lab_analysis_offers_select_active" on public.lab_analysis_offers;
create policy "lab_analysis_offers_select_active" on public.lab_analysis_offers
  for select using (active or public.current_role_is_staff());

drop policy if exists "lab_analysis_offers_write_staff" on public.lab_analysis_offers;
create policy "lab_analysis_offers_write_staff" on public.lab_analysis_offers
  for all using (public.current_role_is_staff()) with check (public.current_role_is_staff());

insert into public.lab_analysis_offers (slug, title, audience, description, analyses, delay, sort_order) values
  ('eau-loisirs', 'Eau de loisirs et d''hygiène',
   'Hôtels, piscines, restaurants, industries',
   'Contrôle de la qualité de l''eau de piscine et de l''eau utilisée dans vos activités, pour protéger vos clients et votre personnel.',
   E'Analyses microbiologiques (germes, bactéries pathogènes)\nParamètres physico-chimiques (pH, chlore, turbidité…)\nRapport officiel de laboratoire agréé',
   null, 10),
  ('aliments', 'Hygiène des aliments',
   'Restaurants, traiteurs, industries agroalimentaires',
   'Vérifiez la sécurité sanitaire de vos aliments et boissons avant de les vendre ou de les servir.',
   E'Microbiologie des aliments et des boissons\nPlats préparés, produits laitiers, viandes, jus\nRapport officiel de laboratoire agréé',
   null, 20),
  ('epices-export', 'Épices et export',
   'Exportateurs, collecteurs, producteurs',
   'Préparez vos exportations : faites analyser vos épices avant l''expédition pour répondre aux exigences de vos acheteurs.',
   E'Vanille, poivre, girofle, cannelle, baies roses…\nQualité microbiologique et contaminants\nRapport officiel pour vos dossiers d''export',
   null, 30),
  ('cosmetiques', 'Cosmétiques',
   'Fabricants de savons, crèmes, huiles et shampoings',
   'Des produits sûrs : vérifiez l''absence de contamination, d''allergènes et de métaux lourds avant la mise sur le marché.',
   E'Contrôle microbiologique\nAllergènes et métaux lourds\nRapport officiel de laboratoire agréé',
   null, 40)
on conflict (slug) do nothing;

-- 2) Réglages chiffrés (prix du flacon stérile pour la microbiologie de l'eau)
create table if not exists public.lab_settings (
  key text primary key,
  label text not null,
  value numeric not null
);

alter table public.lab_settings enable row level security;

drop policy if exists "lab_settings_select_all" on public.lab_settings;
create policy "lab_settings_select_all" on public.lab_settings for select using (true);

drop policy if exists "lab_settings_write_staff" on public.lab_settings;
create policy "lab_settings_write_staff" on public.lab_settings
  for all using (public.current_role_is_staff()) with check (public.current_role_is_staff());

insert into public.lab_settings (key, label, value)
values ('flacon_sterile', 'Flacon stérile (analyse microbiologique de l''eau)', 24000)
on conflict (key) do nothing;

-- 3) Packs eau : description + ordre, modifiables depuis l'admin
alter table public.water_analysis_packs
  add column if not exists description text,
  add column if not exists sort_order integer not null default 0;

update public.water_analysis_packs set description = 'pH, Turbidité, Couleur, Odeur, Conductivité, MES, TEST 3GERMES (microbiologie) + flacon — particuliers & familles.', sort_order = 10
 where slug = 'eau_de_boisson' and description is null;
update public.water_analysis_packs set description = 'Tous paramètres organoleptiques, Fer, Manganèse, Nitrate, Nitrite, TEST 3GERMES complet, Arsenic + Cyanure — puits & forages.', sort_order = 20
 where slug = 'forage_complet' and description is null;
update public.water_analysis_packs set description = 'Analyse complète, rapport conforme OMS, certificat de potabilité, suivi 3 mois — ONG, mairies, écoles, santé.', sort_order = 30
 where slug = 'ong_communaute' and description is null;

-- 4) Analyses eau à la carte : ordre d'affichage
alter table public.water_analysis_tests
  add column if not exists sort_order integer not null default 0;

-- 5) Le contrôle du prix côté serveur (phase217) lit désormais le prix du
-- flacon dans lab_settings (24 000 Ar si le réglage est absent).
create or replace function public.enforce_water_diagnostic_pricing()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_pack_price numeric;
  v_tests_sum numeric;
  v_has_micro boolean;
  v_flacon_price numeric := coalesce(
    (select value from public.lab_settings where key = 'flacon_sterile'), 24000);
begin
  if new.service_slug is distinct from 'diagnostic-eau' then
    return new;
  end if;
  if public.current_role_is_staff() then
    return new;
  end if;

  if new.selected_pack is not null then
    select price into v_pack_price
      from public.water_analysis_packs where slug = new.selected_pack;
    new.estimated_total := v_pack_price;
  else
    select coalesce(sum(price), 0) into v_tests_sum
      from public.water_analysis_tests
      where slug = any(coalesce(new.requested_analyses, array[]::text[]));
    select exists (
      select 1 from public.water_analysis_tests
      where slug = any(coalesce(new.requested_analyses, array[]::text[]))
        and category = 'microbiologie'
    ) into v_has_micro;
    if v_has_micro then
      v_tests_sum := v_tests_sum + v_flacon_price;
    end if;
    new.estimated_total := v_tests_sum;
  end if;

  new.deposit_amount := case
    when new.estimated_total is null then null
    else round(new.estimated_total / 2)
  end;

  return new;
end;
$$;
