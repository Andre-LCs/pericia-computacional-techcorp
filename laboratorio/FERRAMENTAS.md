# Ferramentas e programas necessários

## Ambiente base
| Item | Uso | Onde obter |
|---|---|---|
| VirtualBox ou VMware | Hospedar a VM | virtualbox.org / vmware.com |
| FLARE-VM (Windows 10) | Laboratório de análise | github.com/mandiant/flare-vm |
| Snapshot da VM | Reverter o estado antes/depois | Recurso do hipervisor |
| Windows PowerShell 5.1+ | Executar os geradores `.ps1` | Nativo no Windows |
| Rede isolada (host-only) | Evitar tráfego real | Config. do hipervisor |

## Análise (Missões 5 e 6)
| Ferramenta | Para quê |
|---|---|
| Event Viewer (`eventvwr.msc`) | Eventos da fonte `CorpSync_Service` (Application) |
| Wireshark | Analisar `C2_Traffic_Capture.pcap(ng)`; filtros `http`, `tcp.port == 8080`, `ip.addr == 127.0.0.1` |
| `pktmon` (nativo) | Captura alternativa no Windows (`pktmon etl2pcap`) |
| Ghidra | Análise estática do executável / código (usado na Missão 6: Ghidra 12.2 + JDK 25, estrutura do PE e imports; para código .NET, usar o ILSpy) |
| ILSpy ou dnSpy | Análise do `.exe` .NET (Missão 6) |
| Sysinternals `strings` | Extração de strings de binários |
| Process Monitor / Process Explorer | Análise dinâmica |
| Autopsy / The Sleuth Kit | Exame geral, timeline, metadados |
| ExifTool | Metadados das imagens (`devil_warning.jpg` etc.) |
| EvtxECmd (Eric Zimmerman) | Alternativa ao Event Viewer |
| GCC (MinGW-w64) | Compilar `CorpSync_Service.c` (se ausente, o script gera só o fonte) |
| .NET Framework / `Add-Type` | Compilação do `TechCorp_Sync_Diagnostic.exe` (Missão 6) |
| Python 3 (opcional) | `lab_server.py` p/ gerar o tráfego HTTP local da captura |
| Visual Studio / VS Code | Leitura do código-fonte |

## Comandos úteis
```powershell
# Inventário e hashes
Get-ChildItem C:\LabForensic\Caso_TechCorp -Recurse -File |
  Get-FileHash -Algorithm SHA256 | Export-Csv hashes.csv -NoTypeInformation

# Busca de URLs / indicadores
Get-ChildItem -Recurse -File | Select-String -Pattern "http://","https://"
Get-ChildItem -Recurse -File | Select-String -Pattern "evil","hacker","CorpSync"

# Metadados de imagem
exiftool -a -u -g1 devil_warning.jpg
```

## Git / GitHub
`git` e, opcionalmente, `gh`.

## Instalação no Windows (winget)
```powershell
winget install --id SleuthKit.Autopsy -e
winget install --id icsharpcode.ILSpy -e
winget install --id OliverBetz.ExifTool -e
winget install --id Microsoft.Sysinternals.Strings -e
```
O pacote `Microsoft.Sysinternals.Suite` e o `ProcessMonitor` podem ser recusados pelo winget por divergência de hash do catálogo; nesse caso, baixe pelo site oficial da Sysinternals e confira a assinatura digital (`Get-AuthenticodeSignature`).

### Observações de uso
- **ILSpy (winget):** o atalho em `WinGet\Links\ILSpy.exe` é um link simbólico e falha com "ILSpy.dll does not exist". Abra o executável pelo caminho real, em `%LOCALAPPDATA%\Microsoft\WinGet\Packages\icsharpcode.ILSpy_*\ILSpy.exe`, e carregue o `.exe` por `File > Open`.
- **Process Monitor:** pede Administrador. Para não alterar a evidência original, execute o programa em uma **cópia** (o `TechCorp_Sync_Diagnostic.exe` grava em `..\Logs` em relação à sua própria pasta) e filtre a captura por `Process Name`.
