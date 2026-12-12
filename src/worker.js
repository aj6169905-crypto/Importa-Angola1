/**
 * IMPORTA ANGOLA — Worker runtime
 * Serves the existing static app and hosts the automation scheduler.
 * No secrets are committed to this file.
 */
const json = (value, status = 200) => new Response(JSON.stringify(value), {
  status,
  headers: { "content-type": "application/json; charset=utf-8", "cache-control": "no-store" }
});

async function supabaseRequest(env, path, options = {}) {
  if (!env.SUPABASE_URL || !env.SUPABASE_SERVICE_ROLE_KEY) {
    throw new Error("Supabase scheduler credentials are not configured.");
  }
  const headers = new Headers(options.headers || {});
  headers.set("apikey", env.SUPABASE_SERVICE_ROLE_KEY);
  headers.set("authorization", "Bearer " + env.SUPABASE_SERVICE_ROLE_KEY);
  headers.set("content-type", "application/json");
  return fetch(env.SUPABASE_URL.replace(/\/$/, "") + path, { ...options, headers });
}

async function runDueAutomationJobs(env, scheduledTime) {
  const claimed = await supabaseRequest(env, "/rest/v1/rpc/claim_due_automation_jobs", {
    method: "POST",
    body: JSON.stringify({ p_limit: 20 })
  });
  if (!claimed.ok) throw new Error("Could not claim due automation jobs: " + await claimed.text());
  const jobs = await claimed.json();
  const outcomes = [];
  for (const job of jobs) {
    const startedAt = new Date().toISOString();
    const runInsert = await supabaseRequest(env, "/rest/v1/automation_runs", {
      method: "POST",
      headers: { Prefer: "return=representation" },
      body: JSON.stringify({
        job_id: job.id,
        job_name_snapshot: job.name,
        task_type: job.task_type,
        status: "running",
        trigger_source: "cron",
        started_at: startedAt
      })
    });
    if (!runInsert.ok) {
      outcomes.push({ job_id: job.id, status: "failed_to_log", detail: await runInsert.text() });
      continue;
    }
    const rows = await runInsert.json();
    const runId = rows?.[0]?.id;
    let status = "succeeded";
    let errorMessage = null;
    let result = { message: "Scheduled health check completed.", scheduled_at: new Date(scheduledTime).toISOString() };
    const startedMs = Date.parse(startedAt);
    try {
      if (job.task_type !== "health_check") throw new Error("Unsupported task type: " + job.task_type);
      const check = await supabaseRequest(env, "/rest/v1/automation_jobs?id=eq." + encodeURIComponent(job.id) + "&select=id&limit=1", { method: "GET" });
      if (!check.ok) throw new Error("Supabase health check failed: " + await check.text());
      result = { message: "Supabase REST connection confirmed.", checked_at: new Date().toISOString() };
    } catch (error) {
      status = "failed";
      errorMessage = String(error?.message || error);
      result = { message: "Scheduled health check failed." };
    }
    const completedAt = new Date().toISOString();
    if (runId) {
      await supabaseRequest(env, "/rest/v1/automation_runs?id=eq." + encodeURIComponent(runId), {
        method: "PATCH",
        body: JSON.stringify({
          status,
          completed_at: completedAt,
          duration_ms: Math.max(0, Date.parse(completedAt) - startedMs),
          result,
          error_message: errorMessage
        })
      });
    }
    await supabaseRequest(env, "/rest/v1/automation_jobs?id=eq." + encodeURIComponent(job.id), {
      method: "PATCH",
      body: JSON.stringify({ last_run_at: completedAt })
    });
    outcomes.push({ job_id: job.id, status });
  }
  return outcomes;
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname === "/api/automation/health") {
      return json({ ok: true, service: "importa-angola-automation", scheduler_handler: "available", scheduler_credentials: Boolean(env.SUPABASE_SERVICE_ROLE_KEY) });
    }
    if (url.pathname.startsWith("/api/")) return json({ error: "Endpoint not found." }, 404);
    return env.ASSETS.fetch(request);
  },
  async scheduled(controller, env) {
    await runDueAutomationJobs(env, controller.scheduledTime);
  }
};
