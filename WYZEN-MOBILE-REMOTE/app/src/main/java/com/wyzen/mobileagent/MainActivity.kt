package com.wyzen.mobileagent

import android.app.Activity
import android.app.AlertDialog
import android.content.Intent
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.view.animation.AlphaAnimation
import android.view.animation.Animation
import android.view.animation.TranslateAnimation
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

class MainActivity : Activity() {
    private val bg = 0xFF07101E.toInt()
    private val panel = 0xFF101E31.toInt()
    private val cyan = 0xFF48E5FF.toInt()
    private val violet = 0xFF9B82FF.toInt()
    private val white = 0xFFEAF5FF.toInt()
    private val muted = 0xFF91A8C2.toInt()
    private lateinit var root: LinearLayout
    private lateinit var content: LinearLayout

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.statusBarColor = bg
        window.navigationBarColor = bg
        window.decorView.systemUiVisibility = 0
        val scroll = ScrollView(this).apply { setBackgroundColor(bg); isFillViewport = true }
        root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(22, 26, 22, 32)
            setBackgroundColor(bg)
        }
        scroll.addView(root)
        setContentView(scroll)
        buildHome()
    }

    private fun card(): GradientDrawable = GradientDrawable(
        GradientDrawable.Orientation.TL_BR,
        intArrayOf(0xFF152943.toInt(), panel)
    ).apply { cornerRadius = 24f; setStroke(1, 0xFF294D69.toInt()) }

    private fun text(value: String, size: Float, color: Int, bold: Boolean = false): TextView =
        TextView(this).apply {
            text = value; textSize = size; setTextColor(color)
            if (bold) typeface = Typeface.create("sans-serif", Typeface.BOLD)
            setPadding(0, 2, 0, 2)
        }

    private fun gap(px: Int) { root.addView(View(this), LinearLayout.LayoutParams(1, px)) }

    private fun buildHome() {
        root.removeAllViews()
        val brand = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            background = card()
            setPadding(22, 24, 22, 22)
        }
        brand.addView(text("W Y Z E N   / /   N E X U S", 12f, cyan, true))
        val title = text("NEXUS", 38f, white, true)
        title.letterSpacing = .16f
        brand.addView(title)
        brand.addView(text("UNIFIED DIGITAL OPERATIONS", 11f, muted, true))
        brand.addView(text("Um centro. Quatro módulos independentes.", 14f, white))
        val pulse = AlphaAnimation(.55f, 1f).apply {
            duration = 1500; repeatMode = Animation.REVERSE; repeatCount = Animation.INFINITE
        }
        title.startAnimation(pulse)
        root.addView(brand, LinearLayout.LayoutParams(-1, -2))
        gap(22)
        root.addView(text("CENTRAL DE MÓDULOS", 12f, cyan, true))
        root.addView(text("Seleciona uma área para abrir o respetivo submenu.", 13f, muted))
        gap(10)
        addModule("01   /   WYZEN KILLER", "GAME SYSTEM  •  Campanha, níveis, arsenal e progresso", "game")
        addModule("02   /   CYBER OPS", "SECURITY LAB  •  Ferramentas de segurança autorizadas", "cyber")
        addModule("03   /   MOBILE AGENT", "REMOTE DEVICE  •  Agente Android visível e autorizado", "agent")
        addModule("04   /   DEVICE RECOVERY", "USB LINK  •  Diagnóstico USB-C e OTG offline", "recovery")
        gap(18)
        root.addView(text("SISTEMA", 12f, cyan, true))
        addModule("HISTÓRICO E RELATÓRIOS", "Atividade e resultados dos módulos", "history")
        addModule("DEFINIÇÕES", "Preferências, privacidade e permissões", "settings")
        val footer = text("WYZEN NEXUS  •  ANDROID  •  BUILD INTEGRADO EM DESENVOLVIMENTO", 10f, muted)
        footer.gravity = Gravity.CENTER
        footer.setPadding(0, 24, 0, 0)
        root.addView(footer)
        root.startAnimation(TranslateAnimation(0f, 0f, 24f, 0f).apply {
            duration = 420; fillAfter = true
        })
    }

    private fun addModule(title: String, subtitle: String, id: String) {
        val item = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            background = card()
            setPadding(18, 16, 18, 16)
            isClickable = true
            isFocusable = true
            setOnClickListener { openModule(id) }
        }
        item.addView(text(title, 16f, white, true))
        item.addView(text(subtitle, 11f, muted))
        item.addView(text("ABRIR SUBMENU     ›", 10f, cyan, true))
        val lp = LinearLayout.LayoutParams(-1, -2)
        lp.setMargins(0, 7, 0, 7)
        root.addView(item, lp)
        item.setOnTouchListener { v, e ->
            if (e.action == android.view.MotionEvent.ACTION_DOWN) v.alpha = .72f
            if (e.action == android.view.MotionEvent.ACTION_UP || e.action == android.view.MotionEvent.ACTION_CANCEL) v.alpha = 1f
            false
        }
    }

    private fun openModule(id: String) {
        when (id) {
            "game", "cyber" -> startActivity(Intent(this, GodotGameActivity::class.java))
            "agent" -> startActivity(Intent(this, AgentActivity::class.java))
            "recovery" -> startActivity(Intent(this, com.wyzen.devicerecovery.RecoveryUsbActivity::class.java))
            else -> showSubmenu(id)
        }
    }

    private fun showSubmenu(id: String) {
        val (heading, description, items) = when (id) {
            "game" -> Triple("WYZEN KILLER", "Módulo de jogo. A integração do runtime Godot no APK unificado ainda precisa ser concluída.", listOf("Campanha e níveis", "Arsenal e munições", "Progresso e opções"))
            "cyber" -> Triple("WYZEN CYBER OPS", "Laboratório de segurança. As ferramentas permanecem separadas e só executam operações autorizadas.", listOf("Inventário e diagnóstico", "Análise de segurança", "Sessões e relatórios"))
            "history" -> Triple("HISTÓRICO", "O histórico unificado será ligado aos registos reais de cada módulo.", listOf("Sessões recentes", "Relatórios", "Exportações"))
            else -> Triple("DEFINIÇÕES", "Preferências gerais da aplicação.", listOf("Privacidade e permissões", "Aparência futurista", "Sobre o WYZEN NEXUS"))
        }
        val body = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(24, 22, 24, 22)
            setBackground(card())
        }
        body.addView(text("WYZEN  /  NEXUS", 11f, cyan, true))
        body.addView(text(heading, 26f, white, true))
        body.addView(text(description, 14f, muted))
        items.forEachIndexed { i, label ->
            val row = TextView(this).apply {
                text = "%02d   %s".format(i + 1, label)
                textSize = 14f; setTextColor(white); setPadding(0, 16, 0, 16)
            }
            body.addView(row)
            val line = View(this).apply { setBackgroundColor(0xFF294D69.toInt()) }
            body.addView(line, LinearLayout.LayoutParams(-1, 1))
        }
        AlertDialog.Builder(this, android.app.AlertDialog.THEME_DEVICE_DEFAULT_DARK)
            .setView(body)
            .setPositiveButton("VOLTAR", null)
            .show()
    }
}
