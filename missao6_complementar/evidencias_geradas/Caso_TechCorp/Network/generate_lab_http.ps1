try {
  $r = Invoke-WebRequest -Uri "http://127.0.0.1:8080/api/v1/sync" -Headers @{"User-Agent"="CorpSync-Lab/4.2.1"} -UseBasicParsing -TimeoutSec 3
  "HTTP status: $($r.StatusCode)"
  "Body: $($r.Content)"
} catch {
  "Endpoint local não está ativo. Inicie um servidor HTTP de laboratório antes da captura."
}
