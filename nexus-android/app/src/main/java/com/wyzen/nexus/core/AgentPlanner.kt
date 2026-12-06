package com.wyzen.nexus.core

data class PlanStep(val title: String, val detail: String, val requiresApproval: Boolean = false)

class AgentPlanner {
    fun createPlan(request: String): List<PlanStep> {
        val clean = request.trim()
        if (clean.isEmpty()) return emptyList()
        val steps = mutableListOf(
            PlanStep("Clarificar o resultado", "Definir o que significa concluir esta tarefa e identificar a informação em falta."),
            PlanStep("Dividir em etapas", "Organizar o trabalho numa sequência pequena, concreta e verificável."),
            PlanStep("Rever o plano", "Validar prioridades, recursos necessários e possíveis obstáculos.", true)
        )
        val sensitiveAction = Regex("\\b(pagar|comprar|publicar|enviar|apagar|eliminar|transferir)\\b", RegexOption.IGNORE_CASE)
        if (sensitiveAction.containsMatchIn(clean)) {
            steps += PlanStep("Confirmar antes de agir", "Nenhuma ação externa ou irreversível acontece sem a tua confirmação explícita.", true)
        }
        return steps
    }
}
