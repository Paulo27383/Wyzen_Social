# WYZEN NEXUS — arquitetura de IA local

## Perfil experimental selecionado
- Modelo: SmolLM2-135M-Instruct em GGUF
- Quantização: Q4_K_M
- Ficheiro: `SmolLM2-135M-Instruct-Q4_K_M.gguf`
- Tamanho de referência: aproximadamente 105 MB
- Repositório de origem: `QuantFactory/SmolLM2-135M-Instruct-GGUF`
- Licença declarada: Apache-2.0
- Contexto inicial conservador para testes: 1.024 tokens
- Armazenamento livre recomendado antes de instalar: pelo menos 250 MB

O perfil é apenas uma seleção técnica. **Ainda não existe download, ficheiro GGUF, runtime ou inferência local nesta versão.** A aplicação não deve afirmar que a IA offline está instalada ou funcional.

## Compatibilidade do dispositivo
O utilizador informou que o telefone tem 4 GB de RAM. Isto permite testar um modelo de 135 milhões de parâmetros, mas não garante velocidade nem estabilidade: Android, aplicações abertas, memória realmente disponível, processador e tamanho do contexto influenciam o resultado. A aplicação já possui diagnóstico de RAM disponível e armazenamento livre para uma medição real no próprio aparelho.

## Próximas etapas obrigatórias
1. Corrigir e validar a compilação Android e os testes unitários.
2. Integrar o runtime Android nativo baseado em llama.cpp, compilado para a ABI real do telefone; não usar Expo, React Native ou Metro.
3. Implementar instalação explícita do GGUF para armazenamento privado da aplicação, com confirmação clara de consumo de aproximadamente 105 MB de dados móveis, progresso, verificação de ficheiro e opção de cancelar.
4. Carregar o modelo com contexto limitado (começar em 1.024 tokens), poucos threads e libertação de memória ao sair.
5. Testar em aparelho real: arranque, latência, RAM máxima, aquecimento, bateria, respostas em português e recuperação após falta de memória.
6. Só depois apresentar a função como IA local operacional.

## Limitações conhecidas
SmolLM2 foi treinado principalmente para inglês. As respostas em português podem ser fracas ou inconsistentes. Não é adequado para decisões financeiras, médicas, legais ou de segurança sem verificação humana.

## Privacidade e segurança
- O modelo deverá executar localmente e sem chamadas de rede durante a inferência.
- Nenhum download será iniciado sem ação e confirmação explícitas do utilizador.
- Nunca executar ações externas apenas com base em texto gerado.
- Não guardar palavras-passe, dados bancários ou segredos na memória local.
- A memória local existente é opt-in e não está cifrada contra um dispositivo comprometido.
