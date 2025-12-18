package cl.getnet.simulador.app2app

import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ResolveInfo
import android.os.Bundle
import android.util.Log
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.app.Activity
import android.content.pm.ActivityInfo
import android.content.pm.ApplicationInfo
import android.content.pm.PackageInfo
import org.json.JSONObject
import androidx.annotation.RequiresApi
import android.os.Build

class MainActivity : FlutterActivity() {

    private val CHANNEL = "app2app_channel"
    private val REQUEST_CODE = 3443
    private var pendingResult: MethodChannel.Result? = null
    private val TAG = "GETNET_DEBUG"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        Log.d(TAG, "=== CONFIGURANDO CANAL FLUTTER ===")

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->
            
            Log.d(TAG, "📞 Método recibido: ${call.method}")
            Log.d(TAG, "📦 Tipo de argumentos: ${call.arguments?.javaClass?.simpleName}")
            
            when (call.method) {
                "sendSale" -> {
                    Log.d(TAG, "🛒 Procesando sendSale...")
                    pendingResult = result
                    
                    val args = call.arguments as? Map<*, *>
                    
                    if (args == null) {
                        Log.e(TAG, "❌ Argumentos nulos")
                        result.error("NULL_ARGS", "No se recibieron argumentos", null)
                        return@setMethodCallHandler
                    }
                    
                    // Obtener el JSON string
                    val saleRequestJson = args["saleRequest"] as? String
                    val requestCode = args["requestCode"] as? Int ?: REQUEST_CODE
                    
                    if (saleRequestJson.isNullOrEmpty()) {
                        Log.e(TAG, "❌ JSON vacío o nulo")
                        result.error("EMPTY_JSON", "JSON de venta vacío", null)
                        return@setMethodCallHandler
                    }
                    
                    Log.d(TAG, "📄 JSON recibido (${saleRequestJson.length} chars):")
                    Log.d(TAG, saleRequestJson)
                    
                    // Validar que sea JSON válido
                    try {
                        JSONObject(saleRequestJson)
                        Log.d(TAG, "✓ JSON válido")
                    } catch (e: Exception) {
                        Log.e(TAG, "❌ JSON inválido: ${e.message}")
                        result.error("INVALID_JSON", "JSON inválido: ${e.message}", null)
                        return@setMethodCallHandler
                    }
                    
                    // Lanzar el Intent
                    launchGetnetIntent(saleRequestJson, requestCode)
                }
                
                // Agrega un método ping para test
                "ping" -> {
                    Log.d(TAG, "🏓 Ping recibido")
                    result.success("pong from Kotlin - Canal: $CHANNEL")
                }
                
                else -> {
                    Log.e(TAG, "❌ Método no implementado: ${call.method}")
                    result.notImplemented()
                }
            }
        }
        
        Log.d(TAG, "✅ Canal '$CHANNEL' listo para recibir llamadas")
        Log.d(TAG, "Métodos disponibles: sendSale, ping")
    }

    private fun launchGetnetIntent(saleRequestJson: String, requestCode: Int) {
        try {
            Log.d(TAG, "🚀 Lanzando Intent de Getnet...")
            
            // PRUEBA 1: Intent original
            var intent = Intent("cl.getnet.payment.action.SALE")
            intent.putExtra("params", saleRequestJson)
            
            Log.d(TAG, "🔍 Probando action: cl.getnet.payment.action.SALE")
            
            var activities = packageManager.queryIntentActivities(intent, 0)
            
            if (activities.isNotEmpty()) {
                Log.d(TAG, "✅ Intent encontrado con action original")
                startActivityForResultCompat(intent, requestCode)
                return
            }
            
            // PRUEBA 2: Intent con package name específico
            Log.d(TAG, "🔍 Probando con package específico: com.ione.getnetapp")
            
            intent = Intent()
            intent.action = "cl.getnet.payment.action.SALE"
            intent.setPackage("com.ione.getnetapp")  // ← Package CORRECTO
            intent.putExtra("params", saleRequestJson)
            
            activities = packageManager.queryIntentActivities(intent, 0)
            
            if (activities.isNotEmpty()) {
                Log.d(TAG, "✅ Intent encontrado con package específico")
                startActivityForResultCompat(intent, requestCode)
                return
            }
            
            // PRUEBA 3: Intent alternativo
            Log.d(TAG, "🔍 Probando action alternativo: com.ione.getnetapp.action.SALE")
            
            intent = Intent("com.ione.getnetapp.action.SALE")
            intent.putExtra("params", saleRequestJson)
            
            activities = packageManager.queryIntentActivities(intent, 0)
            
            if (activities.isNotEmpty()) {
                Log.d(TAG, "✅ Intent encontrado con action alternativo")
                startActivityForResultCompat(intent, requestCode)
                return
            }
            
            // PRUEBA 4: Component name directo
            Log.d(TAG, "🔍 Probando ComponentName directo...")
            
            try {
                val component = ComponentName("com.ione.getnetapp", 
                                             "com.ione.getnetapp.MainActivity")
                intent = Intent("cl.getnet.payment.action.SALE")
                intent.component = component
                intent.putExtra("params", saleRequestJson)
                
                startActivityForResultCompat(intent, requestCode)
                Log.d(TAG, "✅ Intent lanzado con ComponentName")
                return
                
            } catch (e: Exception) {
                Log.e(TAG, "❌ Error con ComponentName: ${e.message}")
            }
            
            // Si nada funciona, debug
            debugGetnetAppInfo()
            
            // Fallback: simular respuesta
            simulateGetnetResponse(saleRequestJson)
            
        } catch (e: Exception) {
            Log.e(TAG, "💥 Error: ${e.message}")
            e.printStackTrace()
            simulateGetnetResponse(saleRequestJson)
        }
    }

    private fun startActivityForResultCompat(intent: Intent, requestCode: Int) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            // Para Android 11+ usamos startActivity y manejamos de otra forma
            startActivity(intent)
        } else {
            @Suppress("DEPRECATION")
            startActivityForResult(intent, requestCode)
        }
    }

    // Método para debug: Listar packages de Getnet
    private fun debugGetnetPackages() {
        try {
            Log.d(TAG, "🔍 Buscando packages con 'getnet'...")
            
            val pm = packageManager
            val packages = pm.getInstalledPackages(0)
            
            val getnetPackages = packages.filter {
                it.packageName.contains("getnet", ignoreCase = true)
            }
            
            if (getnetPackages.isEmpty()) {
                Log.e(TAG, "❌ No hay packages con 'getnet' instalados")
            } else {
                Log.d(TAG, "✅ Packages encontrados: ${getnetPackages.size}")
                getnetPackages.forEach {
                    Log.d(TAG, "   • ${it.packageName}")
                    Log.d(TAG, "     Version: ${it.versionName}")
                    
                    // Verificar si está habilitado
                    val appInfo = pm.getApplicationInfo(it.packageName, 0)
                    Log.d(TAG, "     Enabled: ${appInfo.enabled}")
                }
            }
            
        } catch (e: Exception) {
            Log.e(TAG, "Error en debugGetnetPackages: ${e.message}")
        }
    }

    private fun debugGetnetAppInfo() {
        try {
            Log.d(TAG, "=== DEBUG: INFORMACIÓN APP GETNET ===")
            
            val packageName = "com.ione.getnetapp"
            
            // 1. Verificar si el package existe
            val packageInfo = try {
                packageManager.getPackageInfo(packageName, PackageManager.GET_ACTIVITIES)
            } catch (e: PackageManager.NameNotFoundException) {
                Log.e(TAG, "❌ Package NO encontrado: $packageName")
                return
            }
            
            Log.d(TAG, "✅ Package encontrado: ${packageInfo.packageName}")
            Log.d(TAG, "   Versión: ${packageInfo.versionName}")
            
            // Usar el operador de seguridad para applicationInfo
            Log.d(TAG, "   Habilitado: ${packageInfo.applicationInfo?.enabled ?: "N/A"}")
            
            // 2. Obtener información de la aplicación
            val appInfo = packageManager.getApplicationInfo(packageName, 0)
            Log.d(TAG, "   Nombre: ${packageManager.getApplicationLabel(appInfo)}")
            
            // 3. Listar todas las actividades
            Log.d(TAG, "📋 Actividades encontradas:")
            
            val pm = packageManager
            val intent = Intent(Intent.ACTION_MAIN)
            intent.addCategory(Intent.CATEGORY_LAUNCHER)
            
            val allApps = pm.queryIntentActivities(intent, 0)
            
            allApps.filter { it.activityInfo.packageName == packageName }
                .forEach { resolveInfo ->
                    Log.d(TAG, "   • ${resolveInfo.activityInfo.name}")
                    Log.d(TAG, "     Exportada: ${resolveInfo.activityInfo.exported}")
                    
                    // Verificar si tiene intent-filter para SALE
                    val activityIntent = Intent("cl.getnet.payment.action.SALE")
                    activityIntent.setClassName(packageName, resolveInfo.activityInfo.name)
                    
                    val canHandle = pm.resolveActivity(activityIntent, 0) != null
                    Log.d(TAG, "     Maneja SALE intent: $canHandle")
                }
            
            // 4. Verificar permisos
            Log.d(TAG, "🔐 Permisos requeridos:")
            packageInfo.requestedPermissions?.forEach { permission ->
                Log.d(TAG, "   • $permission")
            }
            
        } catch (e: Exception) {
            Log.e(TAG, "Error en debug: ${e.message}")
        }
    }

    private fun simulateGetnetResponse(saleRequestJson: String) {
        Log.d(TAG, "🔄 Simulando respuesta de Getnet (app no encontrada)")
        
        try {
            val jsonRequest = JSONObject(saleRequestJson)
            val amount = jsonRequest.optDouble("amount", 1000.0)
            
            val responseMap = mutableMapOf<String, Any>()
            responseMap["success"] = true
            responseMap["status"] = "SIMULATED"
            responseMap["response"] = "Venta simulada exitosamente"
            responseMap["amount"] = amount
            responseMap["transactionId"] = "SIM_${System.currentTimeMillis()}"
            responseMap["authorizationCode"] = "AUTH_SIM_${System.currentTimeMillis()}"
            responseMap["message"] = "App Getnet no encontrada - Respuesta simulada"
            responseMap["resultCode"] = Activity.RESULT_OK
            
            Log.d(TAG, "📤 Enviando respuesta simulada a Flutter")
            pendingResult?.success(responseMap)
            pendingResult = null
            
        } catch (e: Exception) {
            Log.e(TAG, "Error simulando respuesta: ${e.message}")
            
            val errorResponse = mapOf(
                "success" to false,
                "status" to "ERROR",
                "response" to "Error: ${e.message}",
                "resultCode" to Activity.RESULT_CANCELED
            )
            
            pendingResult?.success(errorResponse)
            pendingResult = null
        }
    }

    @Deprecated("Deprecated in newer Android versions")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        
        Log.d(TAG, "🔄 onActivityResult - RequestCode: $requestCode, ResultCode: $resultCode")
        
        if (requestCode == REQUEST_CODE) {
            val responseMap = mutableMapOf<String, Any>()
            
            when (resultCode) {
                Activity.RESULT_OK -> {
                    val response = data?.getStringExtra("response") ?: "OK"
                    Log.d(TAG, "✅ Venta exitosa - Respuesta: $response")
                    
                    responseMap["success"] = true
                    responseMap["status"] = "SUCCESS"
                    responseMap["response"] = response
                    responseMap["resultCode"] = resultCode
                    
                    // Intentar parsear si response es JSON
                    try {
                        val jsonResponse = JSONObject(response)
                        val iterator = jsonResponse.keys()
                        while (iterator.hasNext()) {
                            val key = iterator.next()
                            responseMap[key] = jsonResponse.get(key)
                        }
                    } catch (e: Exception) {
                        // No es JSON, ya tenemos el string
                    }
                }
                
                Activity.RESULT_CANCELED -> {
                    Log.d(TAG, "⚠️ Venta cancelada por usuario")
                    
                    responseMap["success"] = false
                    responseMap["status"] = "CANCELLED"
                    responseMap["response"] = "CANCELADO"
                    responseMap["resultCode"] = resultCode
                }
                
                else -> {
                    Log.e(TAG, "❌ Error en venta - ResultCode: $resultCode")
                    
                    responseMap["success"] = false
                    responseMap["status"] = "ERROR"
                    responseMap["response"] = "ERROR_CODE_$resultCode"
                    responseMap["resultCode"] = resultCode
                    
                    // Agregar extras si existen
                    data?.extras?.keySet()?.forEach { key ->
                        responseMap["extra_$key"] = data.extras?.get(key).toString()
                    }
                }
            }
            
            Log.d(TAG, "📤 Enviando respuesta a Flutter: $responseMap")
            pendingResult?.success(responseMap)
            pendingResult = null
        }
    }
}