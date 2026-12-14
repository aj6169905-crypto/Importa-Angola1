import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return new Response(JSON.stringify({ error: "Method not allowed" }), { status: 405, headers: { ...cors, "Content-Type": "application/json" } });
  const authHeader = req.headers.get("Authorization");
  if (!authHeader) return new Response(JSON.stringify({ error: "Authentication required" }), { status: 401, headers: { ...cors, "Content-Type": "application/json" } });

  const db = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_ANON_KEY")!, {
    global: { headers: { Authorization: authHeader } },
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: authData, error: authError } = await db.auth.getUser();
  if (authError || !authData.user || authData.user.app_metadata?.role !== "admin") {
    return new Response(JSON.stringify({ error: "Admin access required" }), { status: 403, headers: { ...cors, "Content-Type": "application/json" } });
  }

  const { data: tasks, error: taskError } = await db.from("automation_tasks")
    .select("id,workflow_id,task_key,payload,attempts,max_attempts")
    .eq("status", "pending").like("task_key", "marketplace.%")
    .order("created_at", { ascending: true }).limit(25);
  if (taskError) return new Response(JSON.stringify({ error: taskError.message }), { status: 500, headers: { ...cors, "Content-Type": "application/json" } });

  let completed = 0, failed = 0;
  const results: Array<{ task_id: string; status: string; detail?: string }> = [];
  for (const task of tasks ?? []) {
    const started = Date.now();
    const { data: execution, error: executionError } = await db.from("automation_executions")
      .insert({ workflow_id: task.workflow_id, task_id: task.id, status: "running", result: {} }).select("id").single();
    if (executionError || !execution) {
      failed++; results.push({ task_id: task.id, status: "failed", detail: executionError?.message ?? "Could not create execution" }); continue;
    }
    const eventId = task.payload?.event_id;
    const { data: caseRow, error: caseError } = eventId
      ? await db.from("automation_cases").select("id,case_type,status").eq("event_id", eventId).maybeSingle()
      : { data: null, error: null };
    if (caseError || !caseRow) {
      const detail = caseError?.message ?? "Review case missing for marketplace event";
      const attempts = (task.attempts ?? 0) + 1;
      await db.from("automation_tasks").update({ attempts, status: attempts >= (task.max_attempts ?? 3) ? "failed" : "pending", last_error: detail }).eq("id", task.id);
      await db.from("automation_executions").update({ status: "failed", finished_at: new Date().toISOString(), duration_ms: Date.now() - started, error_message: detail }).eq("id", execution.id);
      await db.from("automation_logs").insert({ execution_id: execution.id, level: "error", message: "Marketplace queue task failed", metadata: { task_id: task.id, event_id: eventId ?? null, detail } });
      if (eventId) await db.from("automation_event_inbox").update({ status: "rejected", error_message: detail }).eq("id", eventId);
      failed++; results.push({ task_id: task.id, status: "failed", detail }); continue;
    }
    const { error: eventError } = await db.from("automation_event_inbox").update({ status: "processed", processed_at: new Date().toISOString(), error_message: null }).eq("id", eventId);
    if (eventError) {
      const detail = eventError.message;
      await db.from("automation_tasks").update({ status: "failed", attempts: (task.attempts ?? 0) + 1, last_error: detail }).eq("id", task.id);
      await db.from("automation_executions").update({ status: "failed", finished_at: new Date().toISOString(), duration_ms: Date.now() - started, error_message: detail }).eq("id", execution.id);
      failed++; results.push({ task_id: task.id, status: "failed", detail }); continue;
    }
    await db.from("automation_tasks").update({ status: "completed", started_at: new Date(started).toISOString(), completed_at: new Date().toISOString(), attempts: (task.attempts ?? 0) + 1, last_error: null }).eq("id", task.id);
    await db.from("automation_executions").update({ status: "success", finished_at: new Date().toISOString(), duration_ms: Date.now() - started, result: { event_id: eventId, case_id: caseRow.id, case_type: caseRow.case_type, case_status: caseRow.status } }).eq("id", execution.id);
    await db.from("automation_logs").insert({ execution_id: execution.id, level: "info", message: "Marketplace event routed to administrative review case", metadata: { task_id: task.id, event_id: eventId, case_id: caseRow.id } });
    completed++; results.push({ task_id: task.id, status: "completed" });
  }
  return new Response(JSON.stringify({ success: true, processed: completed, failed, inspected: tasks?.length ?? 0, note: "Events are routed to review cases. Supplier approval, product moderation, quotes, payments and external notifications remain manual.", results }), { headers: { ...cors, "Content-Type": "application/json" } });
});
