package com.wyzen.nexus

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.platform.LocalContext
import com.wyzen.nexus.core.LocalMemoryStore
import com.wyzen.nexus.core.LocalModelProfile
import com.wyzen.nexus.core.LocalModelDownloader
import android.app.DownloadManager
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.withContext
import com.wyzen.nexus.core.MemoryNote
import com.wyzen.nexus.core.AgentPlanner
import com.wyzen.nexus.core.DeviceDiagnostics
import com.wyzen.nexus.core.DeviceDiagnosticsReader

private val Ink = Color(0xFF090D16)
private val Panel = Color(0xFF151E2E)
private val Accent = Color(0xFF8795FF)
private val Muted = Color(0xFF9AA7BD)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent { NexusTheme { NexusHome() } }
    }
}

@Composable
private fun NexusTheme(content: @Composable () -> Unit) {
    MaterialTheme(colorScheme = darkColorScheme(
        background = Ink, surface = Panel, primary = Accent,
        onBackground = Color(0xFFEEF1FA), onSurface = Color(0xFFEEF1FA)
    ), content = content)
}

@Composable
private fun NexusHome() {
    val context = LocalContext.current
    val memory = remember { LocalMemoryStore(context.applicationContext) }
    var memoryEnabled by remember { mutableStateOf(memory.isEnabled()) }
    var memoryDraft by remember { mutableStateOf("") }
    var memoryRevision by remember { mutableIntStateOf(0) }
    var goal by remember { mutableStateOf("") }
    val planner = remember { AgentPlanner() }
    var plan by remember { mutableStateOf(emptyList<com.wyzen.nexus.core.PlanStep>()) }
    var submitted by remember { mutableStateOf("") }
    var diagnostics by remember { mutableStateOf<DeviceDiagnostics?>(null) }
    var showDownloadConfirm by remember { mutableStateOf(false) }
    var modelDownloadStarted by remember { mutableStateOf(false) }
    var downloadId by remember { mutableStateOf<Long?>(null) }
    var modelVerified by remember { mutableStateOf(false) }
    var downloadStatus by remember { mutableStateOf("Modelo ainda não descarregado.") }
    val notes: List<MemoryNote> = remember(memoryRevision, memoryEnabled) { memory.list() }

    if (showDownloadConfirm) {
        AlertDialog(
            onDismissRequest = { showDownloadConfirm = false },
            title = { Text("Descarregar modelo local?") },
            text = { Text("O ficheiro tem aproximadamente 105 MB. A transferência pode consumir pelo menos esse volume dos teus dados móveis. Não será iniciada sem a tua confirmação. Queres continuar?") },
            confirmButton = {
                Button(onClick = {
                    showDownloadConfirm = false
                    try {
                        downloadId = LocalModelDownloader.enqueue(context.applicationContext)
                        modelDownloadStarted = true
                        downloadStatus = "Transferência iniciada. Acompanha a notificação do Android."
                    } catch (error: Exception) {
                        downloadStatus = "Não foi possível iniciar a transferência."
                    }
                }) { Text("SIM, DESCARREGAR") }
            },
            dismissButton = { Button(onClick = { showDownloadConfirm = false }) { Text("CANCELAR") } }
        )
    }

    LaunchedEffect(downloadId) {
        val id = downloadId ?: return@LaunchedEffect
        while (true) {
            val state = withContext(Dispatchers.IO) { LocalModelDownloader.query(context, id) }
            if (state == null) {
                downloadStatus = "Não foi possível consultar a transferência."
                downloadId = null
                break
            }
            when (state.status) {
                DownloadManager.STATUS_PENDING -> downloadStatus = "A aguardar rede."
                DownloadManager.STATUS_RUNNING -> downloadStatus = "A descarregar. Acompanha também a notificação do Android."
                DownloadManager.STATUS_PAUSED -> downloadStatus = "Transferência pausada; verifica a ligação de dados."
                DownloadManager.STATUS_SUCCESSFUL -> {
                    val valid = withContext(Dispatchers.IO) { LocalModelDownloader.verifyDownloadedFile(context) }
                    modelVerified = valid
                    downloadStatus = if (valid) "Transferido e verificado por SHA-256. Falta instalar o motor de IA." else "Ficheiro inválido; foi apagado após a verificação."
                    downloadId = null
                    break
                }
                DownloadManager.STATUS_FAILED -> {
                    downloadStatus = "Falha na transferência. Podes voltar a tentar depois de reiniciar a aplicação."
                    downloadId = null
                    break
                }
            }
            delay(1200)
        }
    }
    Surface(modifier = Modifier.fillMaxSize(), color = Ink) {
        Column(
            modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 22.dp, vertical = 30.dp),
            verticalArrangement = Arrangement.spacedBy(22.dp)
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(7.dp)) {
                Text("WYZEN / INTELLIGENCE WORKSPACE", color = Accent, fontSize = 10.sp, fontWeight = FontWeight.Bold, letterSpacing = 2.sp)
                Text("NEXUS", color = Color(0xFFEEF1FA), fontSize = 42.sp, fontWeight = FontWeight.Black, letterSpacing = 7.sp)
                Text("As tuas ideias. Em movimento.", color = Muted, fontSize = 15.sp)
            }
            Column(
                modifier = Modifier.fillMaxWidth().background(Panel, RoundedCornerShape(20.dp)).padding(18.dp),
                verticalArrangement = Arrangement.spacedBy(14.dp)
            ) {
                Text("O QUE QUERES REALIZAR?", color = Muted, fontSize = 11.sp, fontWeight = FontWeight.Bold, letterSpacing = 1.5.sp)
                OutlinedTextField(
                    value = goal, onValueChange = { goal = it },
                    modifier = Modifier.fillMaxWidth(),
                    placeholder = { Text("Ex.: Quero aprender programação...", color = Muted) },
                    minLines = 4, shape = RoundedCornerShape(12.dp)
                )
                Button(
                    onClick = { submitted = goal.trim(); plan = planner.createPlan(submitted) },
                    enabled = goal.isNotBlank(),
                    modifier = Modifier.fillMaxWidth(),
                    colors = ButtonDefaults.buttonColors(containerColor = Accent, contentColor = Ink),
                    shape = RoundedCornerShape(12.dp)
                ) { Text("CRIAR PLANO  ↗", fontWeight = FontWeight.Bold) }
            }
            if (plan.isNotEmpty()) {
                Column(
                    modifier = Modifier.fillMaxWidth().background(Panel, RoundedCornerShape(20.dp)).padding(18.dp),
                    verticalArrangement = Arrangement.spacedBy(14.dp)
                ) {
                    Text("PLANO DE TRABALHO", color = Accent, fontSize = 11.sp, fontWeight = FontWeight.Bold, letterSpacing = 1.5.sp)
                    Text(submitted, fontSize = 18.sp, fontWeight = FontWeight.SemiBold)
                    plan.forEachIndexed { index, step ->
                        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                            Text((index + 1).toString().padStart(2, '0'), color = Accent, fontWeight = FontWeight.Bold)
                            Column(verticalArrangement = Arrangement.spacedBy(5.dp)) {
                                Text(step.title, fontWeight = FontWeight.SemiBold)
                                Text(step.detail, color = Muted, fontSize = 13.sp)
                                if (step.requiresApproval) Text("REQUER CONFIRMAÇÃO HUMANA", color = Color(0xFFE8BD72), fontSize = 9.sp, fontWeight = FontWeight.Bold)
                            }
                        }
                    }
                    Spacer(Modifier.height(2.dp))
                    Text("Demonstração local baseada em regras. Ainda não é uma IA generativa e não executa tarefas.", color = Muted, fontSize = 11.sp)
                }
            }
            Column(
                modifier = Modifier.fillMaxWidth().background(Panel, RoundedCornerShape(20.dp)).padding(18.dp),
                verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                Text("MODELO LOCAL PREPARADO", color = Accent, fontSize = 11.sp, fontWeight = FontWeight.Bold, letterSpacing = 1.5.sp)
                Text(LocalModelProfile.displayName, fontSize = 18.sp, fontWeight = FontWeight.SemiBold)
                Text("Ficheiro: ${LocalModelProfile.fileName}", color = Muted, fontSize = 11.sp)
                Text("Tamanho aproximado: ${LocalModelProfile.sizeLabel}. A instalação exigirá uma transferência única; não será iniciada sem confirmação.", color = Muted, fontSize = 12.sp)
                Text("Estado: $downloadStatus", color = if (modelVerified) Color(0xFF82D9A0) else Color(0xFFE8BD72), fontSize = 11.sp)
                Button(onClick = { showDownloadConfirm = true }, enabled = !modelDownloadStarted, modifier = Modifier.fillMaxWidth(), colors = ButtonDefaults.buttonColors(containerColor = Accent, contentColor = Ink)) { Text("DESCARREGAR MODELO (105 MB)") }
                Text("A transferência pode usar dados móveis. Só começa depois da tua confirmação; o Android mostrará o progresso na notificação de transferência.", color = Muted, fontSize = 11.sp)
                Text("Nota: o modelo foi treinado sobretudo para inglês. A qualidade em português pode ser fraca. Mesmo depois do download, falta integrar e testar o motor de inferência.", color = Muted, fontSize = 11.sp)
            }
            Column(
                modifier = Modifier.fillMaxWidth().background(Panel, RoundedCornerShape(20.dp)).padding(18.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Text("DIAGNÓSTICO DO TELEMÓVEL", color = Accent, fontSize = 11.sp, fontWeight = FontWeight.Bold, letterSpacing = 1.5.sp)
                Text("Verifica os recursos disponíveis antes de escolher e instalar um modelo de IA. Não faz downloads e não envia dados.", color = Muted, fontSize = 11.sp)
                Button(
                    onClick = { diagnostics = DeviceDiagnosticsReader.read(context) },
                    modifier = Modifier.fillMaxWidth(),
                    colors = ButtonDefaults.buttonColors(containerColor = Accent, contentColor = Ink)
                ) { Text("VERIFICAR COMPATIBILIDADE") }
                diagnostics?.let { info ->
                    Text("Android: ${info.androidVersion}", fontWeight = FontWeight.SemiBold)
                    Text("RAM total: ${info.totalRamMb} MB", color = Muted, fontSize = 13.sp)
                    Text("RAM disponível neste momento: ${info.availableRamMb} MB", color = Muted, fontSize = 13.sp)
                    Text("Limite de memória atribuído à aplicação: ${info.appMemoryClassMb} MB", color = Muted, fontSize = 13.sp)
                    Text("Armazenamento livre: ${info.freeStorageMb} MB", color = Muted, fontSize = 13.sp)
                    Text("Estes valores ajudam a estimar a compatibilidade; o desempenho real depende também do processador e do modelo.", color = Muted, fontSize = 10.sp)
                }
            }
            Column(
                modifier = Modifier.fillMaxWidth().background(Panel, RoundedCornerShape(20.dp)).padding(18.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Text("MEMÓRIA LOCAL", color = Accent, fontSize = 11.sp, fontWeight = FontWeight.Bold, letterSpacing = 1.5.sp)
                Row(horizontalArrangement = Arrangement.SpaceBetween, modifier = Modifier.fillMaxWidth()) {
                    Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Text("Ativar memória", fontWeight = FontWeight.SemiBold)
                        Text("Desativada por padrão. Ao desligar, todas as notas são apagadas.", color = Muted, fontSize = 11.sp)
                    }
                    Switch(checked = memoryEnabled, onCheckedChange = {
                        memory.setEnabled(it)
                        memoryEnabled = it
                        memoryRevision++
                    })
                }
                if (memoryEnabled) {
                    Text("Guarda apenas notas que adicionares. Ficam no armazenamento privado da aplicação e não são enviadas para a internet. Não guardes palavras-passe, dados bancários ou segredos. Esta versão não cifra as notas contra um dispositivo comprometido.", color = Muted, fontSize = 11.sp)
                    OutlinedTextField(
                        value = memoryDraft, onValueChange = { if (it.length <= 500) memoryDraft = it },
                        modifier = Modifier.fillMaxWidth(), minLines = 2,
                        placeholder = { Text("Uma preferência ou informação que queiras guardar...", color = Muted) }
                    )
                    Button(
                        onClick = {
                            if (memory.add(memoryDraft)) {
                                memoryDraft = ""
                                memoryRevision++
                            }
                        },
                        enabled = memoryDraft.isNotBlank() && notes.size < 50,
                        modifier = Modifier.fillMaxWidth(),
                        colors = ButtonDefaults.buttonColors(containerColor = Accent, contentColor = Ink)
                    ) { Text("GUARDAR NOTA") }
                    notes.forEach { note ->
                        var edited by remember(note.id, note.text) { mutableStateOf(note.text) }
                        Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                            OutlinedTextField(value = edited, onValueChange = { if (it.length <= 500) edited = it }, modifier = Modifier.fillMaxWidth(), minLines = 1)
                            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                Button(onClick = { if (memory.update(note.id, edited)) memoryRevision++ }, enabled = edited.isNotBlank()) { Text("Guardar edição") }
                                Button(onClick = { memory.delete(note.id); memoryRevision++ }, colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF633B49))) { Text("Apagar") }
                            }
                        }
                    }
                    Button(onClick = { memory.clear(); memoryRevision++ }, colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF633B49)), modifier = Modifier.fillMaxWidth()) { Text("APAGAR TODAS AS NOTAS") }
                }
            }
            Text("WY ZEN NEXUS · ANDROID NATIVO · v0.3.0", color = Muted, fontSize = 9.sp, letterSpacing = 1.sp)
        }
    }
}
