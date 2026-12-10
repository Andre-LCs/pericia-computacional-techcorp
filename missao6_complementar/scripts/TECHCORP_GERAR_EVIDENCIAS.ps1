<#
============================================================================
 PROJETO INTEGRADOR EM PERICIA COMPUTACIONAL
 MISSAO 6 - GERADOR DE EVIDENCIAS FICTICIAS (CASO TECHCORP - CONTINUACAO)
============================================================================
 Este script deve ser executado SOMENTE na FLARE-VM / laboratorio indicado
 pelo professor, de preferencia com um snapshot previo da maquina virtual.

 O QUE ESTE SCRIPT FAZ:
   - Cria a estrutura de pastas "Nova_Evidencia" dentro do caso TechCorp.
   - Gera documentos, imagens, logs, CSV, JSON e arquivo de configuracao
     ficticios, todos relacionados ao caso didatico CorpSync_Service.
   - Compila (quando possivel) um executavel .NET de demonstracao chamado
     TechCorp_Sync_Diagnostic.exe, que SIMULA comportamento de malware
     (apenas grava texto em log e tenta escrever um evento no Event Viewer)
     e NAO realiza nenhuma conexao de rede real.
   - Calcula SHA-256/MD5 de tudo, gera inventario e cadeia de custodia
     iniciais.
   - Salva o codigo-fonte do "malware simulado" em uma pasta SEPARADA,
     fora da arvore de evidencias dos alunos, para uso exclusivo do
     professor (correcao / gabarito).

 O QUE ESTE SCRIPT NAO FAZ (por design, propositalmente):
   - Nao acessa a Internet.
   - Nao altera nenhum artefato da investigacao anterior (Missao 5).
   - Nao implementa qualquer comportamento malicioso real (sem sockets,
     sem persistencia, sem coleta de credenciais, sem exfiltracao).

 REQUISITO FUNDAMENTAL DE SEGURANCA (ler em voz alta para a turma):
   O "malware" utilizado nesta atividade e uma simulacao didatica. Ele nao
   realiza comunicacao real, exploracao, persistencia, exfiltracao,
   coleta de credenciais ou qualquer comportamento malicioso. Os
   indicadores de rede, URLs, IPs e eventos sao simulados (texto em log)
   ou reaproveitados de uma captura previamente preparada pelo professor.
============================================================================
#>

# ---------------------------------------------------------------------
# 0. CONFIGURACAO GERAL
# ---------------------------------------------------------------------
$ErrorActionPreference = "Continue"

$CasoRoot      = "C:\LabForensic\Caso_TechCorp"
$NovaEvidencia = Join-Path $CasoRoot "Nova_Evidencia"
$Dirs = @{
    Documentos = Join-Path $NovaEvidencia "Documentos"
    Imagens    = Join-Path $NovaEvidencia "Imagens"
    Logs       = Join-Path $NovaEvidencia "Logs"
    Rede       = Join-Path $NovaEvidencia "Rede"
    Config     = Join-Path $NovaEvidencia "Config"
    Processos  = Join-Path $NovaEvidencia "Processos"
    Executaveis= Join-Path $NovaEvidencia "Executaveis"
}
$HashesDir   = Join-Path $CasoRoot "Hashes"
$RelDir      = Join-Path $CasoRoot "Relatorios"
$CustodiaDir = Join-Path $CasoRoot "Cadeia_Custodia"

# Pasta FORA da arvore de evidencias, exclusiva do professor (gabarito).
# Recomenda-se mover/ocultar esta pasta antes de entregar a VM aos alunos.
$ProfessorDir = "C:\LabForensic\_Professor_Missao6"

# Data/hora-base da "cena" pre-fabricada (independente de quando o script
# roda). Isso torna a inconsistencia proposital sempre reproduzivel.
$T0 = (Get-Date).Date.AddDays(-1).AddHours(9)   # ontem as 09:00

function Write-Banner {
    Write-Host "============================================================"
    Write-Host "  PROJETO INTEGRADOR - PERICIA COMPUTACIONAL"
    Write-Host "  MISSAO 6 - GERADOR DE EVIDENCIAS (CASO TECHCORP)"
    Write-Host "============================================================"
    Write-Host ""
    Write-Host "Este script deve ser executado SOMENTE na FLARE-VM/laboratorio."
    Write-Host "Nenhuma conexao de rede real sera realizada."
    Write-Host ""
}
Write-Banner

# ---------------------------------------------------------------------
# 1. ESTRUTURA DE PASTAS
# ---------------------------------------------------------------------
Write-Host "[1/10] Criando estrutura de diretorios..."
New-Item -ItemType Directory -Force -Path $CasoRoot | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $CasoRoot "Evidencias_Originais") | Out-Null
foreach ($d in $Dirs.Values) { New-Item -ItemType Directory -Force -Path $d | Out-Null }
New-Item -ItemType Directory -Force -Path $HashesDir   | Out-Null
New-Item -ItemType Directory -Force -Path $RelDir      | Out-Null
New-Item -ItemType Directory -Force -Path $CustodiaDir | Out-Null
New-Item -ItemType Directory -Force -Path $ProfessorDir | Out-Null

# ---------------------------------------------------------------------
# 2. DOCUMENTOS FICTICIOS
# ---------------------------------------------------------------------
Write-Host "[2/10] Gerando documentos ficticios..."

$doc1Path = Join-Path $Dirs.Documentos "Relatorio_Financeiro_Q3.txt"
@"
TECHCORP - RELATORIO FINANCEIRO INTERNO (RASCUNHO) - Q3
--------------------------------------------------------
Confidencial - uso interno

Prezada equipe,

Segue rascunho do relatorio do terceiro trimestre para revisao antes do
envio ao diretor financeiro.

Observacao da TI: antes de encaminhar, favor executar o utilitario
TechCorp_Sync_Diagnostic.exe disponivel na pasta de sincronizacao, para
validar a integridade do pacote de relatorios com o servidor interno.

(FIM DO RASCUNHO - ARQUIVO FICTICIO PARA FINS DIDATICOS)
"@ | Out-File -FilePath $doc1Path -Encoding UTF8

$doc2Path = Join-Path $Dirs.Documentos "Nota_Interna_RH.txt"
@"
TECHCORP - NOTA INTERNA DE RH (FICTICIA)
--------------------------------------------------------
Assunto: Atualizacao do aplicativo de sincronizacao corporativa

Informamos que o aplicativo de sincronizacao (CorpSync) recebera uma
atualizacao nas proximas semanas. Caso receba solicitacoes para executar
ferramentas de diagnostico fora do canal oficial de TI, entre em contato
com o suporte antes de prosseguir.

(ARQUIVO FICTICIO PARA FINS DIDATICOS)
"@ | Out-File -FilePath $doc2Path -Encoding UTF8

$doc3Path = Join-Path $Dirs.Documentos "Termo_Aceite_Update.txt"
@"
TECHCORP - TERMO DE ACEITE DE ATUALIZACAO (FICTICIO)
--------------------------------------------------------
Usuario fictício: jsilva
Equipamento fictício: WKS-TECHCORP-014

Declaro estar ciente da atualizacao do modulo de sincronizacao corporativa.

(ARQUIVO FICTICIO PARA FINS DIDATICOS - SEM DADOS PESSOAIS REAIS)
"@ | Out-File -FilePath $doc3Path -Encoding UTF8

# "Achado" parcial de strings -- um artefato adicional (nao e a lista
# completa das strings do executavel; e proposital que seja parcial).
$stringsPath = Join-Path $Dirs.Documentos "malware_strings.txt"
@"
[Arquivo encontrado em pasta temporaria do usuario - origem indeterminada]
[Conteudo parcial - possivel saida de utilitario de analise usado por terceiros]

...http://evil.example/upd...
...192.0.2.10:8...
...TechCorpSync/...

[FIM DO TRECHO RECUPERADO]
"@ | Out-File -FilePath $stringsPath -Encoding UTF8

# Inconsistencia proposital: este documento "existe" (timestamp de
# modificacao) 5 minutos DEPOIS do momento em que os logs afirmam que ele
# foi referenciado/acessado -- ver Logs\Malware_Simulation.log.
(Get-Item $doc1Path).LastWriteTime = $T0.AddMinutes(20)
(Get-Item $doc1Path).CreationTime  = $T0.AddMinutes(20)
(Get-Item $doc2Path).LastWriteTime = $T0.AddMinutes(5)
(Get-Item $doc3Path).LastWriteTime = $T0.AddMinutes(8)

# ---------------------------------------------------------------------
# 3. IMAGENS COM METADADOS DIDATICOS
# ---------------------------------------------------------------------
Write-Host "[3/10] Gerando imagens com metadados..."

Add-Type -AssemblyName System.Drawing

function New-LabImage {
    param(
        [string]$Path,
        [string]$Title,
        [string]$SubText,
        [System.Drawing.Color]$BgColor,
        [hashtable]$ExifFields   # @{ 0x010E = "Descricao"; 0x0131 = "Software"; ... }
    )
    $bmp = New-Object System.Drawing.Bitmap 900, 550
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.Clear($BgColor)
    $fontTitle = New-Object System.Drawing.Font("Arial", 26, [System.Drawing.FontStyle]::Bold)
    $fontSub   = New-Object System.Drawing.Font("Arial", 14)
    $brush     = [System.Drawing.Brushes]::White
    $g.DrawString($Title, $fontTitle, $brush, 40, 220)
    $g.DrawString($SubText, $fontSub, $brush, 40, 270)
    $g.DrawString("LABORATORIO FORENSE - CASO TECHCORP (DIDATICO)", $fontSub, $brush, 40, 480)
    $g.Dispose()

    foreach ($id in $ExifFields.Keys) {
        $prop = [System.Runtime.Serialization.FormatterServices]::GetUninitializedObject([System.Drawing.Imaging.PropertyItem])
        $bytes = [System.Text.Encoding]::ASCII.GetBytes($ExifFields[$id] + "`0")
        $prop.Id    = $id
        $prop.Type  = 2   # ASCII
        $prop.Len   = $bytes.Length
        $prop.Value = $bytes
        try { $bmp.SetPropertyItem($prop) } catch {}
    }
    $bmp.Save($Path, [System.Drawing.Imaging.ImageFormat]::Jpeg)
    $bmp.Dispose()
}

# Imagem 1 - alerta de seguranca (estilizada, sem imagens perturbadoras).
# Observacao pedagogica: optou-se por um visual profissional de "alerta de
# seguranca" em vez de uma figura de personagem, mantendo o valor didatico
# (metadados, timeline) com uma estetica adequada ao ambiente academico.
$img1 = Join-Path $Dirs.Imagens "devil_warning.jpg"
New-LabImage -Path $img1 -Title "ALERTA DE SEGURANCA" -SubText "Atividade simulada de malware detectada (laboratorio)" `
    -BgColor ([System.Drawing.Color]::FromArgb(178,34,34)) `
    -ExifFields @{
        0x010E = "Simulated Malware Artifact";
        0x0131 = "TECHCORP LAB GENERATOR";
        0x8298 = "TECHCORP FORENSIC LAB";
        0x0132 = ($T0.AddMinutes(30)).ToString("yyyy:MM:dd HH:mm:ss")
    }

# Imagem 2 - foto generica de setor de TI (contexto).
$img2 = Join-Path $Dirs.Imagens "Foto_Setor_TI.jpg"
New-LabImage -Path $img2 -Title "Setor de TI" -SubText "Registro fotografico ficticio do posto de trabalho" `
    -BgColor ([System.Drawing.Color]::FromArgb(40,60,90)) `
    -ExifFields @{
        0x010E = "Registro ficticio - posto WKS-TECHCORP-014";
        0x0131 = "TECHCORP LAB GENERATOR";
        0x0132 = ($T0.AddMinutes(2)).ToString("yyyy:MM:dd HH:mm:ss")
    }

# Imagem 3 - diagrama de rede (contexto).
$img3 = Join-Path $Dirs.Imagens "Diagrama_Rede.jpg"
New-LabImage -Path $img3 -Title "Diagrama de Rede" -SubText "Topologia ficticia do segmento TechCorp" `
    -BgColor ([System.Drawing.Color]::FromArgb(30,90,70)) `
    -ExifFields @{
        0x010E = "Diagrama ficticio de topologia";
        0x0131 = "TECHCORP LAB GENERATOR";
        0x0132 = ($T0.AddMinutes(1)).ToString("yyyy:MM:dd HH:mm:ss")
    }

# ---------------------------------------------------------------------
# 4. LOGS FICTICIOS (ESTADO INICIAL DA CENA, PRE-FABRICADO)
# ---------------------------------------------------------------------
Write-Host "[4/10] Gerando logs iniciais..."

function Log-Line { param($T, $Text) return ($T.ToString("yyyy-MM-dd HH:mm:ss") + " " + $Text) }

$malwareLog = Join-Path $Dirs.Logs "Malware_Simulation.log"
@(
    Log-Line $T0.AddMinutes(15) "[INFO] Documento de referencia acessado: Relatorio_Financeiro_Q3.txt"
    Log-Line $T0.AddMinutes(16) "[SIMULACAO] Preparando modulo de diagnostico TechCorp_Sync_Diagnostic."
    Log-Line $T0.AddMinutes(29) "[SIMULACAO] Modulo de diagnostico disponibilizado em Executaveis\."
) | Set-Content -Path $malwareLog -Encoding UTF8

$dnsLog = Join-Path $Dirs.Logs "DNS_Simulation.log"
@(
    Log-Line $T0.AddMinutes(16) "DNS_QUERY evil.example -> (nao resolvido, simulacao)"
    Log-Line $T0.AddMinutes(17) "DNS_QUERY hacker.example -> (nao resolvido, simulacao)"
) | Set-Content -Path $dnsLog -Encoding UTF8

$fileActLog = Join-Path $Dirs.Logs "File_Activity.log"
@(
    Log-Line $T0.AddMinutes(14) "OPEN  C:\LabForensic\Caso_TechCorp\Nova_Evidencia\Documentos\Relatorio_Financeiro_Q3.txt (usuario: jsilva-ficticio)"
    Log-Line $T0.AddMinutes(30) "CREATE C:\LabForensic\Caso_TechCorp\Nova_Evidencia\Executaveis\TechCorp_Sync_Diagnostic.exe"
) | Set-Content -Path $fileActLog -Encoding UTF8

# Process_Activity.log inicial (o executavel, quando rodado pelo aluno,
# ACRESCENTA novas linhas com timestamp real de execucao).
$procActLog = Join-Path $Dirs.Logs "Process_Activity.log"
@(
    Log-Line $T0.AddMinutes(25) "PROCESS_START TechCorp_Sync_Diagnostic.exe PID=4821 ParentProcess=explorer.exe (registro pre-existente na estacao)"
) | Set-Content -Path $procActLog -Encoding UTF8

# ---------------------------------------------------------------------
# 5. REDE: CSV DE INDICADORES
# ---------------------------------------------------------------------
Write-Host "[5/10] Gerando indicadores de rede (CSV)..."

$netCsv = Join-Path $Dirs.Rede "Network_Indicators.csv"
@"
Indicador,Valor,Tipo,Origem,Observacao
URL,http://evil.example/update,URL,String no executavel,Dominio reservado para documentacao (RFC 2606)
URL,http://hacker.example/beacon,URL,String no executavel,Dominio reservado para documentacao (RFC 2606)
IP,192.0.2.10:8080,IP:Porta,Log de simulacao,Bloco TEST-NET-1 (RFC 5737)
IP,198.51.100.20:443,IP:Porta,Log de simulacao,Bloco TEST-NET-2 (RFC 5737)
IP,203.0.113.50:80,IP:Porta,Log de simulacao,Bloco TEST-NET-3 (RFC 5737)
User-Agent,TechCorpSync/1.0,HTTP Header,Log de simulacao,Mesmo User-Agent da Missao 5 (C2_Traffic_Capture.pcap)
"@ | Out-File -FilePath $netCsv -Encoding UTF8

# ---------------------------------------------------------------------
# 6. JSON DE CONFIGURACAO SIMULADA
# ---------------------------------------------------------------------
Write-Host "[6/10] Gerando configuracao JSON..."

$jsonPath = Join-Path $Dirs.Config "CorpSync_Config_Simulated.json"
$jsonObj = [ordered]@{
    servico          = "CorpSync_Service"
    versao_modulo    = "diag-1.0-sim"
    endpoint_update  = "http://evil.example/update"
    endpoint_beacon  = "http://hacker.example/beacon"
    user_agent       = "TechCorpSync/1.0"
    intervalo_seg    = 300
    gerado_em        = $T0.AddMinutes(16).ToString("yyyy-MM-dd HH:mm:ss")
    observacao       = "ARQUIVO FICTICIO - LABORATORIO DIDATICO - SEM CONEXAO REAL"
}
$jsonObj | ConvertTo-Json | Out-File -FilePath $jsonPath -Encoding UTF8

# ---------------------------------------------------------------------
# 7. ARQUIVO DE CONFIGURACAO (.cfg)
# ---------------------------------------------------------------------
Write-Host "[7/10] Gerando arquivo de configuracao..."

$cfgPath = Join-Path $Dirs.Config "corpsync_sync.cfg"
@"
[CorpSync]
service_name=CorpSync_Service
diagnostic_module=TechCorp_Sync_Diagnostic.exe
update_url=http://evil.example/update
beacon_url=http://hacker.example/beacon
user_agent=TechCorpSync/1.0
log_path=..\Logs\
; ARQUIVO FICTICIO - LABORATORIO DIDATICO
"@ | Out-File -FilePath $cfgPath -Encoding UTF8

# ---------------------------------------------------------------------
# 8. PROCESSOS (SNAPSHOT) -- CONTEM A INCONSISTENCIA PROPOSITAL
# ---------------------------------------------------------------------
Write-Host "[8/10] Gerando snapshot de processos..."

$procCsv = Join-Path $Dirs.Processos "Process_Snapshot.csv"
@"
PID,ProcessName,ParentProcess,StartTime,Path,Observacao
4821,TechCorp_Sync_Diagnostic.exe,explorer.exe,$($T0.AddMinutes(25).ToString("yyyy-MM-dd HH:mm:ss")),C:\LabForensic\Caso_TechCorp\Nova_Evidencia\Executaveis\TechCorp_Sync_Diagnostic.exe,Registro pre-existente na estacao (ver inconsistencia de timestamp)
1188,explorer.exe,winlogon.exe,$($T0.AddMinutes(0).ToString("yyyy-MM-dd HH:mm:ss")),C:\Windows\explorer.exe,Processo padrao do usuario
"@ | Out-File -FilePath $procCsv -Encoding UTF8

# ---------------------------------------------------------------------
# 9. EXECUTAVEL DE DEMONSTRACAO (TechCorp_Sync_Diagnostic.exe)
# ---------------------------------------------------------------------
Write-Host "[9/10] Compilando executavel de demonstracao (.NET)..."

# Codigo-fonte C# do "malware simulado". Comportamento: imprime um aviso
# no console, grava linhas de log em texto simples e tenta registrar UM
# evento informativo no Event Viewer (fonte CorpSync_Service). Nao abre
# NENHUM socket, NENHUMA conexao de rede e NENHUM mecanismo de persistencia.
$csharpCode = @'
using System;
using System.IO;
using System.Diagnostics;
using System.Threading;

namespace TechCorpLab
{
    class Program
    {
        // Indicadores estaticos para fins didaticos de analise de strings /
        // engenharia reversa. Nenhuma destas strings e usada para realizar
        // qualquer conexao real -- sao apenas gravadas em arquivos de log.
        const string FAKE_URL_1 = "http://evil.example/update";
        const string FAKE_URL_2 = "http://hacker.example/beacon";
        const string FAKE_IP_1 = "192.0.2.10:8080";
        const string FAKE_IP_2 = "198.51.100.20:443";
        const string FAKE_USER_AGENT = "TechCorpSync/1.0";
        const string SERVICE_NAME = "CorpSync_Service";
        const string ANTI_ANALYSIS_MARKER = "CHECK_SANDBOX_SIMULADO_NAO_FUNCIONAL";

        static void Main(string[] args)
        {
            string baseDir = AppDomain.CurrentDomain.BaseDirectory;
            string logDir = Path.GetFullPath(Path.Combine(baseDir, "..", "Logs"));
            try { Directory.CreateDirectory(logDir); } catch { }

            PrintBanner();

            Log(logDir, "Malware_Simulation.log", "[SIMULACAO] Diagnostic iniciado por usuario.");
            Log(logDir, "Malware_Simulation.log", "[SIMULACAO] DNS query: evil.example");
            Log(logDir, "DNS_Simulation.log", "DNS_QUERY evil.example -> (nao resolvido, simulacao)");
            Log(logDir, "Malware_Simulation.log", "[SIMULACAO] HTTP request: " + FAKE_URL_1);
            Log(logDir, "Malware_Simulation.log", "[SIMULACAO] Connection attempt: " + FAKE_IP_1);
            Log(logDir, "Malware_Simulation.log", "[SIMULACAO] Connection attempt: " + FAKE_IP_2);
            Log(logDir, "Malware_Simulation.log", "[SIMULACAO] User-Agent: " + FAKE_USER_AGENT);
            Log(logDir, "Process_Activity.log", "PROCESS_RUN TechCorp_Sync_Diagnostic.exe (execucao real de laboratorio, PID do SO).");
            Log(logDir, "File_Activity.log", "ACCESS_SIM Relatorio_Financeiro_Q3.txt (referencia simulada em tempo de execucao).");

            try
            {
                if (!EventLog.SourceExists(SERVICE_NAME))
                {
                    // Normalmente requer privilegio administrativo; se falhar,
                    // o script gerador (.ps1) ja tenta criar a fonte antes.
                    EventLog.CreateEventSource(SERVICE_NAME, "Application");
                }
                EventLog.WriteEntry(SERVICE_NAME,
                    "Diagnostic module executed (simulation). Ref: " + ANTI_ANALYSIS_MARKER,
                    EventLogEntryType.Information, 1004);
            }
            catch (Exception ex)
            {
                Log(logDir, "Process_Activity.log", "[AVISO] Nao foi possivel escrever no Event Log: " + ex.Message);
            }

            string report =
                "RELATORIO DE EXECUCAO - SIMULACAO" + Environment.NewLine +
                "Gerado em: " + DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + Environment.NewLine +
                "Indicadores registrados (TODOS SIMULADOS):" + Environment.NewLine +
                " - " + FAKE_URL_1 + Environment.NewLine +
                " - " + FAKE_URL_2 + Environment.NewLine +
                " - " + FAKE_IP_1 + Environment.NewLine +
                " - " + FAKE_IP_2 + Environment.NewLine + Environment.NewLine +
                "ESTE E UM LABORATORIO FORENSE CONTROLADO." + Environment.NewLine +
                "NENHUMA CONEXAO DE REDE REAL FOI REALIZADA." + Environment.NewLine;
            try { File.WriteAllText(Path.Combine(logDir, "simulation_report.txt"), report); } catch { }

            Console.WriteLine();
            Console.WriteLine("THIS IS A CONTROLLED FORENSIC LAB SIMULATION.");
            Console.WriteLine("NO REAL NETWORK CONNECTION WAS PERFORMED.");
            Console.WriteLine();
            Console.WriteLine("Pressione ENTER para sair...");
            Console.ReadLine();
        }

        static void PrintBanner()
        {
            Console.WriteLine("========================================");
            Console.WriteLine("      TECHCORP SECURITY INCIDENT");
            Console.WriteLine("========================================");
            Console.WriteLine();
            Console.WriteLine("WARNING!");
            Console.WriteLine("SIMULATED MALWARE ACTIVITY DETECTED");
            Console.WriteLine();
            Console.WriteLine("evil.example");
            Console.WriteLine("hacker.example");
            Console.WriteLine();
            Console.Write("[");
            for (int i = 0; i < 20; i++) { Console.Write("#"); Thread.Sleep(30); }
            Console.WriteLine("] 100%");
            Console.WriteLine();
            Console.WriteLine("FORENSIC LAB SIMULATION");
            Console.WriteLine("========================================");
        }

        static void Log(string dir, string file, string line)
        {
            try
            {
                File.AppendAllText(Path.Combine(dir, file),
                    DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + " " + line + Environment.NewLine);
            }
            catch { }
        }
    }
}
'@

$exePath = Join-Path $Dirs.Executaveis "TechCorp_Sync_Diagnostic.exe"
$exeCreated = $false
try {
    Add-Type -TypeDefinition $csharpCode -OutputType ConsoleApplication `
        -OutputAssembly $exePath -ReferencedAssemblies "System.dll" -ErrorAction Stop
    $exeCreated = Test-Path $exePath
} catch {
    Write-Host "  [AVISO] Nao foi possivel compilar o .exe neste ambiente (" $_.Exception.Message ")."
}

if (-not $exeCreated) {
    Write-Host "  Aplicando alternativa gratuita: gerando versao em PowerShell."
    $psFallback = Join-Path $Dirs.Executaveis "TechCorp_Sync_Diagnostic.ps1"
    @"
# ALTERNATIVA AO .EXE (compilacao .NET indisponivel neste ambiente).
# Execute com: powershell -ExecutionPolicy Bypass -File TechCorp_Sync_Diagnostic.ps1
Write-Host "========================================"
Write-Host "      TECHCORP SECURITY INCIDENT"
Write-Host "========================================"
Write-Host "WARNING! SIMULATED MALWARE ACTIVITY DETECTED"
Write-Host "evil.example / hacker.example"
Write-Host "THIS IS A CONTROLLED FORENSIC LAB SIMULATION."
Write-Host "NO REAL NETWORK CONNECTION WAS PERFORMED."
`$logDir = Join-Path (Split-Path `$PSScriptRoot -Parent) "Logs"
"[SIMULACAO] HTTP request: http://evil.example/update" | Add-Content (Join-Path `$logDir "Malware_Simulation.log")
"@ | Out-File -FilePath $psFallback -Encoding UTF8
    Write-Host "  Arquivo alternativo criado: $psFallback"
}

# Codigo-fonte fica DISPONIVEL SOMENTE para o professor (fora da arvore
# de evidencias dos alunos), para fins de correcao/gabarito.
$csharpCode | Out-File -FilePath (Join-Path $ProfessorDir "TechCorp_Sync_Diagnostic_FONTE.cs") -Encoding UTF8

# Tenta pre-criar a fonte de evento "CorpSync_Service" (requer admin).
try {
    if (-not [System.Diagnostics.EventLog]::SourceExists("CorpSync_Service")) {
        [System.Diagnostics.EventLog]::CreateEventSource("CorpSync_Service", "Application")
    }
    Write-Host "  Fonte de evento 'CorpSync_Service' disponivel no Application log."
} catch {
    Write-Host "  [AVISO] Nao foi possivel criar a fonte de evento (execute como Administrador para habilitar esta etapa)."
    Write-Host "          Alternativa manual (PowerShell elevado):"
    Write-Host "          New-EventLog -LogName Application -Source 'CorpSync_Service'"
}

# ---------------------------------------------------------------------
# 10. HASHES, INVENTARIO, CADEIA DE CUSTODIA E RELATORIO
# ---------------------------------------------------------------------
Write-Host "[10/10] Calculando hashes e gerando inventario / cadeia de custodia..."

$allFiles = Get-ChildItem -Path $NovaEvidencia -Recurse -File
$manifestRows = @()
$inventoryRows = @()
$i = 0
foreach ($f in $allFiles) {
    $i++
    $id = "E6-{0:D3}" -f $i
    $sha256 = (Get-FileHash -Path $f.FullName -Algorithm SHA256).Hash
    $md5    = (Get-FileHash -Path $f.FullName -Algorithm MD5).Hash
    $manifestRows += [pscustomobject]@{
        ID       = $id
        Arquivo  = $f.Name
        Caminho  = $f.FullName
        SHA256   = $sha256
        MD5      = $md5
    }
    $inventoryRows += [pscustomobject]@{
        ID        = $id
        Arquivo   = $f.Name
        Caminho   = $f.FullName
        Tamanho   = $f.Length
        SHA256    = $sha256
        DataHora  = $f.LastWriteTime.ToString("yyyy-MM-dd HH:mm:ss")
        Tipo      = $f.Extension.TrimStart(".")
    }
}

$manifestRows  | Export-Csv -Path (Join-Path $HashesDir "Manifest_SHA256_Missao6.csv") -NoTypeInformation -Encoding UTF8
$inventoryRows | Export-Csv -Path (Join-Path $CasoRoot "Inventario_Evidencias_Missao6.csv") -NoTypeInformation -Encoding UTF8

$custodiaPath = Join-Path $CustodiaDir "Cadeia_Custodia_Missao6.csv"
[pscustomobject]@{
    DataHora     = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    Responsavel  = "Script automatico (professor)"
    Evidencia    = "Todos os artefatos de Nova_Evidencia"
    Acao         = "Geracao inicial dos artefatos ficticios da Missao 6"
    Hash         = "Ver Manifest_SHA256_Missao6.csv"
    Observacao   = "Estrutura pronta para distribuicao aos alunos"
} | Export-Csv -Path $custodiaPath -NoTypeInformation -Encoding UTF8

$relatorioPath = Join-Path $RelDir "Relatorio_Execucao_Missao6.txt"
@"
RELATORIO DE EXECUCAO - GERADOR MISSAO 6 (CASO TECHCORP)
Gerado em: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")

Diretorio principal: $CasoRoot
Nova evidencia:      $NovaEvidencia
Total de arquivos gerados em Nova_Evidencia: $($allFiles.Count)

Executavel de demonstracao compilado: $exeCreated
Fonte de evento CorpSync_Service disponivel: (ver mensagens acima)

Pasta exclusiva do professor (gabarito/fonte): $ProfessorDir
  -> Mover ou ocultar esta pasta ANTES de entregar a VM aos alunos.

Este e um laboratorio didatico controlado. Nenhuma conexao de rede real
foi realizada em nenhuma etapa da geracao dos artefatos.
"@ | Out-File -FilePath $relatorioPath -Encoding UTF8

Write-Host ""
Write-Host "============================================================"
Write-Host "  [OK] Evidencias da Missao 6 criadas com sucesso."
Write-Host "============================================================"
Write-Host "  Nova evidencia: $NovaEvidencia"
Write-Host "  Hashes:         $HashesDir"
Write-Host "  Inventario:     $CasoRoot\Inventario_Evidencias_Missao6.csv"
Write-Host "  Cadeia custodia:$custodiaPath"
Write-Host "  Relatorios:     $RelDir"
Write-Host ""
Write-Host "  [IMPORTANTE] Pasta exclusiva do professor (mover/ocultar antes"
Write-Host "  de liberar a VM aos alunos): $ProfessorDir"
Write-Host "============================================================"
