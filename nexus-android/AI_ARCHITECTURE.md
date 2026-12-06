# WYZEN NEXUS — arquitetura de IA local

## Modelo experimental selecionado
- SmolLM2-135M-Instruct GGUF, quantização Q4_K_M
- Ficheiro: `SmolLM2-135M-Instruct.Q4_K_M.gguf`
- Tamanho publicado: 105 MB
- Origem: QuantFactory/SmolLM2-135M-Instruct-GGUF
- SHA-256 esperado: `8030f04528538d47bda434f6f0bdf3952c40a58123e4d5e755332f23731a8684`
- Contexto inicial proposto: 1.024 tokens
- O perfil está selecionado; o runtime de inferência ainda não está integrado.

## Transferência com dados móveis
A aplicação tem um fluxo de transferência que:
- Só inicia depois de o utilizador tocar no botão e confirmar a mensagem de 105 MB.
- Permite rede móvel ou Wi-Fi, sem exigir Wi-Fi.
- Não permite roaming.
- Usa o DownloadManager do Android e a notificação de sistema.
- Guarda o GGUF na pasta privada externa da aplicação.
- Verifica SHA-256 após a transferência através de LocalModelDownloader.verifyDownloadedFile; ficheiro inválido é apagado.

O download ainda não foi iniciado por esta alteração. O utilizador tem de confirmar no próprio telefone. O tamanho real transferido pode variar ligeiramente devido ao protocolo de rede.

## Compatibilidade e runtime
O utilizador informou que o dispositivo tem 4 GB de RAM. Isto não garante desempenho. A memória livre, processador, Android e contexto afetam o resultado.
O runtime planeado é llama.cpp Android. A integração JNI/NDK e carregamento real do GGUF ainda precisam de ser desenvolvidos e testados no aparelho.

## Limitações do modelo
SmolLM2 é orientado principalmente para inglês. A qualidade em português pode ser limitada. Não deve ser usado como fonte definitiva para decisões médicas, legais, financeiras ou de segurança.

## Segurança e privacidade
- Inferência futura deverá ser totalmente local e sem chamadas de rede.
- Nenhum download sem confirmação explícita.
- Nenhuma ação externa ou irreversível executada apenas por texto gerado.
- Não guardar segredos na memória local existente; as notas não têm cifragem própria.
