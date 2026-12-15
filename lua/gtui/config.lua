local host = "us-east-1.production.includedhealth.com"
local env = vim.env

return {
  loki = env.GTUI_LOKI or ("https://grafana-loki." .. host),
  mimir = env.GTUI_MIMIR or ("https://grafana-mimir." .. host .. "/prometheus"),
  tempo = env.GTUI_TEMPO or ("https://grafana-tempo." .. host),
  loki_tenant = env.GTUI_LOKI_TENANT or "tenant-general",
  grafanas = (function()
    local list = {}
    local main = { name = "main", url = env.GRAFANA_URL or "https://grafana.includedhealth.com", token = env.GRAFANA_AWS_API_KEY }
    list[#list + 1] = main
    if env.GRAFANA_GCP_API_KEY then
      list[#list + 1] = {
        name = "shared",
        url = env.GRAFANA_SHARED_URL or "https://grafana.shared.includedhealth.com",
        token = env.GRAFANA_GCP_API_KEY,
      }
    end
    return list
  end)(),

  backends = { "aws", "gcp" },
  gcp = { loki_uid = "loki-general", mimir_uid = "mimir" },
  envs = {
    aws = { "production", "uat", "integration3" },
    gcp = { "sandbox", "dev", "staging" },
  },
  env_label = { aws = "tng_environment", gcp = "ih_environment" },
  env_vars = { "environment", "env", "tng_environment", "ih_environment" },
  ranges = {
    { "5m", 300 }, { "15m", 900 }, { "1h", 3600 },
    { "6h", 21600 }, { "24h", 86400 }, { "7d", 604800 },
  },
  default_range = 3,
}
