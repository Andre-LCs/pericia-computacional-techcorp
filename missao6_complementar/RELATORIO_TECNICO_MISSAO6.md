# Relatório Técnico — Missão 6: Investigação Forense Complementar e Simulação de Malware (Caso TechCorp)

**Equipe:** Evidência Digital
**Perito responsável:** André Lucas
**Data da execução:** 10/12/2026 (horário local UTC-3) · **Cenário:** estação fictícia WKS-TECHCORP-014

> Todo o material é **fictício e didático** (usuários, domínios `.example`, IPs TEST-NET/RFC 5737, executável de simulação). Nenhum dado real foi usado e nenhuma comunicação externa real foi realizada.

---

## 0. Ambiente de execução e limitações (leia primeiro)

| Item | Roteiro | O que foi realmente usado |
|---|---|---|
| Ambiente | FLARE-VM em rede isolada | **Host Windows 11 (build 26100), PowerShell 5.1**, usuário local, execução como Administrador. A FLARE-VM não estava disponível no VirtualBox da equipe (só havia Ubuntu, Kali e DC01). |
| Snapshot antes da manipulação | Sim | **Não aplicável** (sem VM). Substituído por **cópia integral** da pasta `C:\LabForensic` logo após a geração (`LabForensic_copia`) e comparação de hashes antes/depois (ver 1). |
| Autopsy / Sleuth Kit | Sim | **Autopsy 4.23.1** instalado depois da primeira rodada; caso `Caso_TechCorp_Missao6` criado com a pasta `Nova_Evidencia` como fonte lógica (prints em `analise/prints/13_autopsy_executavel.png`). O inventário, os hashes e a linha do tempo do relatório foram feitos antes, com PowerShell; o Autopsy serviu para conferir a estrutura e o tamanho dos arquivos. |
| Ghidra / ILSpy / dnSpy | Sim | **ILSpy 11.2** usado depois da primeira rodada, sobre uma **cópia** do `.exe` (SHA-256 idêntico ao original): descompilação completa do `Program` (prints `analise/prints/14_ilspy_*.png`). **Ghidra 12.2** (JDK 25.0.2) usado em seguida, também sobre uma cópia, como análise estática **estrutural** (formato PE, seções, imports, funções; `analise/15_ghidra_resumo.txt`). A primeira passagem foi por strings e metadados via script. O dnSpy não foi usado. |
| ExifTool | Sim | **ExifTool 13.66** executado depois (`-a -u -g1`) sobre `devil_warning.jpg` e o `.exe` (`analise/12_*`). A leitura anterior via `System.Drawing` (PowerShell) foi mantida como primeira passagem. |
| `strings` (Sysinternals) | Sim | **Strings 2.54** executado depois (`-a` e `-u`, mínimo de 6 caracteres; `analise/13_strings_sysinternals_*.txt`), confirmando a extração feita antes por script. |
| Process Monitor | Sim | **Process Monitor 4.13** (baixado do site da Microsoft, assinatura digital válida) acompanhou uma **segunda execução**, feita numa cópia do `.exe` em pasta separada, sem tocar na evidência original (`analise/14_procmon_techcorp.csv`). |
| Wireshark | Sim | **Wireshark 4.6 + Npcap** (disponíveis). Captura feita com `dumpcap` na interface *loopback*. |
| Event Viewer | Sim | Usado (`eventvwr.msc`) com **modo de exibição personalizado** filtrando a fonte `CorpSync_Service`. |

**Limitações adicionais que afetam a leitura das provas**

1. **Eventos 1001–1003 não foram gravados pelo gerador original.** O script da Missão 5 tenta `Write-EventLog` com a fonte "Windows PowerShell" no log *Application*; o Windows recusa (a fonte pertence a outro log) e o erro é silenciado. Para permitir a análise do Event Viewer, foi executada uma **etapa suplementar** que registrou 1001–1003 com a fonte `CorpSync_Service`, com **mesma mensagem** do CSV da Missão 5, mas com horário real (**10/12/2026 16:42:23**) — não 31/08/2026. Esses três eventos são **reconstruídos**, não originais.
2. **`CorpSync_Service.exe` (Missão 5) não existe**: o gerador só produz `CorpSync_Service.c` e `CorpSync_Service_SOURCE_ONLY.txt` (sem `gcc` no host). A comparação pedida no roteiro (Atividade B, item 5) foi feita contra o **código-fonte** `.c`, não contra um binário.
3. **Carimbos de tempo relativos:** os logs da Missão 6 usam como base "ontem 09:00" (**2026-12-09**), enquanto a Missão 5 usa **2026-08-31**. Os `mtime` dos arquivos e o carimbo de compilação do PE refletem o momento real da geração (**2026-12-10 16:38**).
4. **`pktmon` não captura loopback** (captura de 0 pacotes, preservada como `pktmon_captura_vazia_0pacotes.pcapng`); a captura utilizável foi feita com `dumpcap` (13 pacotes).
5. O tráfego capturado foi gerado pelos scripts de laboratório da Missão 5 (`lab_server.py` + `generate_lab_http.ps1`), **não** pelo executável da Missão 6 (ver 10).

---

## 1. Inventário de evidências e hashes (itens 20 e 24)

Hashes calculados com `Get-FileHash` (SHA-256 e MD5) **antes** de qualquer execução; fonte: `analise/02_inventario_missao6.csv` e `evidencias_geradas/.../Hashes/Manifest_SHA256_Missao6.csv`.

| ID | Arquivo | Caminho (Nova_Evidencia\) | Tam. (B) | SHA-256 | MD5 | Data/Hora (mtime) | Tipo |
|---|---|---|---|---|---|---|---|
| E6-001 | CorpSync_Config_Simulated.json | Config/CorpSync_Config_Simulated.json | 388 | `8C74B877C860B3FF55861C2F85B07DAF2E7ED2127F1EBA61CECD835035F26FC2` | `1F93D13F4BC59788B9F50BA599C974ED` | 2026-12-10 16:38:32 | json |
| E6-002 | corpsync_sync.cfg | Config/corpsync_sync.cfg | 265 | `4029D430B522E1E976324C5276863C6B44685E2CAE27F0869D5565452F0982BF` | `17B0B7B8D190A902EE71A22358446938` | 2026-12-10 16:38:32 | cfg |
| E6-003 | malware_strings.txt | Documentos/malware_strings.txt | 265 | `6EAD4F48F678A5D65789DA9187D0828C31DFB5986B67B5F81702CA82F46F1599` | `086DCC52ED0C57982BB53689CE9C1DDE` | 2026-12-10 16:38:31 | txt |
| E6-004 | Nota_Interna_RH.txt | Documentos/Nota_Interna_RH.txt | 466 | `310B4104F9213A1EADAB876AA815D7DD5B31C2E33EB98DF3D461A3A03DDD382C` | `84A2A97C9B325D9B9692B8345899945C` | 2026-12-09 09:05:00 | txt |
| E6-005 | Relatorio_Financeiro_Q3.txt | Documentos/Relatorio_Financeiro_Q3.txt | 544 | `B4ECDCA840FBB4433034BC9074DC9A343186D45903D59CF3F49AE32791D8F354` | `30A6D86D0BD004839A60CC1AC43AA175` | 2026-12-09 09:20:00 | txt |
| E6-006 | Termo_Aceite_Update.txt | Documentos/Termo_Aceite_Update.txt | 331 | `B4B093EF6CB520FE2DFFE4FF3CD24D173936E08B699E08EB1B730CB1BE6BD36E` | `00854044CA6617FFBC9EB313F2E3ACB6` | 2026-12-09 09:08:00 | txt |
| E6-007 | TechCorp_Sync_Diagnostic.exe | Executaveis/TechCorp_Sync_Diagnostic.exe | 8704 | `23FA9BC5857AD6442F3F6BC65C40E67680537D10CACCFEB0B6B899D242EFC1FD` | `977D3655BB40922B81A6AE8EF2A55BB6` | 2026-12-10 16:38:32 | exe |
| E6-008 | devil_warning.jpg | Imagens/devil_warning.jpg | 33806 | `D9D64E247B9829868C0592C77705115D2603CDD8A09D1A4EFD2EC5BEA3435C64` | `EE7B1441A75B4E614BA5CD476CD99C17` | 2026-12-10 16:38:31 | jpg |
| E6-009 | Diagrama_Rede.jpg | Imagens/Diagrama_Rede.jpg | 28377 | `E06C0F7121EA82DE77C96E7737E37B5AB022324472AA97F990A98BFF77AA8D63` | `E1CAEF1109AFAE6F490F192DF738C861` | 2026-12-10 16:38:31 | jpg |
| E6-010 | Foto_Setor_TI.jpg | Imagens/Foto_Setor_TI.jpg | 26994 | `4779BF5AE7A360F2D2E6249B8E2D1DFC56DD55534A0B0FE18DBEF2230E85C377` | `FA10BF271F1F132B005FA31E2C7067C2` | 2026-12-10 16:38:31 | jpg |
| E6-011 | DNS_Simulation.log | Logs/DNS_Simulation.log | 153 | `A643D448A23CEA7D216F4C4CE366125B7FB8E7206B1D8B41D7E9B01F64E00FF6` | `E8F8EC7022F0DCBA343F6A2732B25352` | 2026-12-10 16:38:31 | log |
| E6-012 | File_Activity.log | Logs/File_Activity.log | 253 | `98411A70FD024F019A10B7332E1E09EBC96B7823F196587CAD449954813BBE14` | `B49FD05A285AA4C25B6852DEC16B2082` | 2026-12-10 16:38:31 | log |
| E6-013 | Malware_Simulation.log | Logs/Malware_Simulation.log | 273 | `A4E03674C74DA77656082EB7360CEB3E368E64852AA6D929B8D206724C55E681` | `EAFD391E84980A1D8A020A0E5054C448` | 2026-12-10 16:38:31 | log |
| E6-014 | Process_Activity.log | Logs/Process_Activity.log | 139 | `4BD5102EA145234FD71DD2535EF75D0B7A6B5B602421EAEA639ACAAD52F695C8` | `B346F1845CC70768EE6F976E824B6BE9` | 2026-12-10 16:38:31 | log |
| E6-015 | Process_Snapshot.csv | Processos/Process_Snapshot.csv | 384 | `50AA955676E6A23FC27FE7B86DE7974F257961682BF60412838F5C34BF9F283B` | `AB457E160FAD4ED7BAD432312EF761C5` | 2026-12-10 16:38:32 | csv |
| E6-016 | Network_Indicators.csv | Rede/Network_Indicators.csv | 590 | `37DC06EC0A889052A074F47ACDD721FA3889F7FF77B6531376E052C9BC24D1F3` | `CF349F4D83AD2DF1E6C5D2E27E96D244` | 2026-12-10 16:38:31 | csv |

**Verificação de integridade (`analise/01_integridade_antes_depois.csv`):** a cópia feita logo após a geração foi comparada com o conteúdo final. Todos os arquivos pré-existentes permaneceram **IGUAIS**, exceto os que a execução dinâmica legitimamente alterou/criou (`analise/09_alteracoes_pos_execucao.csv`):

| Arquivo | Situação | Observação |
|---|---|---|
| `Nova_Evidencia\Logs\DNS_Simulation.log`, `File_Activity.log`, `Malware_Simulation.log`, `Process_Activity.log` | **ALTERADO** (linhas acrescentadas) | Escritas pelo `TechCorp_Sync_Diagnostic.exe` em 10/12/2026 16:40:50 |
| `Nova_Evidencia\Logs\simulation_report.txt` | **NOVO** | Criado pela execução (`SHA-256 A1F438BA…`) |
| `Network\C2_Traffic_Capture.pcapng` | **NOVO** | Captura loopback (13 pacotes), SHA-256 `1f367668eca6e902a54d8bfb41adad7ec17c1900e79e50bdaad9c972ed1c415c` |
| `Network\PktMon.etl` / `pktmon_captura_vazia_0pacotes.pcapng` | **NOVOS** | Captura pktmon sem pacotes (0) |

> **Hashes a preservar como estado original:** os da tabela acima (pré-execução). Os 4 logs alterados devem ser tratados como duas versões: *original* (cópia `LabForensic_copia`, antes da execução) e *pós-execução*.

**Hashes de referência da Missão 5 reproduzidos nesta execução** (confirmam que o gerador regenerado é idêntico ao relatório original): `Logs\EventViewer_CorpSync.csv` = `5A848F2D…34CE` (366 B); `Evidence\Timeline.csv` = `847738F1…0BFE2` (421 B); `Logs\CorpSync_Service.log` = `249961AF0FA5A76F3470460EF12000481B5AE9ECE10B46DDC1BFB7F36FD8A38F` (644 B, **com acentos corretos** após o ajuste de codificação UTF-8 com BOM dos scripts).

---

## 2. Cadeia de custódia (item 21)

| Data/Hora (local) | Responsável | Evidência | Ação | Hash/Controle | Observação |
|---|---|---|---|---|---|
| 2026-12-10 ~16:38 | André Lucas | Gerador Missão 5 (`.ps1`) | Execução como Administrador no host Windows | Manifesto: 14 arquivos | Substitui a FLARE-VM (ver 0) |
| 2026-12-10 16:38:33 | André Lucas | Todos os arquivos de `Nova_Evidencia` (E6-001…E6-016) | Geração dos artefatos fictícios (Missão 6) | `Manifest_SHA256_Missao6.csv` | Origem: script do professor |
| 2026-12-10 16:38–16:40 | André Lucas | `C:\LabForensic` inteiro | Cópia integral (`robocopy`) para `LabForensic_copia` | `01_integridade_antes_depois.csv` | Equivale ao snapshot |
| 2026-12-10 16:40:45 | André Lucas | E6-001…E6-016 | Cálculo de SHA-256/MD5, strings, EXIF, busca de URLs | `02_…`, `03_…`, `04_…`, `05_…` | Somente leitura |
| 2026-12-10 16:40:49 | André Lucas | E6-007 `TechCorp_Sync_Diagnostic.exe` | **Execução dinâmica única** | `06_execucao_dinamica.txt` + print `06_…png` | Logs e evento 1004 gerados |
| 2026-12-10 16:41 | André Lucas | Interface de rede | Tentativa de captura com `pktmon` | `08_pcap_log.txt` | 0 pacotes (loopback não suportado) |
| 2026-12-10 16:42:23 | André Lucas | Event Log *Application* | Gravação **suplementar** dos eventos 1001–1003 | `10_eventos_corpsync_final.csv` | Não originais (ver 0.1) |
| 2026-12-10 16:43:16 | André Lucas | `Network\C2_Traffic_Capture.pcapng` | Captura `dumpcap` em loopback do tráfego de laboratório | SHA-256 `1f367668…c415c` | 13 pacotes |
| 2026-12-10 16:45–16:50 | André Lucas | Wireshark / Event Viewer | Capturas de tela | `analise/prints/` | 3 prints |
| 2026-12-10 | André Lucas | Pacote final | Cópia da pasta `LabForensic_final` para o repositório do projeto | SHA-256 individuais (item 1) | — |

> Assinatura do perito responsável pendente. Modelo para preenchimento manual: `CADEIA_CUSTODIA_TEMPLATE.csv`.

---

## 3. Atividade A — Dados móveis (cenário simulado)

| Natureza (no cenário) | Artefatos | Fato observado |
|---|---|---|
| **Aplicativo/Configuração** | E6-001 `CorpSync_Config_Simulated.json`, E6-002 `corpsync_sync.cfg` | Definem `update_url=http://evil.example/update`, `beacon_url=http://hacker.example/beacon`, `user_agent=TechCorpSync/1.0`, intervalo 300 s; JSON "gerado_em 2026-12-09 09:16:00" |
| **Comunicação** | E6-004 `Nota_Interna_RH.txt`, E6-005 `Relatorio_Financeiro_Q3.txt`, E6-006 `Termo_Aceite_Update.txt`; (Missão 5) `Mobile_Simulated\messages_simulated.txt` | O relatório financeiro instrui a executar `TechCorp_Sync_Diagnostic.exe` "fora do canal oficial" (cf. alerta da nota de RH) — padrão de **engenharia social** |
| **Mídia** | E6-008…E6-010 (JPEG 900×550) | EXIF: tags 010E (descrição), 0131 (software "TECHCORP LAB GENERATOR"), 0132 (data), 8298 (copyright em `devil_warning.jpg`) |
| **Temporalidade** | EXIF 0132 (09:01, 09:02, 09:30), `mtime` dos documentos (09:05, 09:08, 09:20), carimbos dos logs | ver timeline (seção 9) |
| **Exclusão/fragmentação/ausência** | E6-003 `malware_strings.txt` | Trecho **truncado** de saída de ferramenta ("…http://evil.example/upd…", "…192.0.2.10:8…", "…TechCorpSync/…") — origem indeterminada; **ausência** do binário `CorpSync_Service.exe` e de qualquer registro de tráfego real |

**Para elevar a confiabilidade numa aquisição real:** imagem forense do disco (não só a pasta), `$MFT`/USN Journal, Prefetch/Amcache/ShimCache (execução real do .exe), logs de DNS/proxy/firewall, registros do servidor de e-mail (como o relatório chegou ao usuário) e fuso horário/relógio da estação.

---

## 4. Atividade B e item 12 — Análise estática do executável (E6-007)

**Ferramenta:** script PowerShell/Python (extração de strings ASCII + UTF-16, leitura do cabeçalho PE e dos metadados .NET). A descompilação com ILSpy foi feita depois (ver abaixo). Artefatos: `analise/04_strings_exe.txt`, `04_strings_exe_indicadores.txt`, `04_pe_info.txt`.

**Descompilação (ILSpy 11.2, fato):** `Program` é a única classe (`TechCorpLab.Program`, ponto de entrada `Main`, .NET Framework 4.0, AnyCPU). Referências do assembly: apenas `mscorlib` e `System`; os `using` são `System`, `System.Diagnostics`, `System.IO` e `System.Threading` — **nenhum `System.Net`**. As URLs, os IPs e o User-Agent são **constantes** (`FAKE_URL_1`, `FAKE_URL_2`, `FAKE_IP_1`, `FAKE_IP_2`, `FAKE_USER_AGENT`) que o `Main` apenas **escreve como texto** nos logs (`[SIMULACAO] HTTP request: …`, `Connection attempt: …`). O `Main` cria `..\Logs` em relação à pasta do executável, grava nos quatro logs, tenta criar a fonte `CorpSync_Service` e gravar um evento, escreve `simulation_report.txt` e exibe a mensagem "no real network connection was performed". Prints: `analise/prints/14_ilspy_program_constantes.png` e `14_ilspy_program_main.png`. **Limite:** a referência a `System.dll` existe (esse assembly contém tipos de rede), mas nenhum deles é usado no código.

**Ghidra 12.2 (análise estrutural, fato):** o zip oficial (`ghidra_12.2_PUBLIC_20261016.zip`, 569 712 708 bytes) teve o SHA-256 conferido com o da página de release (`2c2cd776…a7be67`) antes de ser extraído. O executável analisado foi uma **cópia** com SHA-256 idêntico ao original (`23fa9bc5…efc1fd`), importada em modo `analyzeHeadless` (análise automática em 15 s, sucesso) e lida por um script somente leitura (`scripts/ResumoTechCorp.java`). Resultado (`analise/15_ghidra_resumo.txt`): PE de 32 bits (x86), *image base* `0x00400000`, seções `.text`, `.rsrc` e `.reloc`; **único import: `MSCOREE.DLL` → `_CorExeMain`** (ponto de entrada de assembly .NET), sem biblioteca de rede; 5 funções reconhecidas (`Main`, `PrintBanner`, `Log`, `.ctor`, `entry`), coerentes com o `Program` descompilado no ILSpy; as únicas strings definidas são metadados do recurso de versão (`TechCorp_Sync_Diagnostic.exe`, versão 0.0.0.0). **Limite:** por ser um executável .NET, o Ghidra não decompila o CIL nem lista as strings do heap de *user strings*; o conteúdo do código e as constantes (URLs/IPs) vêm do ILSpy e das strings UTF-16 (`04_*`, `13_*`). O Ghidra confirma, portanto, a **estrutura** (imports mínimos, sem capacidade de rede nativa), não o comportamento.

**Cabeçalho:** assembly **.NET/CIL** (`BSJB` + `mscorlib`), 8 704 bytes; PE `TimeDateStamp` = **2026-12-10T19:38:32Z** (= 16:38:32 local, o instante da geração); versão 0.0.0.0.

**Referências do assembly (fato):** `System.IO` (`File`, `Directory`, `Path`, `WriteAllText`), `System.Diagnostics` (`EventLog`, `CreateEventSource`, `WriteEntry`), `System.Threading` (`Thread`), `Console`. **Não há** referência a `System.Net`, `Socket`, `HttpClient`, `WebRequest` — **o binário não tem capacidade de rede**. Constantes: `ANTI_ANALYSIS_MARKER`, `FAKE_IP_`, `FAKE_URL_`, `FAKE_USER_AGENT`, `SERVICE_NAME`.

| Indicador | Onde foi encontrado | O que indica | Evidência corroboradora necessária | Confiança |
|---|---|---|---|---|
| `http://evil.example/update` | strings UTF-16 do executável; E6-001/E6-002; E6-003 (truncada); `Malware_Simulation.log`; `simulation_report.txt` | URL de "atualização" **embutida/configurada** | Registro de DNS/proxy/firewall e PCAP com a resolução e requisição | **Alta** (presença) / **Baixa** (comunicação) |
| `http://hacker.example/beacon` | executável (UTF-16, offset ≈4713); E6-001/E6-002; `DNS_Simulation.log`; `Network_Indicators.csv`; `simulation_report.txt` | URL de "beacon" configurada; consulta DNS simulada registrada | Idem | **Alta** (presença) / **Baixa** (comunicação) |
| `192.0.2.10:8080` | executável; `Malware_Simulation.log` (tentativa de conexão simulada); `Network_Indicators.csv` | IP TEST-NET-1 (RFC 5737) | PCAP/NetFlow com o destino | **Média** |
| `198.51.100.20:443` | executável; log; `Network_Indicators.csv` | IP TEST-NET-2 | Idem | **Média** |
| `203.0.113.50:80` | **somente** `Network_Indicators.csv` | IP TEST-NET-3 **sem** correspondência no executável nem nos logs | Qualquer segunda fonte | **Baixa** (não corroborado) |
| `TechCorpSync/1.0` | executável; configs; `Malware_Simulation.log`; `malware_strings.txt` (truncada) | User-Agent simulado | PCAP com cabeçalho HTTP real | **Média** |
| `CHECK_SANDBOX_SIMULADO_NAO_FUNCIONAL` / `ANTI_ANALYSIS_MARKER` | executável; mensagem do evento 1004 | **Marcador** de evasão de sandbox — o próprio nome diz que **não é funcional** | Análise do código (ILSpy, feita): constante nomeada `ANTI_ANALYSIS_MARKER`, usada apenas como texto na mensagem do evento | **Alta** |
| `CorpSync_Service`, `DNS_Simulation.log`, `Malware_Simulation.log`, `Process_Activity.log`, `File_Activity.log`, `simulation_report.txt` | executável | Nomes de arquivos e fonte de eventos que o programa **escreve** | Logs gerados na execução (confirmado, seção 8) | **Alta** |

**Comparação com `CorpSync_Service` (Missão 5):** só existe o fonte `.c` — URL `http://192.168.56.20:8080/api/v1/sync`, UA `CorpSync-Lab/4.2.1`, serviço `CorpSync_Service`. **Não há IOC em comum** com o executável da Missão 6 (domínios, IPs e UA diferentes); o único vínculo é o **nome do serviço/fonte de eventos** `CorpSync_Service`.

---

## 5. Atividade C — Event Viewer

**Ferramenta:** `eventvwr.msc` (modo de exibição personalizado "TechCorp CorpSync_Service", filtro Application → fonte `CorpSync_Service`). **Print:** `analise/prints/12_event_viewer_corpsync.png`. Dados: `analise/10_eventos_corpsync_final.csv`.

| Horário | Evento | Fonte | Fato observado | Correlação | Interpretação |
|---|---|---|---|---|---|
| 10/12 16:40:50 | **1004** (Info) | CorpSync_Service | "Diagnostic module executed (simulation). Ref: CHECK_SANDBOX_SIMULADO_NAO_FUNCIONAL" | Mesmo segundo das linhas novas dos 4 logs; string existe no .exe | **Evento novo**, gerado pelo executável (fato) |
| 10/12 16:42:23 | 1001 (Info) | CorpSync_Service | "Service started successfully." | Equivale ao CSV da Missão 5 (08:41:12 em 31/08) | **Reconstruído** (ver 0.1) |
| 10/12 16:42:23 | 1002 (Aviso) | CorpSync_Service | "Access attempt: C:\Users\analyst\Documents\Financeiro.xlsx" | Equivale à Missão 5 (08:43:27) | Reconstruído |
| 10/12 16:42:23 | 1003 (Aviso) | CorpSync_Service | "Remote endpoint configured: 192.168.56.20:8080" | Equivale à Missão 5 (08:44:18); **IP ≠** dos indicadores da Missão 6 | Reconstruído |

Fato: o `EventViewer_CorpSync.csv` do pacote **nunca foi um export real** do visualizador — era um CSV gerado pelo script. **Interpretação:** o único evento genuinamente produzido pelo artefato novo é o **1004**.

---

## 6. Atividade D — Wireshark (arquivo `C2_Traffic_Capture.pcapng`)

**Ferramenta:** Wireshark 4.6 (GUI) + `tshark`; captura com `dumpcap` em `\Device\NPF_Loopback`. **Print:** `analise/prints/11_wireshark_http_pacote4.png`. Dados: `11_tshark_http.csv`, `11_tshark_todos_pacotes.txt`.

**Filtros usados:** (1) `http` — isolou a requisição (pacote 4) e a resposta (pacote 8); (2) listagem completa de pacotes via `tshark` (equivalente a `tcp.port == 8080`) — mostrou o fluxo completo: handshake (1–3), troca HTTP (4–8) e encerramento (10–13).

| Campo | Valor (fato) |
|---|---|
| IP origem / destino | 127.0.0.1 → 127.0.0.1 (loopback) |
| Portas / protocolo | 40544 → **8080** / TCP + HTTP/1.1 |
| Requisição | `GET /api/v1/sync`, `Host: 127.0.0.1:8080`, `User-Agent: CorpSync-Lab/4.2.1` |
| Resposta | `200 OK`, JSON (pacote 8) |
| Tamanho | 13 pacotes, 1 680 bytes |

| Indicador de rede | Valor | Pacote/fluxo | Correlação com o executável | Conclusão |
|---|---|---|---|---|
| Porta 8080 | 8080 | 1–13 | `192.0.2.10:8080` (porta igual, IP diferente) | Coincidência de porta; **não** prova relação |
| Caminho `/api/v1/sync` | — | 4 | Ausente no executável; presente no fonte `.c` da Missão 5 | Liga a captura ao **CorpSync (Missão 5)**, não à Missão 6 |
| User-Agent | `CorpSync-Lab/4.2.1` | 4 | Executável usa `TechCorpSync/1.0` | **Divergente** |
| IP destino | 127.0.0.1 | 1–13 | Executável: 192.0.2.10 / 198.51.100.20 | **Divergente** |
| Domínios `evil.example`/`hacker.example` | — | — | Presentes no executável | **Nenhuma consulta DNS nem conexão** na captura |

---

## 7. Análise de imagens (item 14) — PowerShell e ExifTool (`analise/05_exif_imagens.csv`, `analise/12_exiftool_devil_warning.txt`)

| Arquivo | 900×550 | 010E Descrição | 0131 Software | 0132 Data | 8298 Copyright |
|---|---|---|---|---|---|
| `devil_warning.jpg` (E6-008) | sim | "Simulated Malware Artifact" | TECHCORP LAB GENERATOR | **2026:12:09 09:30:00** | TECHCORP FORENSIC LAB |
| `Diagrama_Rede.jpg` (E6-009) | sim | "Diagrama ficticio de topologia" | TECHCORP LAB GENERATOR | 2026:12:09 09:01:00 | — |
| `Foto_Setor_TI.jpg` (E6-010) | sim | "Registro ficticio - posto WKS-TECHCORP-014" | TECHCORP LAB GENERATOR | 2026:12:09 09:02:00 | — |

**Fatos:** as três imagens têm o mesmo "software" e dimensões; o arquivo `devil_warning.jpg` tem data EXIF **09:30:00 — o mesmo minuto** do registro `CREATE` do executável em `File_Activity.log`. **Limitação:** o `mtime` do arquivo (2026-12-10 16:38:31) é posterior à data EXIF (2026-12-09) — metadado de câmera/software não tem a mesma confiabilidade do sistema de arquivos; EXIF é **editável**. O ExifTool 13.66 (`-a -u -g1`), executado depois sobre `devil_warning.jpg`, confirmou as mesmas tags (descrição, software, data de modificação, copyright) e **não listou nenhuma tag de GPS nem de fabricante de câmera**; o campo `Zone Identifier` listado vem da pasta de Downloads usada nesta execução (cópia obtida por download do repositório) e **não deve ser lido como indício sobre a origem da evidência original**.

---

## 8. Análise estática × dinâmica (item 13)

**Segunda execução com Process Monitor (fato, `analise/14_procmon_techcorp.csv`):** executada numa cópia (`TechCorp_Sync_Diagnostic.exe`, SHA-256 `23fa9bc5…c1fd`, igual ao original) em pasta separada, como Administrador, com o Procmon gravando em segundo plano. O processo (PID 20116) gerou **1 458 eventos em cerca de 1 segundo**, dos quais 0 de rede (TCP/UDP) e 0 gravações de registro; carregou apenas o runtime .NET e DLLs do sistema. As gravações em arquivo foram nos quatro logs e em `simulation_report.txt`, mais a saída do console redirecionada. O arquivo é filtrado pelo nome do processo; o restante da captura (cerca de 365 mil eventos de outros programas) foi descartado e não faz parte da evidência. **Limite:** é uma execução adicional, feita fora da evidência original; ela **não substitui** a execução de 16:40:49 descrita abaixo, e o evento do Event Viewer gerado por esta nova execução não foi examinado.

**Dinâmica (execução única em 10/12/2026 16:40:49; print `analise/prints/06_execucao_diagnostico.png`):** o console exibiu o banner "TECHCORP SECURITY INCIDENT — SIMULATED MALWARE ACTIVITY DETECTED", citou `evil.example` e `hacker.example`, declarou "NO REAL NETWORK CONNECTION WAS PERFORMED" e aguardou ENTER.

| Previsto na análise estática | Observado na execução | Consistência |
|---|---|---|
| Escreve em `Logs\Malware_Simulation.log` a sequência "Diagnostic iniciado → DNS query evil.example → HTTP request evil.example/update → Connection attempt 192.0.2.10:8080 e 198.51.100.20:443 → UA TechCorpSync/1.0" | Exatamente essas 6 linhas, todas em 16:40:50 | ✔ |
| `DNS_QUERY evil.example -> (nao resolvido, simulacao)` | Linha nova em `DNS_Simulation.log` | ✔ |
| `ACCESS_SIM Relatorio_Financeiro_Q3.txt` | Linha nova em `File_Activity.log` | ✔ |
| `PROCESS_RUN …` | Linha nova em `Process_Activity.log` | ✔ |
| `simulation_report.txt` e fonte `CorpSync_Service` | Arquivo criado; **evento 1004** | ✔ |
| Indicadores do relatório incluem `hacker.example/beacon` | Presente no relatório; **não há** linha de DNS/conexão para `hacker.example` na execução | ⚠ somente listado |
| Nenhuma capacidade de rede (sem `System.Net`; confirmado na descompilação) | Nenhuma conexão capturada (ver 10); **Process Monitor: 0 eventos TCP/UDP** do processo e nenhuma DLL de rede carregada (`ws2_32`, `winhttp`, `dnsapi`) | ✔ |

**Conclusão:** comportamento dinâmico **consistente** com a estática: o programa apenas **grava texto** (logs/relatório/evento). Novos arquivos criados: `simulation_report.txt`; arquivos alterados: 4 logs.

---

## 9. Linha do tempo (item 22)

Horários **do cenário** (2026-12-09) vêm dos logs/metadados; os da **execução real** (2026-12-10) vêm do Windows. As duas escalas **não se misturam**.

| Data/Hora | Artefato | Evento | Fonte | Evidência | Interpretação |
|---|---|---|---|---|---|
| 12-09 09:00 | `Process_Snapshot.csv` | `explorer.exe` (PID 1188) iniciou | Snapshot | E6-015 | Base da jornada |
| 12-09 09:01 | `Diagrama_Rede.jpg` | Data EXIF | EXIF | E6-009 | Metadado editável |
| 12-09 09:02 | `Foto_Setor_TI.jpg` | Data EXIF | EXIF | E6-010 | Idem |
| 12-09 09:05 | `Nota_Interna_RH.txt` | mtime | Sistema de arquivos | E6-004 | Alerta de RH anterior ao incidente |
| 12-09 09:08 | `Termo_Aceite_Update.txt` | mtime (usuário `jsilva`) | FS | E6-006 | Aceite da "atualização" |
| 12-09 09:14 | `Relatorio_Financeiro_Q3.txt` | `OPEN` por `jsilva-ficticio` | `File_Activity.log` | E6-012 | Usuário abre o relatório |
| 12-09 09:15 | idem | "Documento de referência acessado" | `Malware_Simulation.log` | E6-013 | Corrobora o OPEN (fonte diferente, mesma máquina) |
| 12-09 09:16 | `CorpSync_Config_Simulated.json` | `gerado_em`; DNS `evil.example` | JSON; `DNS_Simulation.log` | E6-001, E6-011 | Preparação do módulo |
| 12-09 09:17 | DNS | consulta `hacker.example` (não resolvido) | `DNS_Simulation.log` | E6-011 | — |
| 12-09 09:20 | `Relatorio_Financeiro_Q3.txt` | mtime (**após** o OPEN das 09:14) | FS | E6-005 | Arquivo modificado depois de aberto |
| **12-09 09:25** | `Process_Activity.log` / Snapshot | `PROCESS_START` do .exe, PID 4821 | Logs | E6-014, E6-015 | **Antes** da criação do .exe (inconsistência I1) |
| 12-09 09:29 | `Malware_Simulation.log` | "módulo disponibilizado em Executaveis\" | Log | E6-013 | — |
| 12-09 09:30 | `TechCorp_Sync_Diagnostic.exe`; `devil_warning.jpg` | `CREATE`; data EXIF | `File_Activity.log`; EXIF | E6-012, E6-008 | Corroboração cruzada de horário |
| 12-10 16:38:31–33 | Todos os arquivos | Geração dos artefatos | Script / `mtime` | Manifesto | **Momento real de criação** |
| 12-10 16:38:32 | .exe | PE TimeDateStamp (19:38:32Z) | Cabeçalho PE | `04_pe_info.txt` | Compilado na geração (I2) |
| 12-10 16:40:50 | 4 logs + `simulation_report.txt` + Evento 1004 | Execução do diagnóstico | Logs, Event Viewer | `09_…`, `10_…` | Execução dinâmica |
| 12-10 16:42:23 | Event Log | Eventos 1001–1003 (suplementares) | Event Viewer | `10_…` | Reconstruídos |
| 12-10 16:43:16 | `C2_Traffic_Capture.pcapng` | `GET /api/v1/sync` → 200 | PCAP | `11_tshark_http.csv` | Tráfego de laboratório (Missão 5) |

---

## 10. Investigação de URLs (item 15) — `analise/03_busca_urls_indicadores.csv`

Busca recursiva (`Select-String`) por `http://`, `https://`, `evil`, `hacker`, `CorpSync` em todo `C:\LabForensic`.

| URL / indicador | Onde ocorre | Só string? | Indicador? | Corroborada (≥2 fontes independentes)? | Comunicação registrada? |
|---|---|---|---|---|---|
| `http://evil.example/update` | .exe, 2 configs, `malware_strings.txt`, `Network_Indicators.csv`, log, relatório | Não | **Sim** | Parcial: .exe, configs e logs são **do mesmo gerador** (dependentes) | **Não** — só "DNS não resolvido (simulação)" |
| `http://hacker.example/beacon` | .exe, 2 configs, `Network_Indicators.csv`, `DNS_Simulation.log`, relatório | Não | Sim | Parcial (idem) | **Não** |
| `http://192.168.56.20:8080/api/v1/sync` | `CorpSync_Service.c` (Missão 5) | Sim (fonte) | Contexto Missão 5 | Evento 1003 + fonte `.c` | **Não** (a captura foi em 127.0.0.1) |
| `http://127.0.0.1:8080/api/v1/sync` | `generate_lab_http.ps1`, `lab_server.py`, PCAP | Não | Tráfego de laboratório | **Sim**: script + PCAP | **Sim**, mas local e de laboratório |

---

## 11. Desafio de correlação (item 16)

**Cadeia reconstruída:** Executável → String → URL → Log → Processo → Arquivo → Timestamp → PCAP

| Elo | Evidência | Situação |
|---|---|---|
| Executável → String | E6-007 contém `evil.example/update`, `192.0.2.10:8080`, UA `TechCorpSync/1.0` (UTF-16) | **Fato** |
| String → URL | As mesmas URLs aparecem em E6-001/E6-002 (configs) e E6-003 (trecho truncado) | **Fato** (porém as fontes derivam do mesmo gerador) |
| URL → Log | `DNS_Simulation.log` e `Malware_Simulation.log` citam as URLs; execução dinâmica reproduz as linhas | **Fato** (log escrito pelo próprio .exe) |
| Log → Processo | `Process_Activity.log` PID 4821 + Snapshot; mas o PID é de 12-09 e o `PROCESS_RUN` (12-10) não traz PID real | **Inferência** (e ver I1) |
| Processo → Arquivo | `File_Activity.log`: OPEN do relatório (09:14) → CREATE do .exe (09:30); `ACCESS_SIM` na execução | **Inferência** (o "acesso" na execução é apenas uma string) |
| Arquivo → Timestamp | Horários do `File_Activity.log` × EXIF 09:30 × mtime | Parcialmente coerente (I1, I2) |
| Timestamp → PCAP | O PCAP é de 12-10 16:43 e **não contém nenhum indicador do executável** (IP, domínio, UA) | **Elo ausente** — a ligação ao PCAP existe apenas pelo nome do serviço `CorpSync` |

---

## 12. Inconsistências (item 17)

| ID | Inconsistência (fato) | Hipóteses |
|---|---|---|
| **I1** | `PROCESS_START` do .exe às **09:25** (PID 4821) **antes** do `CREATE` às **09:30** e da disponibilização às **09:29**. O Snapshot admite: "registro pré-existente na estação". | **H1:** o processo era de **outra cópia/versão** anterior do binário (reimplantado/recriado depois). **H2:** **defasagem de relógio** ou fuso entre as fontes de log. **H3:** o registro de processo foi **inserido/alterado** (falsificação). **H4:** o `CREATE` registra a **recompilação**, não a primeira criação. |
| **I2** | PE `TimeDateStamp` (2026-12-10 19:38:32Z) e `mtime` do .exe (12-10 16:38:32) **posteriores** em ~31 h ao `CREATE` do log (12-09 09:30). | **H1:** carimbo reflete a **geração do laboratório**, não o cenário. **H2:** binário **recompilado/substituído** depois do evento. **H3:** carimbo PE forjado/determinístico. |
| **I3** | `Network_Indicators.csv` afirma que o UA `TechCorpSync/1.0` é "o mesmo da Missão 5", mas o PCAP e o fonte da Missão 5 usam `CorpSync-Lab/4.2.1`. | **H1:** erro de documentação do gerador. **H2:** dois componentes distintos (serviço × diagnóstico). **H3:** UA trocado para evitar detecção. |
| **I4** | `203.0.113.50:80` consta no CSV, mas **não** existe no .exe nem nos logs; `hacker.example` está no .exe e no DNS, mas **sem** conexão/HTTP registrado. | **H1:** indicador de **fonte externa** não corroborado. **H2:** funcionalidade não implementada/desativada. **H3:** CSV inflado/manipulado. |
| **I5** | `Relatorio_Financeiro_Q3.txt` com `mtime` **09:20**, depois do OPEN (09:14) e do "acesso" (09:15). | **H1:** salvo/editado após a leitura. **H2:** arquivo tocado por outra rotina. |
| **I6** | O roteiro pede comparar com `CorpSync_Service.exe` "já existente"; só há fonte `.c`. | **H1:** `gcc` ausente na geração. **H2:** binário removido/nunca entregue. |
| **I7** | Usuários distintos: `analyst` (Missão 5), `jsilva`/`jsilva-ficticio` (Missão 6). | **H1:** contas diferentes na mesma empresa. **H2:** mesma pessoa com alias. **H3:** simples variação do gerador. |

---

## 13. Perguntas investigativas (item 18)

1. **Fatos confirmados diretamente:** hashes; strings/URLs no .exe e nas configs; ausência de `System.Net`; linhas e arquivo gerados na execução; evento 1004; 13 pacotes HTTP locais.
2. **Apenas indicadores:** URLs/IPs/UA (presença ≠ uso); marcador de evasão de sandbox.
3. **Corroboração independente:** (a) execução dinâmica × análise estática (independentes quanto ao método); (b) EXIF 09:30 × `File_Activity.log` CREATE 09:30; (c) `File_Activity` OPEN × `Malware_Simulation` "documento acessado"; (d) PCAP × scripts de laboratório. Itens como configs/logs/CSV **derivam do mesmo gerador** (não são independentes).
4. **Executável × logs:** **Sim** — o .exe escreve os 4 logs e o relatório (observado).
5. **Executável × rede:** **Não comprovada** — sem capacidade de rede, sem DNS/conexão, PCAP sem seus indicadores.
6. **A URL no executável prova comunicação?** **Não.** Uma string só mostra que o texto existe; é preciso evidência de resolução DNS, conexão ou requisição (PCAP, proxy, firewall). Aqui o próprio log diz "não resolvido, simulação".
7. **Imagem na timeline?** Sim, via EXIF (09:01/09:02/09:30), mas como indício editável; o horário de `devil_warning.jpg` coincide com o CREATE do .exe.
8. **Metadados consistentes entre si?** Entre imagens: sim (software e dimensão). Entre EXIF e `mtime`: não (dias diferentes, explicável pela geração).
9. **Timestamps coerentes?** Parcialmente (ver I1, I2, I5).
10. **Inconsistências:** I1–I7.
11. **Comportamento × strings:** correspondem integralmente (seção 8).
12. **Evidências independentes:** ver item 3.
13. **Hipóteses sem comprovação:** comunicação real com os domínios; origem do relatório (e-mail); autoria; versão anterior do binário (I1); relação com o serviço da Missão 5.
14. **Evidência adicional necessária:** imagem de disco, USN/Prefetch/Amcache, logs de DNS/proxy/firewall, e-mail original, captura de rede **durante** a execução em interface real, binário `CorpSync_Service.exe`.
15. **Conclusão com maior sustentação:** o executável é um artefato **simulado** que apenas **registra** indicadores em texto/Event Log; **não há evidência de comunicação real**.

---

## 14. Resposta a incidente (item 23)

- **Artefato que iniciou a investigação:** o `Relatorio_Financeiro_Q3.txt` (E6-005), que instrui a executar o diagnóstico; seguido de `TechCorp_Sync_Diagnostic.exe` (E6-007).
- **Hash a preservar:** `TechCorp_Sync_Diagnostic.exe` SHA-256 `23FA9BC5857AD6442F3F6BC65C40E67680537D10CACCFEB0B6B899D242EFC1FD`; e o do relatório `B4ECDCA840FBB4433034BC9074DC9A343186D45903D59CF3F49AE32791D8F354`.
- **Indicadores:** `evil.example/update`, `hacker.example/beacon`, `192.0.2.10:8080`, `198.51.100.20:443`, `203.0.113.50:80`, `TechCorpSync/1.0`, marcador `CHECK_SANDBOX_SIMULADO_NAO_FUNCIONAL`.
- **Corroborados por mais de uma fonte:** `evil.example/update`, `hacker.example`, `192.0.2.10:8080`, `198.51.100.20:443`, UA `TechCorpSync/1.0` (exe + configs/logs) — com a ressalva de dependência entre as fontes. **Não** corroborado: `203.0.113.50:80`.
- **Comunicação real ou simulada?** **Somente simulada.** Sem `System.Net` no assembly; DNS "não resolvido, simulação"; `simulation_report.txt` declara "nenhuma conexão real"; PCAP sem os indicadores.
- **Arquivos criados na execução:** `Logs\simulation_report.txt` (novo); alterados: 4 logs; evento 1004 no Event Log.
- **Sequência temporal:** ver seção 9.
- **Preservar:** `C:\LabForensic` completo + cópia `LabForensic_copia`/`LabForensic_final`, PCAPs (inclusive o vazio), `PktMon.etl`, exports do Event Log, prints, scripts.
- **Evidência adicional:** ver pergunta 14.
- **Indeterminado:** versão anterior do binário (I1), autoria, entrega do relatório, relação com o serviço da Missão 5.

---

## 15. Matriz final de achados (item 19)

| ID | Achado | Evidência | Fato / Inferência / Hipótese | Confiança | Impacto | Recomendação |
|---|---|---|---|---|---|---|
| A1 | .exe contém URLs, IPs e UA de "C2" simulado | E6-007, `04_strings_*` | **Fato** | Alta | Médio | Bloquear/monitorar domínios em ambiente real |
| A2 | .exe **não tem capacidade de rede** (sem `System.Net`) | Metadados .NET; descompilação ILSpy; Process Monitor (0 eventos TCP/UDP) | **Fato** | Alta | Alto (reduz risco) | Confirmado com ILSpy e Procmon |
| A3 | Execução só gera texto/logs/evento 1004 | `09_…`, `10_…`, print 06 | **Fato** | Alta | Médio | Manter como exercício controlado |
| A4 | Estático e dinâmico consistentes | Seção 8 | **Fato** | Alta | Médio | — |
| A5 | Nenhuma comunicação de rede observada ligada ao .exe | PCAP, `simulation_report` | **Fato** (limitado) / **Inferência** de ausência | Média | Alto | Repetir captura **durante** a execução, em interface real |
| A6 | Relatório financeiro induz execução do .exe (engenharia social) | E6-005, E6-004 | **Inferência** | Média | Alto | Treinamento/filtro de e-mail |
| A7 | Inconsistência temporal PROCESS_START × CREATE | I1 | **Fato** (conflito) / **Hipóteses** | Alta (existência) | Médio | Coletar Prefetch/USN |
| A8 | Carimbo PE ≠ log CREATE | I2 | **Fato** / Hipótese | Alta | Baixo | — |
| A9 | `203.0.113.50` e `hacker.example` sem comunicação | I4 | **Fato** | Alta | Baixo | Solicitar logs de rede |
| A10 | Ligação ao serviço da Missão 5 só por nome | Seções 4, 6, 11 | **Inferência fraca** | Baixa | Médio | Obter binário `CorpSync_Service.exe` |
| A11 | Eventos 1001–1003 não eram originais do ambiente | Seção 0 | **Fato** | Alta | Alto (integridade) | Documentar na entrega |

---

## 16. Conclusão executiva (item 25)

Foi analisada a pasta `Nova_Evidencia` (16 arquivos, hashes SHA-256/MD5 registrados), em um host Windows 11 em substituição à FLARE-VM indisponível, com cópia integral e verificação de integridade antes e depois da execução. O executável `TechCorp_Sync_Diagnostic.exe` é um assembly .NET que contém URLs (`evil.example`, `hacker.example`), IPs de documentação e o User-Agent `TechCorpSync/1.0`, também presentes em configurações e logs. A execução dinâmica única apenas gravou linhas nos quatro logs, criou `simulation_report.txt` e registrou o evento 1004, de forma consistente com as strings da análise estática. O assembly não referencia `System.Net`, e a captura de rede em loopback não contém nenhum dos indicadores do executável; portanto a evidência sustenta apenas atividade **simulada**, sem comunicação real. Há inconsistências temporais (processo às 09:25 antes da criação do .exe às 09:30; carimbo de compilação ~31 h posterior) e um indicador não corroborado (`203.0.113.50`). Os elos executável→log→arquivo são confirmados; o elo até o PCAP depende somente do nome `CorpSync` e permanece não comprovado. Permanecem em aberto a origem do relatório, uma eventual versão anterior do binário e a relação com o serviço da Missão 5. As limitações incluem o fato de o Process Monitor ter acompanhado apenas uma segunda execução, numa cópia, e não a primeira, o uso do Autopsy apenas para conferência, o uso do Ghidra apenas como análise estrutural (o código .NET foi lido no ILSpy), a reconstrução dos eventos 1001–1003 e a ausência do `CorpSync_Service.exe`. Seriam solicitados ao cliente: imagem do disco, Prefetch/USN/Amcache, logs de DNS/proxy/firewall, o e-mail original e o binário do serviço.

---

## 17. Índice de entregas (item 24)

| Entrega | Onde está |
|---|---|
| Inventário e hashes | Seção 1; `analise/02_inventario_missao6.csv`; `evidencias_geradas/.../Hashes/` |
| Cadeia de custódia | Seção 2; `evidencias_geradas/.../Cadeia_Custodia/`; `CADEIA_CUSTODIA_TEMPLATE.csv` |
| Linha do tempo | Seção 9 |
| Capturas de tela | `analise/prints/06_execucao_diagnostico.png`, `11_wireshark_http_pacote4.png`, `12_event_viewer_corpsync.png`, `13_autopsy_executavel.png`, `14_ilspy_*.png`, `15_ghidra_codebrowser.png` |
| Análise estática/dinâmica (ILSpy, Ghidra e Process Monitor) | Seções 4 e 8; `analise/04_*`, `06_*`, `14_procmon_techcorp.csv`, `15_ghidra_resumo.txt`; prints `14_ilspy_*` e `15_ghidra_codebrowser.png`; `scripts/ResumoTechCorp.java` |
| Autopsy | Seções 1, 9 e 10 (PowerShell, primeira passagem); caso no Autopsy e `analise/prints/13_autopsy_executavel.png` |
| ExifTool | Seção 7; `analise/05_exif_imagens.csv` e `analise/12_exiftool_*.txt` |
| Event Viewer | Seção 5; print 12 |
| Wireshark | Seção 6; print 11; `evidencias_geradas/.../Network/C2_Traffic_Capture.pcapng` |
| URLs | Seção 10; `analise/03_busca_urls_indicadores.csv` |
| Matriz de achados | Seção 15 |
| Conclusão e limitações | Seções 16 e 0 |
| Scripts `.ps1` / `.bat` | `scripts/TECHCORP_GERAR_EVIDENCIAS.ps1`, `scripts/EXECUTAR_TECHCORP.bat`, `scripts/apoio/` (verificação, captura, execução dos geradores) e `../laboratorio/missao5/` |

![Execução dinâmica](analise/prints/06_execucao_diagnostico.png)
![Wireshark](analise/prints/11_wireshark_http_pacote4.png)
![Event Viewer](analise/prints/12_event_viewer_corpsync.png)
![Autopsy](analise/prints/13_autopsy_executavel.png)
![ILSpy — constantes](analise/prints/14_ilspy_program_constantes.png)
![ILSpy — Main](analise/prints/14_ilspy_program_main.png)
![Ghidra 12.2 — CodeBrowser](analise/prints/15_ghidra_codebrowser.png)
