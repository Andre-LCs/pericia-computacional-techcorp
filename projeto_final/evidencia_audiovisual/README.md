# 4.1. Evidência Audiovisual — Análise dos Acontecimentos, Fatos e Interferências

- **Link da gravação:** https://www.encurtador.dev/redirecionamento/acesse.one/XW4LIh6 `[REVISAR: link encurtado não verificado — troque por YouTube/Drive/Stream definitivo e coloque o vídeo também no repositório ou em Release]`
- **Duração aproximada:** 3 minutos

## 4.1.1. Contextualização da demonstração

A evidência audiovisual apresentada corresponde ao registro demonstrativo das atividades desenvolvidas no ambiente de investigação forense do Caso TechCorp, utilizando uma máquina virtual com sistema operacional Windows 10, preparada com recursos do ambiente FLARE-VM.

O objetivo da gravação é apresentar a estrutura computacional utilizada na investigação, os artefatos digitais organizados, os registros de execução e os documentos técnicos que fundamentaram a análise dos acontecimentos simulados.

A investigação foi direcionada à identificação de atividades relacionadas ao serviço CorpSync_Service, associado a operações de sincronização, acesso a arquivos e comunicação com um endereço de rede previamente configurado.

A análise considerou diferentes fontes de informação, incluindo logs da aplicação, registros do sistema operacional, código-fonte, arquivos de configuração, artefatos móveis simulados, linha do tempo e documentação de integridade.

## 4.1.2. Cronologia dos acontecimentos identificados

A reconstrução dos fatos foi realizada a partir da correlação temporal dos registros disponíveis, permitindo identificar uma sequência de eventos associados à execução do serviço investigado.

**08h41min12s — Inicialização do serviço.** Primeiro acontecimento relevante: registro de inicialização do CorpSync_Service. Estabelece o ponto inicial da sequência e apresenta correspondência com registros associados ao Event Viewer.

**08h41min15s — Carregamento das configurações.** Antecede os demais registros de atividade e indica a preparação dos parâmetros necessários ao funcionamento da aplicação.

**08h42min03s — Registro associado ao usuário analyst.** Os artefatos simulados do CorpSync Mobile registraram uma solicitação de início da sincronização. A associação temporal permite relacionar a inicialização do serviço ao procedimento no ambiente móvel simulado. Esse registro não comprova, isoladamente, interação humana direta no momento indicado.

**08h43min27s — Tentativa de acesso ao arquivo Financeiro.xlsx.** Localizado no diretório de documentos do usuário analyst. É um possível ponto de interesse, mas a identificação da tentativa não comprova leitura integral, obtenção do conteúdo ou transferência para outro dispositivo.

**08h44min18s — Identificação do endpoint de comunicação.** Os registros indicaram o endereço 192.168.56.20, porta 8080, associado à configuração do serviço. A correspondência entre código-fonte, registros de execução e configurações móveis simuladas é um elemento importante de correlação técnica. O endereço foi tratado como endpoint configurado para o cenário laboratorial, sem que sua presença constitua comprovação de comunicação externa maliciosa.

**08h44min22s — Requisição HTTP de teste.** A documentação registra uma atividade HTTP de teste. Sua interpretação depende da verificação dos dados efetivamente registrados na captura de tráfego e não permite concluir que houve transmissão do arquivo financeiro.

**08h45min01s — Criação do arquivo temporário sync.tmp.** Indicador de atividade intermediária do serviço. Sem análise conclusiva de seu conteúdo, não é possível determinar que armazenou dados extraídos do Financeiro.xlsx.

**08h46min33s — Finalização da sincronização.** Também observada nos artefatos móveis simulados. A correspondência temporal reforça a consistência documental, mas não comprova, isoladamente, sucesso de todos os procedimentos ou transferência de informações sensíveis.

## 4.1.3. Fatos técnicos e correlação das evidências

A análise permitiu identificar relações entre os registros do CorpSync_Service, os eventos do sistema operacional e as informações de configuração do ambiente móvel simulado.

O código-fonte do serviço apresenta parâmetros relacionados ao usuário analyst, ao arquivo Financeiro.xlsx e ao endereço de comunicação utilizado no cenário. Os registros de execução documentam acontecimentos em horários específicos, enquanto a linha do tempo os organiza cronologicamente.

O arquivo de captura C2_Traffic_Capture.pcapng foi incluído no conjunto de materiais destinados à análise de rede. Sua existência como artefato deve ser diferenciada da comprovação do conteúdo de pacotes específicos, que exige inspeção técnica da captura.

A correlação permite reconstruir uma sequência coerente de atividades simuladas, mas exige cautela: registros compatíveis entre si não significam, necessariamente, comprovação de acesso indevido, exfiltração ou comprometimento efetivo de informações.

## 4.1.4. Interferências e dificuldades técnicas identificadas

- **Isolamento da VM** (sem internet): restringiu comunicações externas, mas dificultou a instalação de ferramentas adicionais.
- **Wireshark indisponível** no ambiente da gravação: impediu a demonstração visual da inspeção de pacotes. `[REVISAR: a apresentação contém prints do Wireshark — explicar que foram feitos em outro momento/ambiente]`
- **PktMon:** mensagens de erro ao consultar estado e executar comandos (estado atual indisponível; parâmetros inválidos).
- **GCC indisponível:** impediu compilar o código C; houve também dificuldades pontuais com PowerShell e geração de alguns arquivos.

Essas situações permitiram distinguir limitações de ferramentas de possíveis acontecimentos relacionados ao serviço. A apresentação audiovisual foi direcionada à demonstração dos arquivos existentes, da estrutura dos diretórios e dos documentos técnicos, evitando representar procedimentos não executados.

## 4.1.5. Integridade e rastreabilidade dos artefatos

A organização documental contemplou arquivos de identificação das evidências, manifesto de integridade e registros para reconstrução cronológica. O manifesto traz hashes SHA-256 como verificação de integridade, mas a confirmação depende da comparação efetiva entre os hashes registrados e os valores recalculados. O registro audiovisual funciona como evidência complementar à documentação e à cadeia de custódia.

## 4.1.6. Análise das possíveis interferências sobre os resultados

Os resultados foram interpretados considerando o ambiente virtual, a natureza simulada do incidente e as limitações técnicas. Os acontecimentos foram produzidos em cenário acadêmico, não constituindo comprovação de incidente real. Arquivos previamente gerados, registros de teste e parâmetros no código-fonte podem influenciar a interpretação. Registros temporais indicam sequência, não causa e efeito. O endereço de rede não pode ser classificado como destino de exfiltração apenas por estar associado ao serviço: isso exigiria análise de pacotes, conteúdo transmitido e confirmação do destino dos dados.

## 4.1.7. Resultados da evidência audiovisual

A gravação (~3 min) apresenta a estrutura do laboratório e os materiais técnicos, com navegação pelo sistema de arquivos da VM e apresentação dos componentes documentais. Não deve ser interpretada como reprodução integral dos acontecimentos descritos nos logs, que foram reconstruídos por análise documental. Seu valor é complementar: transparência da apresentação e identificação dos materiais que fundamentaram a análise.

## 4.1.8. Considerações finais

A análise organizou uma sequência cronológica (inicialização, tentativa de acesso ao Financeiro.xlsx, configuração de rede, arquivo temporário, finalização da sincronização). As interferências (conectividade, captura, compilação, comandos) foram consideradas, impedindo que situações não comprovadas fossem apresentadas como fatos conclusivos.
