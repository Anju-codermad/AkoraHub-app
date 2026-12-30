-- ============================================================
-- AkoraHub - Diagnostic Phase 318 : "Gel Sol" introuvable (phase317 a
-- renvoyé 0 ligne) + "Flacon PET 1 L" à 0 Ar
-- À exécuter une seule fois : Supabase Dashboard -> SQL Editor -> New query
--
-- Juste des SELECT (aucune modification) — envoyez-moi les résultats
-- des 3 requêtes pour que je puisse corriger avec certitude, plutôt que
-- de deviner (le 1er correctif "Gel Sol Universel" n'a trouvé aucune
-- ligne : soit le nom exact est différent, soit le produit n'existe pas
-- tel quel dans la table `products`).
-- ============================================================

-- 1) Tous les produits dont le nom contient "sol" ou "gel" (recherche
-- plus large que "gel sol universel" exact).
select id, name, category, price_detail, price_gros
from public.products
where name ilike '%sol%' or name ilike '%gel%'
order by name;

-- 2) Fiche complète de "Flacon PET 1 L" (prix produit).
select id, name, category, price_detail, price_gros, stock_quantity
from public.products
where name ilike '%flacon%1%l%' or name ilike '%flacon pet 1%';

-- 3) Ses variantes éventuelles (si ce produit utilise le système
-- Format x Parfum, le vrai prix peut être là plutôt que dans products).
select pv.id, p.name as product_name, pv.price_detail, pv.price_gros,
       f.name as format_name, pv.stock_quantity
from public.product_variants pv
join public.products p on p.id = pv.product_id
where p.name ilike '%flacon%1%l%' or p.name ilike '%flacon pet 1%';
