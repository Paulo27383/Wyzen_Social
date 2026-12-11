# WYZEN DEVICE RECOVERY USB LINK

## Objetivo
Aplicação Android independente para diagnóstico USB offline. O telefone controlador funciona como USB Host e enumera descritores de um telefone ligado por cabo USB-C–USB-C ou por adaptador USB-C OTG.

## O que a primeira versão faz
- Verifica se o controlador anuncia suporte Android USB Host.
- Enumera dispositivos USB apresentados ao Android.
- Lê VID/PID, fabricante/produto quando disponibilizados, classe USB, interfaces e endpoints.
- Gera relatório local e permite partilhá-lo.
- Funciona sem Internet e não requer instalação da WYZEN no telefone de destino.

## Limites importantes
- USB-C–USB-C depende da negociação de papéis USB/USB-C: o controlador tem de assumir Host. O adaptador OTG também depende de suporte Host no controlador.
- Um telefone bloqueado pode não expor interfaces úteis ou descritores suficientes para identificar o modelo comercial.
- A enumeração não dá acesso automático a ficheiros, dados privados ou à sessão Android.
- ADB requer depuração USB previamente ativada e autorização RSA no dispositivo de destino em Android moderno. Um telefone bloqueado normalmente não permite aceitar um pedido novo de autorização.
- Fastboot/bootloader varia por fabricante; bootloader bloqueado impede operações de flashing não autorizadas. A aplicação não envia comandos fastboot nem altera partições.
- Não remove PIN, padrão, senha, FRP ou Activation Lock; não tenta contornar segurança nem extrair dados protegidos.
- Reposição de fábrica pode apagar dados e não remove necessariamente a proteção de conta.

## Procedimento de ligação
1. Instala e abre WYZEN DEVICE RECOVERY USB LINK no Android controlador.
2. Confirma que o controlador suporta USB Host/OTG.
3. Método A — USB-C para USB-C: usa um cabo USB-C com fios de dados. O controlador precisa negociar o papel USB Host; se os dois telefones assumirem Device ou a negociação falhar, não haverá enumeração.
4. Método B — OTG: liga um adaptador USB-C OTG ao controlador e depois usa um cabo USB de dados compatível com o telefone de destino.
5. Liga o telefone de destino, aguarda a enumeração e toca em DETECTAR / ATUALIZAR LIGAÇÃO.
6. Se aparecer um dispositivo, consulta VID/PID e descritores. Se não aparecer, experimenta outro cabo de dados/adaptador e confirma suporte Host.
7. Usa PARTILHAR RELATÓRIO para guardar ou enviar o diagnóstico.

A aplicação não consegue forçar o papel USB Host/Device, acordar todas as portas USB, ativar depuração USB remotamente nem aceitar diálogos no ecrã bloqueado.

## Testes necessários em hardware
1. Controlador Android com USB Host/OTG confirmado.
2. Cabo USB-C–USB-C de dados, não apenas de carga.
3. Adaptador USB-C OTG + cabo de dados.
4. Alvo Android desbloqueado com MTP/USB normal.
5. Alvo Android bloqueado, observando apenas os descritores que o sistema expõe.
6. Verificar desconexão/reconexão, dispositivos sem nomes USB e ausência de Host.

## Próxima evolução
- Base offline versionada de procedimentos oficiais por fabricante/modelo.
- Catálogo de compatibilidade VID/PID baseado em fontes verificadas, sem inferir modelo a partir de identificadores ambíguos.
- Guia passo a passo para recuperação oficial de conta e suporte OEM.
- Testes de compatibilidade por marca e versão Android.

A versão inicial é diagnóstico USB real via Android UsbManager; não é um desbloqueador universal nem um serviço de reparação garantido.
