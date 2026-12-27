package com.husseinali.pomodoro.promodoro_hussein

import android.Manifest
import android.app.AlarmManager
import android.app.PendingIntent
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.PorterDuff
import android.graphics.PorterDuffXfermode
import android.graphics.Rect
import android.graphics.RectF
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.os.Build
import android.provider.Settings
import android.text.TextUtils
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.content.pm.ShortcutInfoCompat
import androidx.core.content.pm.ShortcutManagerCompat
import androidx.core.graphics.drawable.IconCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File

class MainActivity : FlutterActivity() {
    private val channelName = "com.husseinali.pomodoro/native"

    private val aliasMap = mapOf(
        "classic_crimson" to ".IconClassicCrimson",
        "obsidian_gold" to ".IconObsidianGold",
        "neon_emerald" to ".IconNeonEmerald",
        "royal_amethyst" to ".IconRoyalAmethyst",
        "arctic_minimal" to ".IconArcticMinimal",
        "cyber_sunset" to ".IconCyberSunset",
        "stealth_carbon" to ".IconStealthCarbon",
        "oceanic_depth" to ".IconOceanicDepth"
    )

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        AlarmReceiver.ensureChannel(this)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "getPlatformInfo" -> {
                    result.success(
                        mapOf(
                            "platform" to "android",
                            "supportsAlternateIcon" to true,
                            "supportsPinShortcut" to ShortcutManagerCompat.isRequestPinShortcutSupported(this),
                            "supportsAppLock" to true
                        )
                    )
                }

                "setAppIcon" -> {
                    val iconId = call.argument<String>("iconId") ?: "classic_crimson"
                    val ok = switchLauncherAlias(iconId)
                    result.success(ok)
                }

                "pinCustomShortcut" -> {
                    val label = call.argument<String>("label")?.trim().takeUnless { it.isNullOrEmpty() } ?: "برومودورو"
                    val imagePath = call.argument<String>("imagePath")
                    val imageBytes = call.argument<ByteArray>("imageBytes")
                    val shape = call.argument<String>("shape") ?: "squircle"
                    val ok = createCustomPinnedShortcut(label, imagePath, imageBytes, shape)
                    result.success(ok)
                }

                "getInstalledApps" -> {
                    Thread {
                        val apps = queryLaunchableApps()
                        runOnUiThread { result.success(apps) }
                    }.start()
                }

                "isAccessibilityBlockerEnabled" -> {
                    result.success(isAccessibilityServiceEnabled())
                }

                "openAccessibilitySettings" -> {
                    val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).apply {
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK
                    }
                    startActivity(intent)
                    result.success(true)
                }

                "syncAppLockState" -> {
                    val locked = call.argument<Boolean>("locked") ?: false
                    val endTimeMs = (call.argument<Number>("endTimeMs")?.toLong()) ?: 0L
                    val packages = call.argument<List<String>>("packages") ?: emptyList()
                    val hardLock = call.argument<Boolean>("hardLock") ?: false
                    val ownerName = call.argument<String>("ownerName") ?: "حسين علي"
                    FocusBlockerPrefs.setLockState(this, locked, endTimeMs, packages, hardLock, ownerName)
                    result.success(true)
                }

                "getBlockedAttemptsCount" -> {
                    result.success(FocusBlockerPrefs.getAttempts(this))
                }

                "requestNotificationPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        val granted = ContextCompat.checkSelfPermission(
                            this,
                            Manifest.permission.POST_NOTIFICATIONS
                        ) == PackageManager.PERMISSION_GRANTED
                        if (!granted) {
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                2001
                            )
                        }
                        result.success(granted)
                    } else {
                        result.success(true)
                    }
                }

                "scheduleNotification" -> {
                    val title = call.argument<String>("title") ?: "برومودورو"
                    val body = call.argument<String>("body") ?: "انتهت الجلسة"
                    val delaySeconds = call.argument<Int>("delaySeconds") ?: 1
                    scheduleAlarmNotification(title, body, delaySeconds)
                    result.success(true)
                }

                "showNotification" -> {
                    val title = call.argument<String>("title") ?: "برومودورو"
                    val body = call.argument<String>("body") ?: "انتهت الجلسة"
                    AlarmReceiver.postNotification(this, title, body)
                    result.success(true)
                }

                "cancelScheduledNotification" -> {
                    cancelAlarmNotification()
                    result.success(true)
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun isAccessibilityServiceEnabled(): Boolean {
        val expectedComponent = ComponentName(this, FocusBlockerService::class.java)
        val enabledServices = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        ) ?: return false
        val colonSplitter = TextUtils.SimpleStringSplitter(':')
        colonSplitter.setString(enabledServices)
        while (colonSplitter.hasNext()) {
            val componentStr = colonSplitter.next()
            val enabledComponent = ComponentName.unflattenFromString(componentStr)
            if (enabledComponent != null && enabledComponent == expectedComponent) {
                return true
            }
        }
        return false
    }

    private fun queryLaunchableApps(): List<Map<String, Any>> {
        val pm = packageManager
        val intent = Intent(Intent.ACTION_MAIN, null).apply {
            addCategory(Intent.CATEGORY_LAUNCHER)
        }
        val resolveInfos = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.queryIntentActivities(intent, PackageManager.ResolveInfoFlags.of(0L))
        } else {
            @Suppress("DEPRECATION")
            pm.queryIntentActivities(intent, 0)
        }

        val seen = HashSet<String>()
        val results = mutableListOf<Map<String, Any>>()
        val excluded = setOf(
            packageName,
            "com.android.settings",
            "com.android.dialer",
            "com.google.android.dialer",
            "com.samsung.android.dialer",
            "com.android.phone"
        )

        for (ri in resolveInfos) {
            val pkg = ri.activityInfo?.packageName ?: continue
            if (excluded.contains(pkg) || !seen.add(pkg)) continue
            val label = ri.loadLabel(pm)?.toString() ?: pkg
            val iconBytes = try {
                drawableToPngBytes(ri.loadIcon(pm), 64)
            } catch (_: Exception) {
                ByteArray(0)
            }
            results.add(
                mapOf(
                    "packageName" to pkg,
                    "appName" to label,
                    "iconBytes" to iconBytes
                )
            )
        }
        results.sortBy { (it["appName"] as String).lowercase() }
        return results
    }

    private fun drawableToPngBytes(drawable: Drawable, sizePx: Int): ByteArray {
        val bmp = if (drawable is BitmapDrawable && drawable.bitmap != null) {
            Bitmap.createScaledBitmap(drawable.bitmap, sizePx, sizePx, true)
        } else {
            val created = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(created)
            drawable.setBounds(0, 0, canvas.width, canvas.height)
            drawable.draw(canvas)
            created
        }
        val stream = ByteArrayOutputStream()
        bmp.compress(Bitmap.CompressFormat.PNG, 90, stream)
        return stream.toByteArray()
    }

    private fun switchLauncherAlias(targetId: String): Boolean {
        if (!aliasMap.containsKey(targetId)) return false
        val pm = applicationContext.packageManager
        val pkg = applicationContext.packageName

        for ((id, aliasClass) in aliasMap) {
            val componentName = ComponentName(pkg, "$pkg$aliasClass")
            val newState = if (id == targetId) {
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED
            } else {
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED
            }
            pm.setComponentEnabledSetting(
                componentName,
                newState,
                PackageManager.DONT_KILL_APP
            )
        }
        return true
    }

    private fun createCustomPinnedShortcut(
        label: String,
        imagePath: String?,
        imageBytes: ByteArray?,
        shape: String
    ): Boolean {
        if (!ShortcutManagerCompat.isRequestPinShortcutSupported(this)) {
            return false
        }
        val rawBitmap = when {
            imageBytes != null && imageBytes.isNotEmpty() ->
                BitmapFactory.decodeByteArray(imageBytes, 0, imageBytes.size)
            !imagePath.isNullOrEmpty() && File(imagePath).exists() ->
                BitmapFactory.decodeFile(imagePath)
            else ->
                BitmapFactory.decodeResource(resources, R.mipmap.ic_launcher_classic_crimson)
        } ?: return false

        val iconBitmap = cropAndMaskBitmap(rawBitmap, 256, shape)
        val launchIntent = Intent(this, MainActivity::class.java).apply {
            action = Intent.ACTION_VIEW
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }

        val shortcutId = "hussein_custom_icon_${System.currentTimeMillis()}"
        val shortcutInfo = ShortcutInfoCompat.Builder(this, shortcutId)
            .setShortLabel(label)
            .setLongLabel(label)
            .setIcon(IconCompat.createWithBitmap(iconBitmap))
            .setIntent(launchIntent)
            .build()

        return ShortcutManagerCompat.requestPinShortcut(this, shortcutInfo, null)
    }

    private fun cropAndMaskBitmap(src: Bitmap, targetSize: Int, shape: String): Bitmap {
        val side = minOf(src.width, src.height)
        val left = (src.width - side) / 2
        val top = (src.height - side) / 2
        val cropped = Bitmap.createBitmap(src, left, top, side, side)
        val scaled = Bitmap.createScaledBitmap(cropped, targetSize, targetSize, true)

        if (shape == "square") {
            return scaled
        }

        val output = Bitmap.createBitmap(targetSize, targetSize, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(output)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        val rect = Rect(0, 0, targetSize, targetSize)
        val rectF = RectF(rect)

        canvas.drawARGB(0, 0, 0, 0)
        if (shape == "circle") {
            canvas.drawOval(rectF, paint)
        } else {
            val radius = targetSize * 0.22f
            canvas.drawRoundRect(rectF, radius, radius, paint)
        }
        paint.xfermode = PorterDuffXfermode(PorterDuff.Mode.SRC_IN)
        canvas.drawBitmap(scaled, rect, rect, paint)
        return output
    }

    private fun scheduleAlarmNotification(title: String, body: String, delaySeconds: Int) {
        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(this, AlarmReceiver::class.java).apply {
            putExtra("title", title)
            putExtra("body", body)
        }
        val pendingIntent = PendingIntent.getBroadcast(
            this,
            901,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val triggerAt = System.currentTimeMillis() + (delaySeconds.coerceAtLeast(1) * 1000L)
        alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pendingIntent)
    }

    private fun cancelAlarmNotification() {
        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(this, AlarmReceiver::class.java)
        val pendingIntent = PendingIntent.getBroadcast(
            this,
            901,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        alarmManager.cancel(pendingIntent)
    }
}
