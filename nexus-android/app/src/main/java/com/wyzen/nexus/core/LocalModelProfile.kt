package com.wyzen.nexus.core

/**
 * Metadata for the first offline-model experiment.
 * This is a selection/profile only: no model file is bundled or downloaded yet.
 */
object LocalModelProfile {
    const val displayName = "SmolLM2 135M Instruct"
    const val fileName = "SmolLM2-135M-Instruct-Q4_K_M.gguf"
    const val quantization = "Q4_K_M"
    const val approximateSizeMb = 105
    const val sizeLabel = "cerca de 105 MB"
    const val contextTokens = 1024
    const val minimumRecommendedFreeStorageMb = 250
    const val sourceRepository = "QuantFactory/SmolLM2-135M-Instruct-GGUF"
    const val license = "Apache-2.0"
}
