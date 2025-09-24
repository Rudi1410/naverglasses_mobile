package com.example.naverglasses_mobile

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel


import com.graphhopper.GHRequest
import com.graphhopper.GHResponse
import com.graphhopper.GraphHopper
import com.graphhopper.config.Profile
import com.graphhopper.util.Parameters


import java.io.File
import java.io.FileOutputStream
import java.util.Locale
import kotlin.concurrent.thread


class MainActivity : FlutterActivity() {
    private val CHANNEL = "naverglasses/gh"
    private var hopper: GraphHopper? = null
    private var graphDir: File? = null
    private var profileName: String = "foot"


    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)


        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "initGraph" -> {
                        val dirName = call.argument<String>("graphDirName") ?: "jakarta-gh"
                        profileName = call.argument<String>("profile") ?: "foot"
                        thread {
                            try {
                                val ok = ensureLoaded(dirName, profileName)
                                runOnUiThread { result.success(ok) }
                            } catch (e: Exception) {
                                runOnUiThread { result.error("INIT_ERR", e.message, null) }
                            }
                        }
                    }


                    "route" -> {
                        val startLat = call.argument<Double>("startLat")!!
                        val startLon = call.argument<Double>("startLon")!!
                        val endLat = call.argument<Double>("endLat")!!
                        val endLon = call.argument<Double>("endLon")!!
                        val localeTag = call.argument<String>("locale") ?: "id"


                        thread {
                            try {
                                val rsp = doRoute(startLat, startLon, endLat, endLon)
                                if (rsp.hasErrors()) {
                                    runOnUiThread {
                                        result.error(
                                            "ROUTE_ERR",
                                            rsp.errors.joinToString { it.message ?: it.toString() },
                                            null
                                        )
                                    }
                                    return@thread
                                }


                                val best = rsp.best
                                val pl = best.points


                                // === POLYLINE ===
                                // Gunakan method size() milik PointList (bukan field/properti)
                                val pts = ArrayList<List<Double>>()
                                for (i in 0 until pl.size()) {
                                    pts.add(listOf(pl.getLat(i), pl.getLon(i))) // [lat, lon]
                                }


                                // === INSTRUKSI ===
                                // Instruksi butuh Translation; pakai translator dari hopper
                                val translator = hopper!!.translationMap.getWithFallBack(Locale(localeTag))
                                val instructions = ArrayList<String>()
                                val instrList = best.instructions
                                for (ins in instrList) { // for-each agar tak pakai size()
                                    instructions.add(ins.getTurnDescription(translator))
                                }


                                val map = hashMapOf<String, Any>(
                                    "distanceMeters" to best.distance,
                                    "timeMillis" to best.time,
                                    "points" to pts,
                                    "instructions" to instructions
                                )
                                runOnUiThread { result.success(map) }
                            } catch (e: Exception) {
                                runOnUiThread { result.error("ROUTE_EX", e.message, null) }
                            }
                        }
                    }


                    else -> result.notImplemented()
                }
            }
    }


    private fun ensureLoaded(graphDirName: String, profile: String): Boolean {
        if (hopper != null) return true


        val base = File(filesDir, "graph")
        if (!base.exists()) base.mkdirs()
        graphDir = File(base, graphDirName)


        if (!graphDir!!.exists()) {
            // copy assets/graph/<graphDirName> -> files/graph/<graphDirName>
            copyAssetFolder("graph/$graphDirName", graphDir!!.absolutePath)
        }


        val gh = GraphHopper().apply {
            graphHopperLocation = graphDir!!.absolutePath
            // v9: cukup set nama profile + weighting (tanpa setVehicle/setTurnCosts)
            setProfiles(Profile(profile).setWeighting("fastest"))
            load() // v9: TANPA argumen
        }


        hopper = gh
        profileName = profile
        return true
    }


    private fun doRoute(
        startLat: Double, startLon: Double,
        endLat: Double, endLon: Double
    ): GHResponse {
        val h = hopper ?: throw IllegalStateException("Graph belum diload")
        val req = GHRequest(startLat, startLon, endLat, endLon).apply {
            profile = profileName
            setAlgorithm(Parameters.Algorithms.ASTAR_BI)
        }
        return h.route(req)
    }


    // ==== util copy assets (folder) ====
    private fun copyAssetFolder(srcAssetPath: String, dstPath: String): Boolean {
        val files = assets.list(srcAssetPath) ?: return false
        val destDir = File(dstPath)
        if (!destDir.exists()) destDir.mkdirs()
        var ok = true
        for (name in files) {
            val src = if (srcAssetPath.isEmpty()) name else "$srcAssetPath/$name"
            val dst = "$dstPath/$name"
            val children = assets.list(src) ?: emptyArray()
            ok = if (children.isNotEmpty()) {
                ok && copyAssetFolder(src, dst)
            } else {
                ok && copyAssetFile(src, dst)
            }
            if (!ok) break
        }
        return ok
    }


    private fun copyAssetFile(src: String, dst: String): Boolean {
        return try {
            assets.open(src).use { input ->
                FileOutputStream(File(dst)).use { out -> input.copyTo(out) }
            }
            true
        } catch (e: Exception) {
            e.printStackTrace(); false
        }
    }
}
