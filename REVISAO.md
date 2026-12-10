# Revisão técnica do projeto (antes de subir ao GitHub)

Feita em 10/12/2026. **Executado de verdade:** os dois geradores foram rodados em Windows (build 26100, PowerShell 5.1, Administrador) e também em PowerShell 7 (Linux) para conferência; foram comparados os hashes do relatório, compilado o `.c` e lidos os prints da apresentação. Imagens, `.exe` .NET e o `.bat` foram testados no Windows.

## 1. O que está correto (verificado)
| Item | Resultado |
|---|---|
| Sintaxe dos 2 `.ps1` | OK |
| Missão 5 executa até o fim | OK (12 arquivos base + `.exe` se houver GCC, senão `CorpSync_Service_SOURCE_ONLY.txt`) |
| `CorpSync_Service.c` | Compila e imprime exatamente os indicadores citados (IP, URL, alvo, user, UA) |
| Hash de `EventViewer_CorpSync.csv` (366 B) | **Reproduzido idêntico** ao do relatório |
| Hash de `Timeline.csv` (421 B) | **Reproduzido idêntico** ao do relatório |
| Manifesto de "14 arquivos" | Plausível: 12 base + `SOURCE_ONLY.txt` + `pktmon_capture_steps.txt` (ambos aparecem no print do manifesto). Não inclui `.exe` nem PCAP |
| Missão 6 executa até o fim | OK nas partes de texto/CSV/JSON/logs; C# só falha aqui por `EventLog` ser Windows-only |

## 2. Problemas que precisam ser corrigidos (por prioridade)

### A. Acentos corrompidos nas evidências e nos prints  (alto)
Os prints do log, README, mensagens móveis e `Timeline` mostram `ConfiguraÃ§Ã£o`, `UsuÃ¡rio`, `sincronizaÃ§Ã£o`. Causa: o Windows PowerShell 5.1 lê `.ps1` UTF-8 **sem BOM** como ANSI. Consequência: o hash de `CorpSync_Service.log` (656 B) e de `CASE_README.txt` **não é reproduzível** a partir do script lido como UTF-8 (o meu recálculo deu 644 B). Não é fraude nem erro de hash: é o arquivo gerado já corrompido.
**Opções:** (1) manter e declarar no relatório como limitação de codificação; (2) corrigir salvando o `.ps1` como *UTF-8 with BOM*, regenerar tudo e **refazer hashes, prints e custódia**. Recomendo (1) se o prazo estiver fechado, (2) se ainda puderem refazer.

### B. "Eventos do Windows" são, na verdade, o CSV  (alto)
O script grava no Application log com fonte **`Windows PowerShell`** (texto `[LAB][CorpSync_Service][ID=100x]`), com a **hora real da execução**, não 08:41:12 de 31/08. A fonte `CorpSync_Service` e os horários 08:41:12/08:43:27/08:44:18 só existem em `EventViewer_CorpSync.csv`. O slide 26 ("Event Viewer — eventos do Windows") mostra o CSV, não o Event Viewer. O artigo (3.1 e 4) e o relatório (item 7) dizem "eventos do Windows / fonte CorpSync_Service".
**Corrigir:** escrever "exportação dos eventos simulados (CSV)" e, se quiserem print real, usar `Get-WinEvent -FilterHashtable @{LogName='Application';ProviderName='Windows PowerShell'} | ? Message -like '*[LAB]*'` (precisa de admin) e explicar a diferença de horário.

### C. `CorpSync_Service.exe` não existiu  (alto)
O PDF de cadeia de custódia e o artigo (3.1) listam o `.exe` como artefato identificado; o relatório diz que ele **não consta** (sem GCC na VM). Padronizar: análise estática feita sobre o `.c`; o `.exe` não foi gerado.

### D. PCAP  (médio)
- `.pcap` (artigo, roteiro, slides) vs `.pcapng` (script, relatório): padronizar `.pcapng`.
- O script **não captura tráfego**; o PCAP (948 B) foi feito à parte. Documentar *como* (Wireshark em loopback + `lab_server.py`/`generate_lab_http.ps1`).
- Datas: arquivo é de 01/09/2026 22:50 (print); a custódia o registra recebido em 09/09 13:10. Explicar.
- 4.1.4 diz que o Wireshark estava indisponível na gravação, mas a apresentação traz prints do Wireshark. Esclarecer (outro momento/ambiente).

### E. Custódia e equipe  (médio)
Responsável está como "Equipe de investigação". Preencham nomes reais, hora de cada transferência e local de armazenamento (o próprio PDF admite essa lacuna). Capa da apresentação: faltam **Perito de Aquisição** e **Perito de Análise**.

### F. Artigo (`projeto_final/artigo`)  (médio)
- Título "Metologia" → "Metodologia".
- Frase truncada no 1º parágrafo da metodologia ("...necessários para inicialmente, realizou-se...") e final redundante.
- ISO/IEC 27042:2015 é citada, mas não está nas referências; Nelson et al. está nas referências e não é citado.
- Link de Kent era um **anúncio do Google** (substituído pelo DOI oficial do NIST SP 800-86); o de Carrier apontava para um PDF hospedado de forma não oficial (removido por precaução de direitos autorais).
- Autores NIST SP 800-86 no ABNT: Kent, Chevalier, Grance, Dang (o "et al." cobre).

## 3. Missão 6 — situação (atualizada)
Os dois geradores foram executados de verdade em um host Windows (a FLARE-VM não estava disponível) e a Missão 6 foi analisada: ver `missao6_complementar/RELATORIO_TECNICO_MISSAO6.md`.

Efeitos sobre a Missão 5:
- **Acentos (item A):** corrigido nos scripts (UTF-8 com BOM). Com a evidência regenerada, `CorpSync_Service.log` = 644 B e `CASE_README.txt` = 679 B, hashes `249961AF…` e `139ED7CC…`. Os prints e hashes antigos que mostram `Ã§Ã£` **não valem mais**; hashes de `EventViewer_CorpSync.csv` e `Timeline.csv` continuam idênticos aos do relatório.
- **Eventos do Windows (item B) — confirmado e mais grave:** o script da Missão 5 **nunca** grava 1001–1003 no Event Viewer (a fonte "Windows PowerShell" é recusada e o erro é silenciado). Só o evento 1004 (gerado pelo executável da Missão 6) é genuíno. Na Missão 6, 1001–1003 foram reproduzidos por uma etapa suplementar, declarada no relatório.
- **PCAP (item D):** o `pktmon` não captura loopback (0 pacotes); a captura funcional foi feita com `dumpcap`/Wireshark em `\Device\NPF_Loopback` (13 pacotes: `GET /api/v1/sync`, Host `127.0.0.1:8080`, UA `CorpSync-Lab/4.2.1`).

Achados dos scripts da Missão 6 (usados nas inconsistências do relatório):
- `Network_Indicators.csv` afirma que o UA `TechCorpSync/1.0` é "o mesmo da Missão 5"; na Missão 5 é `CorpSync-Lab/4.2.1`. IPs/URLs também diferem.
- Timestamps da Missão 6 são relativos a "ontem 09:00" (2026-12-09 nesta execução); os da Missão 5 são fixos (31/08/2026).
- Relatório financeiro com mtime 09:20 depois do acesso 09:14/09:15; processo PID 4821 às 09:25 antes do CREATE do .exe às 09:30; carimbo PE posterior ao CREATE.
- O roteiro manda comparar com um `CorpSync_Service.exe` inexistente (só há o fonte `.c`).
- A pasta `_Professor_Missao6` (código-fonte do "malware") **não foi incluída** neste repositório; só publiquem com autorização do professor.

## 4. Checklist antes do GitHub
- [ ] Decidir A (codificação) e B/C/D (redação) e ajustar apresentação, relatório e artigo
- [ ] (Opcional) repetir na FLARE-VM com snapshot e comparar com `analise/`
- [ ] Preencher custódia com nomes/horários reais
- [ ] Preencher peritos na capa
- [ ] Trocar o link encurtado do vídeo pelo definitivo
- [x] Missão 6: analisada e incluída (conferir custódia)
- [ ] Conferir se o professor permite repositório **público**
