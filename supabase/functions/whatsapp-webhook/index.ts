import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";
import {
  handleWebhookRequest,
  type InboundMessageRecord,
  type StatusUpdateRecord,
  type WebhookLogStore,
} from "./handler.ts";

function createSupabaseWebhookStore(
  supabaseUrl: string,
  serviceRoleKey: string,
): WebhookLogStore {
  const supabase = createClient(supabaseUrl, serviceRoleKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  return {
    async recordInboundMessage(record: InboundMessageRecord) {
      const { data: account } = await supabase
        .from("whatsapp_accounts")
        .select("id, user_id")
        .eq("phone_number_id", record.phoneNumberId)
        .maybeSingle();

      if (!account) {
        return { duplicate: false, linked: false };
      }

      const { error } = await supabase.from("whatsapp_logs").insert({
        user_id: account.user_id,
        whatsapp_account_id: account.id,
        message_direction: "inbound",
        meta_message_id: record.metaMessageId,
        customer_phone_masked: record.maskedSender,
        message_type: "service_reply",
        message_status: "delivered",
      });

      if (error) {
        if (error.code === "23505") {
          return { duplicate: true, linked: true };
        }
        throw new Error(`whatsapp_logs insert failed: ${error.code ?? "unknown"}`);
      }
      return { duplicate: false, linked: true };
    },

    async recordStatusUpdate(record: StatusUpdateRecord) {
      const { data, error } = await supabase
        .from("whatsapp_logs")
        .update({
          message_status: record.status,
          error_code: record.errorCode ?? null,
          error_message: record.errorMessage ?? null,
        })
        .eq("meta_message_id", record.metaMessageId)
        .select("id");

      if (error) {
        throw new Error(`whatsapp_logs update failed: ${error.code ?? "unknown"}`);
      }
      return { updated: Array.isArray(data) && data.length > 0 };
    },
  };
}

Deno.serve(async (req: Request) => {
  const verifyToken = Deno.env.get("META_VERIFY_TOKEN") ?? "";
  const appSecret = Deno.env.get("META_APP_SECRET") ?? "";
  const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

  const store =
    supabaseUrl && serviceRoleKey
      ? createSupabaseWebhookStore(supabaseUrl, serviceRoleKey)
      : undefined;

  return await handleWebhookRequest(req, {
    verifyToken,
    appSecret,
    store,
  });
});
