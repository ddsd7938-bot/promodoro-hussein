package com.husseinali.pomodoro.promodoro_hussein

import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.os.CountDownTimer
import android.view.Gravity
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView

class LockOverlayActivity : Activity() {
    private var timer: CountDownTimer? = null
    private lateinit var countdownView: TextView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        renderContent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        timer?.cancel()
        renderContent(intent)
    }

    private fun renderContent(intent: Intent) {
        val blockedPkg = intent.getStringExtra("blocked_package") ?: ""
        val endMs = intent.getLongExtra("end_ms", 0L)
        val ownerName = intent.getStringExtra("owner_name") ?: "حسين علي"

        val appName = try {
            val ai = packageManager.getApplicationInfo(blockedPkg, 0)
            packageManager.getApplicationLabel(ai).toString()
        } catch (_: Exception) {
            blockedPkg
        }

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(64, 96, 64, 96)
            background = GradientDrawable(
                GradientDrawable.Orientation.TOP_BOTTOM,
                intArrayOf(Color.parseColor("#0B0D16"), Color.parseColor("#1D1024"))
            )
        }

        val badge = TextView(this).apply {
            text = "🔒 وضع قفل التركيز"
            textSize = 15f
            setTextColor(Color.parseColor("#FF485A"))
            setTypeface(null, Typeface.BOLD)
            gravity = Gravity.CENTER
            setPadding(34, 16, 34, 16)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#2BFF485A"))
                cornerRadius = 50f
                setStroke(2, Color.parseColor("#88FF485A"))
            }
        }

        val title = TextView(this).apply {
            text = "تطبيق «$appName» مقفل الآن"
            textSize = 24f
            setTextColor(Color.WHITE)
            setTypeface(null, Typeface.BOLD)
            gravity = Gravity.CENTER
            setPadding(0, 36, 0, 14)
        }

        val subtitle = TextView(this).apply {
            text = "سيُفتح القفل تلقائياً فور انتهاء جلسة الدراسة الحالية"
            textSize = 15f
            setTextColor(Color.parseColor("#B8C4D9"))
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, 40)
        }

        countdownView = TextView(this).apply {
            text = "--:--"
            textSize = 46f
            setTextColor(Color.WHITE)
            typeface = Typeface.MONOSPACE
            gravity = Gravity.CENTER
            setPadding(48, 28, 48, 28)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#1AFFFFFF"))
                cornerRadius = 40f
                setStroke(2, Color.parseColor("#33FFFFFF"))
            }
        }

        val backBtn = Button(this).apply {
            text = "العودة إلى مؤقت برومودورو"
            textSize = 16f
            setTextColor(Color.WHITE)
            setTypeface(null, Typeface.BOLD)
            setPadding(40, 26, 40, 26)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#FF485A"))
                cornerRadius = 36f
            }
            setOnClickListener {
                val mainIntent = Intent(this@LockOverlayActivity, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                }
                startActivity(mainIntent)
                finish()
            }
        }

        val homeBtn = Button(this).apply {
            text = "الشاشة الرئيسية"
            textSize = 14f
            setTextColor(Color.parseColor("#CBD5E1"))
            setBackgroundColor(Color.TRANSPARENT)
            setPadding(24, 24, 24, 24)
            setOnClickListener {
                val homeIntent = Intent(Intent.ACTION_MAIN).apply {
                    addCategory(Intent.CATEGORY_HOME)
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK
                }
                startActivity(homeIntent)
                finish()
            }
        }

        val footer = TextView(this).apply {
            text = "برومودورو — $ownerName"
            textSize = 13f
            setTextColor(Color.parseColor("#64748B"))
            gravity = Gravity.CENTER
            setPadding(0, 42, 0, 0)
        }

        root.addView(badge)
        root.addView(title)
        root.addView(subtitle)
        root.addView(countdownView)

        val spacer = android.view.View(this)
        spacer.layoutParams = LinearLayout.LayoutParams(1, 48)
        root.addView(spacer)

        val btnParams = LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            LinearLayout.LayoutParams.WRAP_CONTENT
        )
        root.addView(backBtn, btnParams)
        root.addView(homeBtn)
        root.addView(footer)

        setContentView(root)

        if (endMs < 0L) {
            countdownView.text = "جلسة تدفق حر ∞"
        } else {
            val remaining = (endMs - System.currentTimeMillis()).coerceAtLeast(0L)
            if (remaining <= 0L) {
                FocusBlockerPrefs.clearLock(this)
                finish()
                return
            }
            timer = object : CountDownTimer(remaining, 1000L) {
                override fun onTick(millisUntilFinished: Long) {
                    val totalSec = millisUntilFinished / 1000L
                    val mins = totalSec / 60L
                    val secs = totalSec % 60L
                    countdownView.text = String.format("%02d:%02d", mins, secs)
                }

                override fun onFinish() {
                    FocusBlockerPrefs.clearLock(this@LockOverlayActivity)
                    finish()
                }
            }.start()
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        val homeIntent = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        startActivity(homeIntent)
        finish()
    }

    override fun onDestroy() {
        timer?.cancel()
        super.onDestroy()
    }
}
