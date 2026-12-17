// Edge Function orange-money-notification : adresse de notification
// (notif_url) appelée par Orange Money WebPay quand un paiement est terminé
// (préparée le 17/12, voir payment-orange-money et
// phase315_patch_orange_money_webpay.sql).
//
// Corps envoyé par Orange : { "status": "SUCCESS" | "FAILED", "notif_token": "...", "txnid": "..." }
// Deux protections :
// 1. le notif_token doit être celui renvoyé par Orange à la création de ce
//    paiement (enregistré dans payments.provider_notif_token) : une
//    notification inventée ne correspond à aucun paiement ;
// 2. le contenu n'est jamais cru tel quel : le statut est toujours
//    redemandé à Orange (transactionstatus) avant d'enregistrer quoi que ce soit.
// Répond toujours 200 (une fausse notification ne mérite qu'une ligne de journal).
// "Verify JWT" désactivé : appelée par les serveurs Orange.
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

function cleanEnv(name: string): string {
  return (Deno.env.get(name) ?? "").trim();
}
const OM_BASE_URL = (cleanEnv("ORANGE_MONEY_API_BASE_URL") || "https://api.orange.com/orange-money-webpay/dev/v1")
  .replace(/\/+$/, "");
const OM_TOKEN_URL = "https://api.orange.com/oauth/v3/token";

function basicAuthHeader(): string {
  const given = cleanEnv("ORANGE_MONEY_AUTH_HEADER");
  if (given) return /^basic\s/i.test(given) ? given : `Basic ${given}`;
  return `Basic ${btoa(`${cleanEnv("ORANGE_MONEY_CLIENT_ID")}:${cleanEnv("ORANGE_MONEY_CLIENT_SECRET")}`)}`;
}

async function getOrangeToken(): Promise<string> {
  const res = await fetch(OM_TOKEN_URL, {
    method: "POST",
    headers: {
      "Authorization": basicAuthHeader(),
      "Content-Type": "application/x-www-form-urlencoded",
      "Accept": "application/json",
    },
    body: "grant_type=client_credentials",
  });
  const data = await res.json().catch(() => null);
  if (!res.ok || !data?.access_token) throw new Error(`Authentification Orange refusée (HTTP ${res.status})`);
  return String(data.access_token);
}

function orangeOrderId(paymentId: string): string {
  return `AK${paymentId.replace(/-/g, "").slice(0, 18).toUpperCase()}`;
}

const ok = () => new Response("ok", { status: 200 });

Deno.serve(async (req) => {
  try {
    const rawBody = await req.text().catch(() => "");
    let body: Record<string, unknown> = {};
    try { body = JSON.parse(rawBody); } catch (_) { /* corps non JSON */ }
    const notifToken = typeof body.notif_token === "string" ? body.notif_token.trim() : "";
    console.log("Notification Orange Money reçue :", req.method, String(body.status ?? ""), String(body.txnid ?? ""));
    if (!notifToken || notifToken.length > 200) return ok();

    const db = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
    const { data: payment } = await db
      .from("payments")
      .select("id, status, method, amount, provider_correlation_id")
      .eq("provider_notif_token", notifToken)
      .maybeSingle();
    if (!payment || payment.method !== "orange_money") {
      console.error("Notification Orange Money refusée : jeton inconnu");
      return ok();
    }
    if (payment.status !== "en_attente" || !payment.provider_correlation_id) return ok();

    const token = await getOrangeToken();
    const res = await fetch(`${OM_BASE_URL}/transactionstatus`, {
      method: "POST",
      headers: { "Authorization": `Bearer ${token}`, "Content-Type": "application/json", "Accept": "application/json" },
      body: JSON.stringify({
        order_id: orangeOrderId(payment.id),
        amount: Math.round(Number(payment.amount)),
        pay_token: payment.provider_correlation_id,
      }),
    });
    const data = await res.json().catch(() => null);
    console.log("Vérification Orange Money :", payment.id, "HTTP", res.status, JSON.stringify(data)?.slice(0, 300));
    const raw = String(data?.status ?? "").toUpperCase();
    let newStatus: string | null = null;
    if (raw === "SUCCESS") newStatus = "paye";
    if (raw === "FAILED" || raw === "EXPIRED") newStatus = "echoue";
    if (!newStatus) return ok();

    const txnid = data?.txnid ?? body.txnid;
    await db
      .from("payments")
      .update({
        status: newStatus,
        provider_transaction_ref: txnid ? String(txnid).slice(0, 100) : null,
        ...(newStatus === "echoue" ? { error_message: `Orange Money : ${raw}` } : {}),
      })
      .eq("id", payment.id)
      .eq("status", "en_attente");
    console.log("Paiement Orange Money enregistré :", payment.id, "->", newStatus);
    return ok();
  } catch (e) {
    console.error(e);
    return ok();
  }
});
