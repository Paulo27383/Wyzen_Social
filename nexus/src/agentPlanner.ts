export type PlannedStep = {
  id: string;
  title: string;
  detail: string;
  requiresApproval: boolean;
};

export type Plan = {
  summary: string;
  steps: PlannedStep[];
  notice: string;
};

/**
 * Safe deterministic MVP planner.
 * This is intentionally not presented as a generative AI model.
 * A model provider can replace this implementation behind the same interface.
 */
export function createPlan(rawRequest: string): Plan {
  const request = rawRequest.trim();
  const normalized = request.toLocaleLowerCase("pt-PT");

  if (!request) {
    return {
      summary: "Escreve uma tarefa para eu a organizar.",
      steps: [],
      notice: "O planeador atual usa regras locais; ainda não existe um modelo generativo ligado."
    };
  }

  const steps: PlannedStep[] = [
    {
      id: "understand",
      title: "Compreender o objetivo",
      detail: "Identificar o resultado esperado e as informações que faltam.",
      requiresApproval: false
    },
    {
      id: "prepare",
      title: "Preparar um plano",
      detail: "Dividir o pedido em passos pequenos, ordenados e verificáveis.",
      requiresApproval: false
    },
    {
      id: "review",
      title: "Rever antes de agir",
      detail: "Mostrar o plano e pedir confirmação antes de qualquer ação externa.",
      requiresApproval: true
    }
  ];

  if (/(publicar|enviar|mensagem|comprar|apagar|eliminar|transferir|pagar)/i.test(normalized)) {
    steps.push({
      id: "confirm",
      title: "Confirmar ação sensível",
      detail: "Nenhuma publicação, mensagem, compra, eliminação ou pagamento será executado sem confirmação explícita.",
      requiresApproval: true
    });
  }

  return {
    summary: `Plano inicial para: “${request}”`,
    steps,
    notice: "Protótipo inicial: estes passos organizam o pedido, mas ainda não executam ações nem consultam serviços externos."
  };
}
