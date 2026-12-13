package com.wyzen.mobileagent

import android.Manifest
import android.app.Activity
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.view.ViewGroup
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

class AgentActivity : Activity() {
    private lateinit var bindInput: EditText
    private lateinit var info: TextView
    private lateinit var tokenView: TextView
    private lateinit var certView: TextView
    private var currentToken = ""
    private var currentCert = ""

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val scroll = ScrollView(this)
        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(28, 28, 28, 28)
        }
        scroll.addView(layout)
        setContentView(scroll)
        layout.addView(TextView(this).apply { text = "WYZEN MOBILE AGENT"; textSize = 24f })
        layout.addView(TextView(this).apply {
            text = "Agente Android autorizado • inventário remoto somente de leitura • HTTPS"
            textSize = 14f
        })
        bindInput = EditText(this).apply {
            hint = "IP privado deste telemóvel (Wi-Fi ou VPN)"
            setSingleLine(true)
            setText(MobileAgentConfig.bestPrivateIpv4())
        }
        layout.addView(bindInput, match())
        layout.addView(button("PREPARAR CREDENCIAIS") { prepare(false) })
        layout.addView(button("INICIAR AGENTE VISÍVEL") { startAgent() })
        layout.addView(button("PARAR / REVOGAR ACESSO") { stopAgent() })
        layout.addView(button("RODAR TOKEN SECRETO") { prepare(true) })
        info = TextView(this).apply { textSize = 14f }
        layout.addView(info)
        layout.addView(TextView(this).apply { text = "TOKEN CONFIDENCIAL:" })
        tokenView = TextView(this).apply { setTextIsSelectable(true); textSize = 12f }
        layout.addView(tokenView)
        layout.addView(button("COPIAR TOKEN") { copy("WYZEN token", currentToken) })
        layout.addView(TextView(this).apply { text = "CERTIFICADO PÚBLICO:" })
        certView = TextView(this).apply { setTextIsSelectable(true); textSize = 10f }
        layout.addView(certView)
        layout.addView(button("COPIAR CERTIFICADO") { copy("WYZEN public certificate", currentCert) })
        layout.addView(TextView(this).apply {
            text = "O agente funciona apenas enquanto o serviço visível estiver ativo. Só fornece diagnóstico básico do próprio Android. Não lê mensagens, contactos, localização, outras apps ou ficheiros privados. A partilha do ecrã exige autorização do Android em cada sessão."
            textSize = 13f
        })
        if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 10)
        }
        prepare(false)
    }

    private fun match() = LinearLayout.LayoutParams(
        ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)

    private fun button(label: String, action: () -> Unit) =
        Button(this).apply { text = label; setOnClickListener { action() } }

    private fun prepare(rotate: Boolean) {
        val ip = bindInput.text.toString().trim()
        if (!MobileAgentConfig.isLocalAddress(ip)) {
            info.text = "Escolhe um IP privado que pertença a este telemóvel. Liga primeiro o Wi-Fi ou a VPN."
            return
        }
        try {
            val material = MobileAgentConfig.ensureMaterial(this, ip, rotate)
            currentToken = material.token
            currentCert = material.certificatePem
            tokenView.text = currentToken
            certView.text = currentCert
            info.text = "Endpoint: https://" + ip + ":" + MobileAgentConfig.port() +
                "/v1/mobile/inventory\nCopia o certificado público para o WYZEN CYBER OPS."
        } catch (error: Exception) {
            info.text = "Não foi possível preparar as credenciais: " + error.message
        }
    }

    private fun startAgent() {
        prepare(false)
        if (currentToken.isEmpty() || currentCert.isEmpty()) return
        val intent = Intent(this, MobileAgentService::class.java).apply {
            action = MobileAgentService.ACTION_START
            putExtra(MobileAgentService.EXTRA_BIND_IP, bindInput.text.toString().trim())
        }
        if (Build.VERSION.SDK_INT >= 26) startForegroundService(intent) else startService(intent)
        info.text = "A iniciar agente HTTPS em " + bindInput.text + ":" + MobileAgentConfig.port() +
            ". Mantém a notificação visível."
    }

    private fun stopAgent() {
        startService(Intent(this, MobileAgentService::class.java).apply { action = MobileAgentService.ACTION_STOP })
        info.text = "Pedido de paragem enviado. Roda o token para revogar credenciais anteriores."
    }

    private fun copy(label: String, value: String) {
        if (value.isEmpty()) return
        val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
        clipboard.setPrimaryClip(ClipData.newPlainText(label, value))
        info.text = label + " copiado."
    }
}
