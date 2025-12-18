package cl.getnet.simulador.app2app

import android.app.Activity
import android.content.Intent
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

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
                else -> {
                    Log.e(TAG, "❌ Método no implementado: ${call.method}")
                    result.notImplemented()
                }
            }
        }
        
        Log.d(TAG, "✅ Canal '$CHANNEL' listo para recibir llamadas")
        Log.d(TAG, "Métodos disponibles: sendSale")
    }

when (call.method) {
    "sendSale" -> {
        val saleRequestJson = args["saleRequest"] as? String  // ← Debe ser String
        val requestCode = args["requestCode"] as? Int ?: REQUEST_CODE
        
        val intent = Intent("cl.getnet.payment.action.SALE")  // ← Misma action
        intent.putExtra("params", saleRequestJson)  // ← Mismo extra name "params"
        startActivityForResult(intent, requestCode)  // ← Mismo requestCode
    }
}

    private fun launchGetnetIntent(saleRequestJson: String, requestCode: Int) {
        try {
            Log.d(TAG, "🚀 Lanzando Intent de Getnet...")
            Log.d(TAG, "Action: cl.getnet.payment.action.SALE")
            Log.d(TAG, "RequestCode: $requestCode")
            
            val intent = Intent("cl.getnet.payment.action.SALE")
            intent.putExtra("params", saleRequestJson)
            
            // Verificar si hay actividad que maneje este intent
            val packageManager = packageManager
            val activities = packageManager.queryIntentActivities(intent, 0)
            
            if (activities.isNullOrEmpty()) {
                Log.e(TAG, "❌ No hay actividad que maneje cl.getnet.payment.action.SALE")
                pendingResult?.error(
                    "NO_ACTIVITY", 
                    "App Getnet no instalada o no maneja esta acción", 
                    null
                )
                pendingResult = null
                return
            }
            
            Log.d(TAG, "✓ Actividad encontrada: ${activities[0].activityInfo.name}")
            
            startActivityForResult(intent, requestCode)
            
        } catch (e: Exception) {
            Log.e(TAG, "💥 Error lanzando Intent: ${e.message}")
            e.printStackTrace()
            pendingResult?.error("INTENT_ERROR", e.message, null)
            pendingResult = null
        }
    }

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