-- ============================================================
-- AkoraHub - Patch Phase 317 : afficher "Gel Sol Universel" en Ar/L
-- À exécuter une seule fois : Supabase Dashboard -> SQL Editor -> New query
--
-- Demande explicite (19/12) : le prix de "Gel Sol Universel" (24 000 Ar)
-- s'affiche sans unité claire ("/pc") sur le catalogue partagé via
-- Messenger. L'unité affichée vient du format de la variante la moins
-- chère (voir lib/core/utils/price_unit.dart) : il suffit de rattacher
-- cette variante au format "1 L" (déjà présent dans la liste, voir
-- phase4_schema.sql) pour que l'app affiche automatiquement "Ar/L"
-- partout (catalogue, fiche produit, partage) — rien à changer côté
-- app.
-- ============================================================

update public.product_variants
set format_id = (select id from public.formats where name = '1 L')
where product_id in (
  select id from public.products where name ilike '%gel sol universel%'
);

-- Vérification : doit montrer le/les variante(s) de Gel Sol Universel
-- avec format_name = '1 L'.
select pv.id, p.name as product_name, pv.price_detail, f.name as format_name
from public.product_variants pv
join public.products p on p.id = pv.product_id
left join public.formats f on f.id = pv.format_id
where p.name ilike '%gel sol universel%';
