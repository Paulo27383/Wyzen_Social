# Wyzen Nexus — arquitetura de IA proposta

## Contratos
A camada de interface não deve depender de um fornecedor específico. A integração futura deve implementar um contrato `ModelEngine` com:
- disponibilidade e capacidade do modelo;
- geração incremental/cancelável;
- limites explícitos de contexto e saída;
- indicação de execução local ou remota;
- erros de falta de memória, modelo ausente e cancelamento.

## Prioridade: modelo no dispositivo
1. Medir RAM disponível, armazenamento e versão Android em dispositivos reais.
2. Comparar runtimes Android mantidos e modelos pequenos com licença compatível.
3. Testar qualidade em português, latência, consumo de RAM, bateria e tamanho do download.
4. Só então escolher runtime/modelo e adicionar fluxo explícito de instalação do pacote de modelo.

## Segurança
- Nunca executar ferramentas por texto gerado sem validação.
- Permissões mínimas por ferramenta.
- Pré-visualização e confirmação explícita para ações externas ou irreversíveis.
- Separar memória local opt-in do contexto de cada conversa.
- Permitir consultar, editar, apagar notas e desligar a memória.
- Não enviar notas locais a qualquer serviço sem consentimento informado e separado.

## Estado
Esta documentação descreve o desenho futuro; nenhum modelo generativo está integrado nesta versão.
