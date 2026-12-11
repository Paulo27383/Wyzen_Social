package com.wyzen.mobileagent

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import org.bouncycastle.asn1.x500.X500Name
import org.bouncycastle.asn1.x509.BasicConstraints
import org.bouncycastle.asn1.x509.Extension
import org.bouncycastle.asn1.x509.GeneralName
import org.bouncycastle.asn1.x509.GeneralNames
import org.bouncycastle.asn1.x509.KeyUsage
import org.bouncycastle.asn1.x509.ExtendedKeyUsage
import org.bouncycastle.asn1.x509.KeyPurposeId
import org.bouncycastle.cert.jcajce.JcaX509v3CertificateBuilder
import org.bouncycastle.jce.provider.BouncyCastleProvider
import org.bouncycastle.operator.jcajce.JcaContentSignerBuilder
import java.math.BigInteger
import java.net.Inet4Address
import java.net.InetAddress
import java.net.NetworkInterface
import java.security.KeyFactory
import java.security.KeyPairGenerator
import java.security.KeyStore
import java.security.SecureRandom
import java.security.Security
import java.security.cert.CertificateFactory
import java.security.cert.X509Certificate
import java.security.spec.PKCS8EncodedKeySpec
import java.util.Date
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec
import javax.net.ssl.KeyManagerFactory
import javax.net.ssl.SSLContext

object MobileAgentConfig {
    private const val TOKEN_ALIAS = "wyzen_mobile_agent_token_key"
    private const val PREFS = "wyzen_mobile_agent_secure"
    private const val TOKEN_BLOB = "token_blob"
    private const val PORT = 8766
    data class Material(val token: String, val certificatePem: String, val address: String)

    fun bestPrivateIpv4(): String {
        val candidates = mutableListOf<String>()
        val interfaces = NetworkInterface.getNetworkInterfaces()
        while (interfaces.hasMoreElements()) {
            val net = interfaces.nextElement()
            if (!net.isUp || net.isLoopback) continue
            val addresses = net.inetAddresses
            while (addresses.hasMoreElements()) {
                val address = addresses.nextElement()
                if (address is Inet4Address && isPrivateOrVpn(address.hostAddress ?: "")) candidates.add(address.hostAddress!!)
            }
        }
        return candidates.firstOrNull() ?: ""
    }

    fun isPrivateOrVpn(value: String): Boolean {
        return try {
            val ip = value.split(".").map { it.toInt() }
            ip.size == 4 && ip.all { it in 0..255 } &&
                (ip[0] == 10 || (ip[0] == 172 && ip[1] in 16..31) ||
                (ip[0] == 192 && ip[1] == 168) || (ip[0] == 100 && ip[1] in 64..127))
        } catch (_: Exception) { false }
    }

    fun isLocalAddress(value: String): Boolean {
        return try {
            if (!isPrivateOrVpn(value)) return false
            val target = InetAddress.getByName(value)
            if (target !is Inet4Address) return false
            val interfaces = NetworkInterface.getNetworkInterfaces()
            while (interfaces.hasMoreElements()) {
                val addresses = interfaces.nextElement().inetAddresses
                while (addresses.hasMoreElements()) if (addresses.nextElement() == target) return true
            }
            false
        } catch (_: Exception) { false }
    }

    fun ensureMaterial(context: Context, bindIp: String, rotateToken: Boolean = false): Material {
        val certFile = context.filesDir.resolve("mobile-agent-cert.pem")
        val keyFile = context.filesDir.resolve("mobile-agent-key.pk8")
        val ipFile = context.filesDir.resolve("mobile-agent-cert-ip")
        if (!certFile.exists() || !keyFile.exists() || !ipFile.exists() || ipFile.readText() != bindIp) {
            generateCertificate(bindIp, certFile, keyFile)
            ipFile.writeText(bindIp)
        }
        return Material(token(context, rotateToken), certFile.readText(), bindIp + ":" + PORT)
    }

    fun port(): Int = PORT

    private fun generateCertificate(ip: String, certFile: java.io.File, keyFile: java.io.File) {
        require(isPrivateOrVpn(ip)) { "Escolhe um IP privado local ou VPN." }
        if (Security.getProvider("BC") == null) Security.addProvider(BouncyCastleProvider())
        val generator = KeyPairGenerator.getInstance("RSA")
        generator.initialize(2048, SecureRandom())
        val pair = generator.generateKeyPair()
        val now = System.currentTimeMillis()
        val subject = X500Name("CN=" + ip + ", OU=WYZEN MOBILE AGENT, O=WYZEN")
        val builder = JcaX509v3CertificateBuilder(
            subject, BigInteger(160, SecureRandom()), Date(now - 60000),
            Date(now + 365L * 5 * 24 * 60 * 60 * 1000), subject, pair.public
        )
        builder.addExtension(Extension.subjectAlternativeName, false,
            GeneralNames(GeneralName(GeneralName.iPAddress, ip)))
        builder.addExtension(Extension.basicConstraints, true, BasicConstraints(true))
        builder.addExtension(Extension.keyUsage, true,
            KeyUsage(KeyUsage.digitalSignature or KeyUsage.keyEncipherment or KeyUsage.keyCertSign))
        builder.addExtension(Extension.extendedKeyUsage, false,
            ExtendedKeyUsage(KeyPurposeId.id_kp_serverAuth))
        val signer = JcaContentSignerBuilder("SHA256withRSA").setProvider("BC").build(pair.private)
        val cert = org.bouncycastle.cert.jcajce.JcaX509CertificateConverter()
            .setProvider("BC").getCertificate(builder.build(signer))
        certFile.writeText("-----BEGIN CERTIFICATE-----\n" +
            Base64.encodeToString(cert.encoded, Base64.NO_WRAP) +
            "\n-----END CERTIFICATE-----\n")
        keyFile.writeBytes(pair.private.encoded)
    }

    fun sslContext(context: Context): SSLContext {
        val cert = CertificateFactory.getInstance("X.509")
            .generateCertificate(context.filesDir.resolve("mobile-agent-cert.pem").inputStream()) as X509Certificate
        val privateKey = KeyFactory.getInstance("RSA").generatePrivate(
            PKCS8EncodedKeySpec(context.filesDir.resolve("mobile-agent-key.pk8").readBytes()))
        val password = "wyzen-runtime".toCharArray()
        val store = KeyStore.getInstance("PKCS12")
        store.load(null, password)
        store.setKeyEntry("wyzen-mobile", privateKey, password, arrayOf(cert))
        val managers = KeyManagerFactory.getInstance(KeyManagerFactory.getDefaultAlgorithm())
        managers.init(store, password)
        return SSLContext.getInstance("TLS").apply { init(managers.keyManagers, null, SecureRandom()) }
    }

    private fun token(context: Context, rotate: Boolean): String {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (!rotate) {
            val saved = prefs.getString(TOKEN_BLOB, null)
            if (saved != null) try { return decrypt(context, saved) } catch (_: Exception) { }
        }
        val bytes = ByteArray(32).also { SecureRandom().nextBytes(it) }
        val value = bytes.joinToString("") { "%02x".format(it) }
        prefs.edit().putString(TOKEN_BLOB, encrypt(context, value)).apply()
        return value
    }

    private fun secretKey(): SecretKey {
        val store = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        val existing = store.getKey(TOKEN_ALIAS, null) as? SecretKey
        if (existing != null) return existing
        val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore")
        generator.init(KeyGenParameterSpec.Builder(TOKEN_ALIAS,
            KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setRandomizedEncryptionRequired(true).build())
        return generator.generateKey()
    }

    private fun encrypt(context: Context, value: String): String {
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.ENCRYPT_MODE, secretKey())
        return Base64.encodeToString(cipher.iv + cipher.doFinal(value.toByteArray(Charsets.UTF_8)), Base64.NO_WRAP)
    }

    private fun decrypt(context: Context, blob: String): String {
        val combined = Base64.decode(blob, Base64.NO_WRAP)
        val iv = combined.copyOfRange(0, 12)
        val data = combined.copyOfRange(12, combined.size)
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.DECRYPT_MODE, secretKey(), GCMParameterSpec(128, iv))
        return cipher.doFinal(data).toString(Charsets.UTF_8)
    }
}
