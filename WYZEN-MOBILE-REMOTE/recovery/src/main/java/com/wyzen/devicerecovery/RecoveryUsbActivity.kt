package com.wyzen.devicerecovery

import android.app.Activity
import android.hardware.usb.UsbDevice
import android.hardware.usb.UsbManager
import android.os.Bundle
import android.view.Gravity
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class RecoveryUsbActivity : Activity() {
    private lateinit var usbManager: UsbManager
    private lateinit var result: TextView
    private lateinit var status: TextView
    private val report = StringBuilder()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        usbManager = getSystemService(USB_SERVICE) as UsbManager
        buildUi()
        scanUsb()
    }

    private fun buildUi() {
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(28, 24, 28, 24)
            setBackgroundColor(0xFF07111D.toInt())
        }
        root.addView(TextView(this).apply {
            text = "WYZEN DEVICE RECOVERY\nUSB LINK"
            textSize = 25f
            setTextColor(0xFFE8BD68.toInt())
            gravity = Gravity.CENTER_VERTICAL
        }, LinearLayout.LayoutParams(-1, -2))
        status = TextView(this).apply {
            text = "Diagnóstico USB offline"
            textSize = 15f
            setTextColor(0xFF9CB3C6.toInt())
            setPadding(0, 14, 0, 14)
        }
        root.addView(status)
        root.addView(Button(this).apply {
            text = "DETECTAR / ATUALIZAR LIGAÇÃO"
            setOnClickListener { scanUsb() }
        }, LinearLayout.LayoutParams(-1, -2))
        root.addView(Button(this).apply {
            text = "PARTILHAR RELATÓRIO"
            setOnClickListener { shareReport() }
        }, LinearLayout.LayoutParams(-1, -2))
        val scroll = ScrollView(this)
        result = TextView(this).apply {
            textSize = 14f
            setTextColor(0xFFE0E8EF.toInt())
            setPadding(0, 18, 0, 24)
            setTextIsSelectable(true)
        }
        scroll.addView(result)
        root.addView(scroll, LinearLayout.LayoutParams(-1, 0, 1f))
        root.addView(TextView(this).apply {
            text = "Offline • Sem bypass de PIN, FRP ou bloqueio antirroubo"
            textSize = 12f
            setTextColor(0xFF9CB3C6.toInt())
        })
        setContentView(root)
    }

    private fun scanUsb() {
        report.clear()
        val stamp = SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US).format(Date())
        report.append("WYZEN DEVICE RECOVERY USB LINK\nData: ").append(stamp).append("\n")
        report.append("Controlador: ").append(android.os.Build.MANUFACTURER).append(" ")
            .append(android.os.Build.MODEL).append("\n")
        report.append("Android: ").append(android.os.Build.VERSION.RELEASE)
            .append(" (API ").append(android.os.Build.VERSION.SDK_INT).append(")\n\n")
        val hostSupported = packageManager.hasSystemFeature("android.hardware.usb.host")
        report.append("USB Host suportado: ").append(if (hostSupported) "SIM" else "NÃO DETETADO").append("\n")
        if (!hostSupported) {
            report.append("Este telefone controlador não anuncia suporte USB Host/OTG.\n")
            showReport()
            return
        }
        val devices = usbManager.deviceList.values.toList()
        if (devices.isEmpty()) {
            status.text = "Nenhum dispositivo USB enumerado"
            report.append("Nenhum dispositivo foi enumerado pelo Android.\n")
            report.append("Verifica cabo de dados, adaptador OTG, orientação USB-C e compatibilidade do controlador.\n")
            report.append("Com USB-C para USB-C, o controlador tem de assumir o papel USB Host.\n")
            report.append("Isto não prova que o telefone de destino esteja avariado.\n")
            showReport()
            return
        }
        status.text = "${devices.size} dispositivo(s) USB detetado(s)"
        devices.forEachIndexed { index, device -> appendDevice(index + 1, device) }
        report.append("\nLIMITES DE RECUPERAÇÃO\n")
        report.append("A enumeração USB revela apenas descritores disponibilizados; não garante acesso a dados nem identifica sempre o modelo comercial.\n")
        report.append("ADB requer depuração USB previamente ativada e, em Android moderno, autorização RSA aceite no telefone de destino.\n")
        report.append("Bootloader/fastboot depende do fabricante, do estado do bootloader e de opções previamente autorizadas.\n")
        report.append("Não são enviados comandos de desbloqueio, não se altera firmware e não se contorna PIN, FRP ou Activation Lock.\n")
        report.append("Próximo passo: identificar o modelo com os dados disponíveis e seguir recuperação oficial compatível.\n")
        showReport()
    }

    private fun appendDevice(index: Int, device: UsbDevice) {
        report.append("DISPOSITIVO USB ").append(index).append("\n")
        report.append("Nome USB: ").append(device.deviceName).append("\n")
        report.append("Fabricante reportado: ").append(device.manufacturerName ?: "não disponibilizado").append("\n")
        report.append("Produto reportado: ").append(device.productName ?: "não disponibilizado").append("\n")
        report.append("VID:PID: ").append("%04X:%04X".format(device.vendorId, device.productId)).append("\n")
        report.append("Classe: ").append(device.deviceClass)
            .append(" / Subclasse: ").append(device.deviceSubclass)
            .append(" / Protocolo: ").append(device.deviceProtocol).append("\n")
        report.append("Interfaces: ").append(device.interfaceCount).append("\n")
        for (i in 0 until device.interfaceCount) {
            val intf = device.getInterface(i)
            report.append("  Interface ").append(i)
                .append(": classe=").append(intf.interfaceClass)
                .append(", subclasse=").append(intf.interfaceSubclass)
                .append(", protocolo=").append(intf.interfaceProtocol)
                .append(", endpoints=").append(intf.endpointCount).append("\n")
        }
        report.append("\n")
    }

    private fun showReport() {
        result.text = report.toString()
        if (status.text.isNullOrBlank()) status.text = "Diagnóstico concluído"
    }

    private fun shareReport() {
        val intent = android.content.Intent(android.content.Intent.ACTION_SEND).apply {
            type = "text/plain"
            putExtra(android.content.Intent.EXTRA_SUBJECT, "WYZEN USB Recovery report")
            putExtra(android.content.Intent.EXTRA_TEXT, report.toString())
        }
        startActivity(android.content.Intent.createChooser(intent, "Partilhar relatório"))
    }
}
