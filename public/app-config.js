/* Configuração pública e central da aplicação.
 * Não colocar aqui passwords, service-role keys, tokens privados ou segredos de IA.
 * A origem futura fica apenas registada como preferência; não activa migração.
 */
window.IMPORTA_ANGOLA_CONFIG = Object.freeze({
  brand: Object.freeze({
    name: "IMPORTA ANGOLA",
    shortName: "Importa Angola",
    tagline: "Aprende, calcula, importa e transforma oportunidades em negócios.",
    description: "Aprende, calcula e importa com mais organização."
  }),
  urls: Object.freeze({
    currentProductionOrigin: "https://importa-angola1.aj6169905.workers.dev",
    preferredFutureOrigin: "https://importaangola.com",
    preferredFutureHost: "importaangola.com",
    migrationStatus: "planned"
  }),
  android: Object.freeze({
    applicationId: "ao.importaangola.app"
  }),
  services: Object.freeze({
    supabase: Object.freeze({
      url: "https://cebzzqhdhwftoremfyys.supabase.co",
      publishableKey: "sb_publishable_PV9_3L9seUsNaGFYlQ_pBg_TpBuAajv"
    })
  })
});
