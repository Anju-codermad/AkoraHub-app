-- ============================================================
-- AkoraHub - Patch Phase 316 : ajout des conditionnements "Seau"
-- À exécuter une seule fois : Supabase Dashboard -> SQL Editor -> New query
--
-- Demande explicite (18/12) : compléter la liste des contenants et
-- ajouter les emballages "Seau" — mêmes tailles usuelles que les
-- Bidon/Sac/Fût déjà présents (voir phase4_schema.sql et phase172).
-- `base_unit_quantity` = multiplicateur appliqué au prix de base du
-- produit (ex. Seau 25 kg -> 25, si le produit est tarifé au kg) —
-- reste éditable ensuite côté app, comme pour tous les autres formats.
-- ============================================================

insert into public.formats (name, base_unit_quantity) values
  ('Seau 1 kg', 1),
  ('Seau 5 kg', 5),
  ('Seau 10 kg', 10),
  ('Seau 15 kg', 15),
  ('Seau 20 kg', 20),
  ('Seau 25 kg', 25),
  ('Seau 10 L', 10),
  ('Seau 20 L', 20),
  ('Seau 25 L', 25)
on conflict (name) do update set base_unit_quantity = excluded.base_unit_quantity;
