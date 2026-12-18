-- ============================================================
-- AkoraHub - Patch Phase 315 : paiement Orange Money en ligne (API
-- Orange Money WebPay, Orange Developer)
-- À exécuter une seule fois : Supabase Dashboard -> SQL Editor -> New query
-- (APRÈS phase310 et phase312)
--
-- Préparé le 17/12 après la création du compte de préproduction Orange
-- Money Madagascar. Le client choisit Orange Money sur la page de paiement
-- unique, il est redirigé vers la page sécurisée Orange Money, valide avec
-- son code, puis revient sur le site. Edge Functions : payment-orange-money
-- et orange-money-notification.
--
--   payments.provider_correlation_id : pay_token renvoyé par Orange (phase312)
--   payments.provider_transaction_ref : txnid Orange (affiché sur le reçu)
--   payments.provider_notif_token : notif_token renvoyé par Orange à la
--     création du paiement ; la notification d'Orange doit le présenter,
--     sinon elle est ignorée.
--
-- Idempotent : peut être relancé sans risque. Le paiement en ligne Orange
-- Money reste désactivé pour les clients tant qu'il n'est pas coché dans
-- Admin -> Paiements (la propriétaire peut tester avec ?om_test=1).
-- ============================================================

alter table public.payments
  add column if not exists provider_notif_token text;

create unique index if not exists payments_provider_notif_token_idx
  on public.payments (provider_notif_token) where provider_notif_token is not null;

comment on column public.payments.provider_notif_token is
  'Jeton de notification de l''opérateur (Orange Money WebPay : notif_token), phase315.';

-- Ligne de réglage Orange Money (paiement en ligne désactivé par défaut).
insert into public.payment_method_settings (method_id, enabled)
values ('orange_money', true)
on conflict (method_id) do nothing;
