// Edge Function payment-orange-money : paiement Orange Money en ligne (API
// Orange Money WebPay d'Orange Developer) depuis la page de paiement unique
// du site — commandes (avec ou sans compte), acomptes, liens de paiement.
// Préparée le 17/12 (compte de préproduction Orange Money Madagascar créé) ;
// même table public.payments que payment-airtel / payment-mvola (phase310,
// phase312, phase315).
//
// Différence avec Airtel / MVola : pas de demande envoyée sur le téléphone.
// Le client est redirigé vers la page sécurisée Orange Money (payment_url),
// y valide avec son numéro et son code, puis revient sur le site
// (return_url / cancel_url). Orange prévient le serveur (notif_url ->
// orange-money-notification) et le statut est toujours redemandé à Orange
// (transactionstatus) avant d'enregistrer un paiement.
//
// Actions (body JSON) :
//   { action: "start", source, targetId?, payerName?, reference?, amount?, website? }
//     -> { paymentId, paymentUrl }   (le site redirige le client vers paymentUrl)
//   { action: "check", paymentId }   -> statut redemandé à Orange
//
// API (Orange Developer, « Orange Money WebPay Dev » puis « Orange Money
// WEBPAY Madagascar ») :
//   POST https://api.orange.com/oauth/v3/token   (Authorization: Basic ..., grant_type=client_credentials)
//   POST {base}/webpayment          -> pay_token, payment_url, notif_token
//   POST {base}/transactionstatus   -> INITIATED | PENDING | SUCCESS | FAILED | EXPIRED
//
// Secrets (Supabase -> Edge Functions -> Secrets) :
//   ORANGE_MONEY_AUTH_HEADER  : valeur « Authorization header » de l'application
//                               Orange Developer (commence par « Basic ») — ou, à défaut,
//   ORANGE_MONEY_CLIENT_ID + ORANGE_MONEY_CLIENT_SECRET
//   ORANGE_MONEY_MERCHANT_KEY : clé marchand générée sur Orange Developer
//   ORANGE_MONEY_API_BASE_URL : https://api.orange.com/orange-money-webpay/dev/v1 (préproduction,
//                               par défaut) ou l'adresse de production donnée par Orange
//   ORANGE_MONEY_CURRENCY     : OUV en préproduction (par défaut), MGA en production
//   ORANGE_MONEY_MERCHANT_NAME (facultatif) : nom affiché, défaut « Akora Fanadiovana »
//   SITE_URL (facultatif)     : défaut https://groupe-akora.com
// "Verify JWT" désactivé : appelée aussi par des visiteurs sans compte.
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

function cleanEnv(name: string): string {
  return (Deno.env.get(name) ?? "").trim();
}
const OM_BASE_URL = (cleanEnv("ORANGE_MONEY_API_BASE_URL") || "https://api.orange.com/orange-money-webpay/dev/v1")
  .replace(/\/+$/, "");
const OM_TOKEN_URL = "https://api.orange.com/oauth/v3/token";
const OM_CURRENCY = cleanEnv("ORANGE_MONEY_CURRENCY") || "OUV";
const SITE_URL = (cleanEnv("SITE_URL") || "https://groupe-akora.com").replace(/\/+$/, "");

const MIN_AMOUNT = 100;
const MAX_AMOUNT = Number(cleanEnv("ORANGE_MONEY_MAX_AMOUNT")) || 5_000_000;
const MAX_PER_TARGET_15_MIN = 5;
const MAX_TOTAL_PER_HOUR = 60;

const CORS_HEADERS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function json(status: number, body: Record<string, unknown>) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json", ...CORS_HEADERS },
  });
}

function isUuid(v: unknown): v is string {
  return typeof v === "string" && /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(v);
}

function cleanText(s: string, max: number): string {
  return s.normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/[^A-Za-z0-9 ,._-]/g, " ")
    .replace(/\s+/g, " ").trim().slice(0, max);
}

function basicAuthHeader(): string {
  const given = cleanEnv("ORANGE_MONEY_AUTH_HEADER");
  if (given) return /^basic\s/i.test(given) ? given : `Basic ${given}`;
  return `Basic ${btoa(`${cleanEnv("ORANGE_MONEY_CLIENT_ID")}:${cleanEnv("ORANGE_MONEY_CLIENT_SECRET")}`)}`;
}

function isConfigured(): boolean {
  return !!cleanEnv("ORANGE_MONEY_MERCHANT_KEY") &&
    (!!cleanEnv("ORANGE_MONEY_AUTH_HEADER") || (!!cleanEnv("ORANGE_MONEY_CLIENT_ID") && !!cleanEnv("ORANGE_MONEY_CLIENT_SECRET")));
}

// Jeton d'accès Orange (valable longtemps) : gardé en mémoire tant que
// l'instance de la fonction reste chaude.
let cachedToken: { value: string; until: number } | null = null;
async function getOrangeToken(): Promise<string> {
  if (cachedToken && cachedToken.until > Date.now()) return cachedToken.value;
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
  if (!res.ok || !data?.access_token) {
    throw new Error(`Authentification Orange refusée (HTTP ${res.status}) ${JSON.stringify(data)?.slice(0, 200)}`);
  }
  const seconds = Math.min(Number(data.expires_in) || 3600, 24 * 3600);
  cachedToken = { value: String(data.access_token), until: Date.now() + (seconds - 60) * 1000 };
  return cachedToken.value;
}

async function orangePost(path: string, body: Record<string, unknown>): Promise<{ status: number; data: any }> {
  const token = await getOrangeToken();
  const res = await fetch(`${OM_BASE_URL}${path}`, {
    method: "POST",
    headers: {
      "Authorization": `Bearer ${token}`,
      "Content-Type": "application/json",
      "Accept": "application/json",
    },
    body: JSON.stringify(body),
  });
  const data = await res.json().catch(() => null);
  return { status: res.status, data };
}

function adminClient() {
  return createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
}

// Identifiant de commande envoyé à Orange : court et unique par tentative.
function orangeOrderId(paymentId: string): string {
  return `AK${paymentId.replace(/-/g, "").slice(0, 18).toUpperCase()}`;
}

// Statut Orange -> statut de payments.
async function refreshOrangePayment(db: ReturnType<typeof adminClient>, payment: {
  id: string; status: string; amount: number; provider_correlation_id: string | null;
}): Promise<string> {
  if (payment.status !== "en_attente" || !payment.provider_correlation_id) return payment.status;
  const { status, data } = await orangePost("/transactionstatus", {
    order_id: orangeOrderId(payment.id),
    amount: Math.round(Number(payment.amount)),
    pay_token: payment.provider_correlation_id,
  });
  console.log("Vérification Orange Money :", payment.id, "HTTP", status, JSON.stringify(data)?.slice(0, 300));
  const raw = String(data?.status ?? "").toUpperCase();
  let newStatus: string | null = null;
  if (raw === "SUCCESS") newStatus = "paye";
  if (raw === "FAILED" || raw === "EXPIRED") newStatus = "echoue";
  if (!newStatus) return "en_attente";
  await db
    .from("payments")
    .update({
      status: newStatus,
      provider_transaction_ref: data?.txnid ? String(data.txnid) : null,
      ...(newStatus === "echoue" ? { error_message: `Orange Money : ${raw}` } : {}),
    })
    .eq("id", payment.id)
    .eq("status", "en_attente");
  return newStatus;
}

async function checkPayment(paymentId: string): Promise<Record<string, unknown>> {
  if (!isUuid(paymentId)) return { status: "inconnu" };
  const db = adminClient();
  const { data: payment } = await db
    .from("payments")
    .select("id, status, method, mode, amount, provider_correlation_id, created_at")
    .eq("id", paymentId)
    .maybeSingle();
  if (!payment || payment.method !== "orange_money") return { status: payment ? payment.status : "inconnu" };
  if (payment.status !== "en_attente" || payment.mode !== "en_ligne") return { status: payment.status };
  const ageMs = Date.now() - new Date(payment.created_at).getTime();
  if (ageMs < 5_000 || ageMs > 60 * 60_000) return { status: payment.status };
  try {
    return { status: await refreshOrangePayment(db, payment) };
  } catch (e) {
    console.error("Vérification Orange Money impossible :", e);
    return { status: "en_attente" };
  }
}

type Target = {
  source: "commande" | "acompte" | "lien";
  orderId?: string;
  serviceRequestId?: string;
  customerId?: string | null;
  reference: string | null;
  payerName: string | null;
  amount: number;
};

async function resolveTarget(req: Request, body: Record<string, unknown>): Promise<Target | Response> {
  const db = adminClient();
  const source = String(body.source ?? "");

  if (source === "commande") {
    if (!isUuid(body.targetId)) return json(400, { error: "Commande introuvable." });
    const { data: order } = await db
      .from("orders")
      .select("id, order_number, customer_id, guest_name, total_amount, payment_status")
      .eq("id", body.targetId)
      .maybeSingle();
    if (!order) return json(404, { error: "Commande introuvable." });
    let payerName: string | null = order.guest_name ?? null;
    // Commande d'un client connecté : réservée à ce client. Commande sans
    // compte (phase311, customer_id vide) : l'identifiant suffit.
    if (order.customer_id) {
      const authHeader = req.headers.get("Authorization") ?? "";
      const userClient = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_ANON_KEY")!, {
        global: { headers: { Authorization: authHeader } },
      });
      const { data: { user } } = await userClient.auth.getUser();
      if (!user) return json(401, { error: "Connectez-vous pour payer cette commande." });
      if (order.customer_id !== user.id) return json(404, { error: "Commande introuvable." });
      const { data: profile } = await db.from("profiles").select("full_name").eq("id", user.id).maybeSingle();
      payerName = profile?.full_name ?? null;
    }
    if (order.payment_status === "paye") return json(409, { error: "Cette commande est déjà payée." });
    return {
      source: "commande", orderId: order.id, customerId: order.customer_id ?? null, reference: order.order_number,
      payerName, amount: Math.round(Number(order.total_amount)),
    };
  }

  if (source === "acompte") {
    if (!isUuid(body.targetId)) return json(400, { error: "Demande introuvable." });
    const { data: request } = await db
      .from("website_service_requests")
      .select("id, name, proforma_number, deposit_amount, payment_status")
      .eq("id", body.targetId)
      .maybeSingle();
    if (!request) return json(404, { error: "Demande introuvable." });
    if (request.payment_status === "paye") return json(409, { error: "Cet acompte est déjà payé." });
    return {
      source: "acompte", serviceRequestId: request.id, reference: request.proforma_number ?? "Acompte diagnostic eau",
      payerName: request.name ?? null, amount: Math.round(Number(request.deposit_amount)),
    };
  }

  if (source === "lien") {
    const payerName = String(body.payerName ?? "").trim().slice(0, 120);
    if (!payerName) return json(400, { error: "Indiquez votre nom." });
    return {
      source: "lien", reference: String(body.reference ?? "").trim().slice(0, 60) || null,
      payerName, amount: Math.round(Number(body.amount)),
    };
  }

  return json(400, { error: "Origine du paiement invalide." });
}

async function startPayment(req: Request, body: Record<string, unknown>): Promise<Response> {
  if (typeof body.website === "string" && body.website.trim() !== "") {
    return json(200, { paymentId: crypto.randomUUID(), paymentUrl: `${SITE_URL}/paiement.html` });
  }
  if (!isConfigured()) {
    return json(503, { error: "Le paiement Orange Money en ligne n'est pas encore disponible." });
  }

  const target = await resolveTarget(req, body);
  if (target instanceof Response) return target;
  if (!Number.isFinite(target.amount) || target.amount < MIN_AMOUNT || target.amount > MAX_AMOUNT) {
    return json(400, {
      error: `Montant invalide pour Orange Money (entre ${MIN_AMOUNT} et ${MAX_AMOUNT.toLocaleString("fr-FR")} Ar).`,
    });
  }

  const db = adminClient();
  const { data: setting } = await db
    .from("payment_method_settings")
    .select("enabled")
    .eq("method_id", "orange_money")
    .maybeSingle();
  if (setting && setting.enabled === false) {
    return json(403, { error: "Le paiement Orange Money est momentanément indisponible." });
  }

  // Limites : tentatives répétées sur la même commande / demande, et volume total.
  const since15 = new Date(Date.now() - 15 * 60 * 1000).toISOString();
  const since60 = new Date(Date.now() - 60 * 60 * 1000).toISOString();
  let sameTarget = db.from("payments").select("id", { count: "exact", head: true })
    .eq("mode", "en_ligne").eq("method", "orange_money").gte("created_at", since15);
  if (target.orderId) sameTarget = sameTarget.eq("order_id", target.orderId);
  else if (target.serviceRequestId) sameTarget = sameTarget.eq("service_request_id", target.serviceRequestId);
  else sameTarget = sameTarget.eq("payer_name", target.payerName ?? "");
  const [{ count: recentForTarget }, { count: recentTotal }] = await Promise.all([
    sameTarget,
    db.from("payments").select("id", { count: "exact", head: true })
      .eq("mode", "en_ligne").gte("created_at", since60),
  ]);
  if ((recentForTarget ?? 0) >= MAX_PER_TARGET_15_MIN) {
    return json(429, { error: "Trop de tentatives pour ce paiement. Réessayez dans quelques minutes." });
  }
  if ((recentTotal ?? 0) >= MAX_TOTAL_PER_HOUR) {
    return json(429, { error: "Service très sollicité. Réessayez un peu plus tard." });
  }

  const { data: payment, error: insertError } = await db
    .from("payments")
    .insert({
      source: target.source,
      order_id: target.orderId ?? null,
      service_request_id: target.serviceRequestId ?? null,
      customer_id: target.customerId ?? null,
      reference: target.reference,
      payer_name: target.payerName,
      method: "orange_money",
      mode: "en_ligne",
      amount: target.amount,
    })
    .select("id")
    .single();
  if (insertError || !payment) {
    throw new Error("Enregistrement du paiement impossible : " + insertError?.message);
  }

  const back = `${SITE_URL}/paiement.html?paiement=${payment.id}`;
  try {
    const { status, data } = await orangePost("/webpayment", {
      merchant_key: cleanEnv("ORANGE_MONEY_MERCHANT_KEY"),
      currency: OM_CURRENCY,
      order_id: orangeOrderId(payment.id),
      amount: target.amount,
      return_url: `${back}&om=retour`,
      cancel_url: `${back}&om=annule`,
      notif_url: `${Deno.env.get("SUPABASE_URL")}/functions/v1/orange-money-notification`,
      lang: "fr",
      reference: cleanText(cleanEnv("ORANGE_MONEY_MERCHANT_NAME") || "Akora Fanadiovana", 30),
    });
    if (status >= 300 || typeof data?.payment_url !== "string" || typeof data?.pay_token !== "string") {
      throw new Error(`HTTP ${status} ${JSON.stringify(data).slice(0, 400)}`);
    }
    await db.from("payments").update({
      provider_correlation_id: data.pay_token,
      provider_notif_token: typeof data.notif_token === "string" ? data.notif_token : null,
    }).eq("id", payment.id);
    return json(200, { paymentId: payment.id, paymentUrl: data.payment_url, amount: target.amount });
  } catch (omError) {
    console.error("Échec de la création du paiement Orange Money :", omError);
    await db
      .from("payments")
      .update({ status: "echoue", error_message: String(omError).slice(0, 1000) })
      .eq("id", payment.id);
    return json(502, { error: "Impossible d'ouvrir le paiement Orange Money. Réessayez." });
  }
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response(null, { headers: CORS_HEADERS });
  if (req.method !== "POST") return json(405, { error: "Méthode non autorisée" });
  try {
    const body = await req.json().catch(() => ({})) as Record<string, unknown>;
    if (body.action === "check") return json(200, await checkPayment(String(body.paymentId ?? "")));
    if (body.action === "start") return await startPayment(req, body);
    return json(400, { error: "Action inconnue." });
  } catch (e) {
    console.error(e);
    return json(500, { error: "Erreur inattendue. Réessayez." });
  }
});
