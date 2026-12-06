package com.wyzen.nexus.core

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class AgentPlannerTest {
    private val planner = AgentPlanner()

    @Test
    fun blankRequestProducesNoSteps() {
        assertTrue(planner.createPlan("   ").isEmpty())
    }

    @Test
    fun ordinaryRequestProducesThreeSteps() {
        val plan = planner.createPlan("Quero aprender Kotlin")
        assertEquals(3, plan.size)
        assertTrue(plan.last().requiresApproval)
    }

    @Test
    fun sensitiveRequestAddsExplicitConfirmationStep() {
        val plan = planner.createPlan("Quero enviar uma mensagem")
        assertEquals(4, plan.size)
        assertTrue(plan.last().title.contains("Confirmar"))
        assertTrue(plan.last().requiresApproval)
    }

    @Test
    fun matchingIsCaseInsensitive() {
        assertEquals(4, planner.createPlan("PAGAR uma conta").size)
    }
}
