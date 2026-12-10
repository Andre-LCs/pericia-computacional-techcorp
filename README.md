<p align="center"><img src="assets/emblema_forense.png" width="200" alt="Emblema forense"></p>

# Projeto Integrador — Perícia Computacional (Caso TechCorp)

Investigação forense em laboratório controlado (FLARE-VM / Windows) sobre o componente fictício **CorpSync_Service**. Curso: Análise e Desenvolvimento de Sistemas · Orientador: Geovane.

> ⚠️ Antes de publicar, leia **[REVISAO.md](REVISAO.md)** (problemas encontrados e checklist).

## Equipe
| Função | Integrante |
|---|---|
| Gestor do Projeto | André Lucas |
| Analista de Sistemas e Ferramentas | Ana Luiza Jesus |
| Analista de Documentação e Relatório | Marcelo Maciel |
| Perito de Aquisição e Preservação | _(preencher)_ |
| Perito de Análise Forense | _(preencher)_ |

## Estrutura
```
projeto_final/              ← ENTREGA (Missão 5)
  artigo/                   objetivos, referencial, metodologia, resultados
  apresentacao/             slides (PDF)
  relatorio/                relatório forense + cadeia de custódia
  evidencia_audiovisual/    seção 4.1 e link do vídeo
  Cronograma_Pericia_Computacional.pdf
laboratorio/
  missao5/                  scripts que geram as evidências (.bat + .ps1)
  FERRAMENTAS.md            programas necessários
missao6_complementar/       Missão 6 (Investigação Complementar)
  RELATORIO_TECNICO_MISSAO6.md   relatório técnico (+ .docx e .pdf)
  evidencias_geradas/            evidências regeneradas e executadas
  analise/                       hashes, strings, EXIF, eventos, PCAP e prints/
  scripts/                       geradores (.bat/.ps1) e scripts de apoio
REVISAO.md
```

## Reproduzir (somente na FLARE-VM isolada, com snapshot)
1. Copie `laboratorio/missao5/*` para uma pasta da VM (`.bat` e `.ps1` juntos). **O `.bat` apaga a si mesmo e o `.ps1` ao final** — nunca rode direto do repositório.
2. Execute `Generate-ForensicArtifacts_FLAREVM.bat` (idealmente como Administrador).
3. Evidências em `C:\LabForensic\Caso_TechCorp\{Evidence,Logs,Network,Mobile_Simulated,Tools}` e `Manifest_SHA256.csv`.
4. Análise: Event Viewer, Wireshark (`http`, `tcp.port == 8080`, `ip.addr == 127.0.0.1`), código `.c`, hashes.

## Conclusão
Comprovados: início do serviço, tentativa de acesso a `Financeiro.xlsx`, endpoint `192.168.56.20:8080` configurado e requisição HTTP **local** (`127.0.0.1`, UA `CorpSync-Lab/4.2.1`). **Indeterminados:** comunicação com o IP remoto, leitura/transferência do arquivo e caráter malicioso. Todos os dados são fictícios.
