package ao.wyzen.formlab

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent { FormLabScreen() }
    }
}

@Composable
private fun FormLabScreen() {
    var apiUrl by remember { mutableStateOf("") }
    var template by remember { mutableStateOf("social") }
    var link by remember { mutableStateOf("") }
    var status by remember { mutableStateOf("Configura o endereço HTTPS do servidor WYZEN para criar links públicos.") }
    var loading by remember { mutableStateOf(false) }
    val scope = rememberCoroutineScope()
    val context = LocalContext.current
    val templates = listOf("social" to "Feed social (demonstração)", "photos" to "Galeria de fotos (demonstração)", "chat" to "Mensagens (demonstração)", "store" to "Loja online (demonstração)", "video" to "Vídeos curtos (demonstração)")

    MaterialTheme(colorScheme = darkColorScheme()) {
        Surface(Modifier.fillMaxSize()) {
            Column(
                Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(22.dp),
                verticalArrangement = Arrangement.spacedBy(14.dp)
            ) {
                Text("WYZEN FORM LAB", style = MaterialTheme.typography.headlineMedium)
                Text("Gerador de links para testes autorizados", style = MaterialTheme.typography.titleMedium)
                Card {
                    Column(Modifier.padding(14.dp)) {
                        Text("AMBIENTE DE TESTE", style = MaterialTheme.typography.titleSmall)
                        Text("Modelos visuais independentes inspirados em categorias de aplicações. Identificam sempre o teste e nunca pedem palavras-passe.")
                    }
                }
                OutlinedTextField(
                    value = apiUrl,
                    onValueChange = { apiUrl = it.trim(); link = "" },
                    modifier = Modifier.fillMaxWidth(),
                    label = { Text("URL HTTPS da API") },
                    placeholder = { Text("https://servidor.example") },
                    singleLine = true
                )
                Text("Escolhe as características visuais", style = MaterialTheme.typography.titleMedium)
                templates.forEach { (key, label) ->
                    Row(verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                        RadioButton(selected = template == key, onClick = { template = key })
                        Text(label)
                    }
                }
                Button(
                    enabled = !loading,
                    modifier = Modifier.fillMaxWidth(),
                    onClick = {
                        scope.launch {
                            loading = true
                            link = ""
                            status = "A criar sessão..."
                            try {
                                val result = withContext(Dispatchers.IO) {
                                    val base = apiUrl.trim().trimEnd('/')
                                    require(base.startsWith("https://")) { "A API tem de usar HTTPS." }
                                    val connection = URL(base + "/api/sessions").openConnection() as HttpURLConnection
                                    connection.requestMethod = "POST"
                                    connection.connectTimeout = 15000
                                    connection.readTimeout = 15000
                                    connection.doOutput = true
                                    connection.setRequestProperty("Content-Type", "application/json")
                                    connection.outputStream.use {
                                        it.write(JSONObject().put("template", template).toString().toByteArray())
                                    }
                                    val code = connection.responseCode
                                    val stream = if (code in 200..299) connection.inputStream else connection.errorStream
                                    val body = stream.bufferedReader().use { it.readText() }
                                    connection.disconnect()
                                    if (code !in 200..299) error("API respondeu HTTP " + code)
                                    JSONObject(body).getString("url")
                                }
                                link = result
                                status = "Link criado. Expira automaticamente após 1 hora."
                            } catch (e: Exception) {
                                status = "Falha ao criar link: " + (e.message ?: "erro de ligação")
                            } finally {
                                loading = false
                            }
                        }
                    }
                ) { Text(if (loading) "A criar..." else "GERAR LINK DE TESTE") }
                Text(status)
                if (link.isNotBlank()) {
                    OutlinedTextField(value = link, onValueChange = {}, readOnly = true, modifier = Modifier.fillMaxWidth(), label = { Text("Link gerado") })
                    OutlinedButton(
                        modifier = Modifier.fillMaxWidth(),
                        onClick = {
                            val clipboard = context.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
                            clipboard.setPrimaryClip(ClipData.newPlainText("WYZEN test link", link))
                            status = "Link copiado para a área de transferência."
                        }
                    ) { Text("COPIAR LINK") }
                }
                Text("O servidor WYZEN tem de estar acessível pela Internet para links públicos. Os dados recolhidos limitam-se a email, telefone e mensagem de teste, com consentimento; nunca palavras-passe.", style = MaterialTheme.typography.bodySmall)
            }
        }
    }
}