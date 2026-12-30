-- ============================================================
-- AkoraHub - Patch Phase 319 : "Gel Sol Universel" affiché en Ar/L
-- (corrige phase317, qui ne marchait pas)
-- À exécuter une seule fois : Supabase Dashboard -> SQL Editor -> New query
--
-- Diagnostic (30/12) : "Gel Sol Universel" existe bien (24 000 Ar,
-- catégorie Carrelage & Sols) mais c'est un produit SIMPLE, sans aucune
-- ligne dans product_variants — phase317 essayait de modifier une
-- variante qui n'existait pas, d'où le "0 rows" malgré un produit bien
-- réel. L'unité affichée dans l'app (Ar/kg, Ar/L...) vient TOUJOURS
-- d'une variante (voir lib/core/utils/price_unit.dart) : un produit
-- sans variante n'affiche donc aucune unité. On crée ici UNE variante
-- "1 L" pour ce produit, en reprenant exactement son prix et son stock
-- actuels (rien d'inventé) — comme le fait déjà chaque autre produit
-- liquide du catalogue.
-- ============================================================

insert into public.product_variants (product_id, format_id, price_detail, price_gros, stock_quantity)
select p.id,
       (select id from public.formats where name = '1 L'),
       p.price_detail,
       p.price_gros,
       p.stock_quantity
from public.products p
where p.name ilike '%gel sol universel%'
  and not exists (
    select 1 from public.product_variants pv where pv.product_id = p.id
  );

-- Vérification : doit montrer 1 ligne, format_name = '1 L', avec le
-- même prix que la fiche produit (24 000 Ar).
select pv.id, p.name as product_name, pv.price_detail, pv.price_gros,
       f.name as format_name, pv.stock_quantity
from public.product_variants pv
join public.products p on p.id = pv.product_id
left join public.formats f on f.id = pv.format_id
where p.name ilike '%gel sol universel%';
