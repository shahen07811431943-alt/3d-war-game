package com.war.game3d

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.view.MotionEvent
import android.view.View
import kotlin.math.max
import kotlin.math.min

/**
 * A self-contained, non-graphic village strategy prototype.
 * The map is drawn in a stylised 2.5D/isometric perspective using Android Canvas.
 */
class VillageGameView(context: Context) : View(context) {
    private val p = Paint(Paint.ANTI_ALIAS_FLAG)
    private val buttonBuild = RectF(24f, 454f, 300f, 522f)
    private val buttonRecruit = RectF(330f, 454f, 620f, 522f)
    private val buttonStart = RectF(650f, 454f, 936f, 522f)

    private var gold = 180
    private var food = 120
    private var villagers = 24
    private var guards = 8
    private var houses = 6
    private var rounds = 0
    private var running = false
    private var won = false
    private var message = "ابنِ قريتك، اجمع الموارد، واحمِ ساحة القرية"
    private var influence = 0f
    private var tick = 0

    private data class Unit(var x: Float, var y: Float, val team: Int, var targetX: Float, var targetY: Float)
    private val units = mutableListOf<Unit>()

    init {
        isFocusable = true
        repeat(8) { i ->
            units.add(Unit(180f + (i % 4) * 24f, 282f + (i / 4) * 24f, 0, 180f, 280f))
        }
        repeat(7) { i ->
            units.add(Unit(750f + (i % 4) * 22f, 150f + (i / 4) * 24f, 1, 750f, 160f))
        }
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        canvas.save()
        canvas.scale(width / 960f, height / 540f)
        drawWorld(canvas)
        drawHud(canvas)
        drawControls(canvas)
        canvas.restore()
        if (running && !won) {
            updateWorld()
            postInvalidateDelayed(40L)
        }
    }

    private fun drawWorld(c: Canvas) {
        c.drawColor(Color.rgb(150, 199, 220))
        p.color = Color.rgb(96, 151, 89)
        c.drawRect(0f, 52f, 960f, 540f, p)

        // rolling fields
        p.color = Color.rgb(116, 168, 91)
        c.drawOval(35f, 110f, 410f, 420f, p)
        c.drawOval(560f, 95f, 925f, 410f, p)
        p.color = Color.rgb(174, 155, 105)
        val road = Path().apply {
            moveTo(0f, 335f); lineTo(960f, 205f); lineTo(960f, 255f); lineTo(0f, 390f); close()
        }
        c.drawPath(road, p)

        // river and bridge
        p.color = Color.rgb(73, 157, 190)
        c.drawOval(385f, 95f, 565f, 430f, p)
        p.color = Color.rgb(147, 117, 79)
        c.drawRoundRect(438f, 215f, 520f, 265f, 8f, 8f, p)
        p.color = Color.rgb(210, 190, 145)
        c.drawRect(444f, 220f, 514f, 226f, p)
        c.drawRect(444f, 250f, 514f, 256f, p)

        // fields
        for (i in 0..4) {
            p.color = if (i % 2 == 0) Color.rgb(193, 166, 84) else Color.rgb(210, 184, 99)
            c.drawRect(55f + i * 54f, 115f, 98f + i * 54f, 175f, p)
            p.color = Color.rgb(121, 105, 57)
            for (row in 0..3) c.drawLine(58f + i * 54f, 124f + row * 12f, 95f + i * 54f, 124f + row * 12f, p)
        }

        // village wall and gate
        p.color = Color.rgb(177, 164, 137)
        p.style = Paint.Style.STROKE
        p.strokeWidth = 10f
        c.drawRoundRect(95f, 185f, 370f, 385f, 18f, 18f, p)
        p.style = Paint.Style.FILL
        p.color = Color.rgb(96, 151, 89)
        c.drawRect(214f, 378f, 260f, 393f, p)

        // houses
        drawHouse(c, 130f, 215f, 1.0f)
        drawHouse(c, 270f, 215f, 0.9f)
        drawHouse(c, 150f, 315f, 0.8f)
        drawHouse(c, 290f, 315f, 0.8f)
        drawHouse(c, 575f, 275f, 1.0f)
        drawHouse(c, 700f, 300f, 0.85f)
        drawWell(c, 225f, 285f)
        drawTrees(c)

        // central objective plaza
        p.color = Color.rgb(208, 194, 150)
        c.drawOval(405f, 280f, 555f, 365f, p)
        p.color = Color.rgb(250, 220, 120)
        c.drawCircle(480f, 315f, 19f, p)
        p.color = Color.rgb(80, 66, 46)
        c.drawRect(478f, 270f, 482f, 315f, p)
        p.color = Color.rgb(230, 80, 65)
        val flag = Path().apply { moveTo(482f, 272f); lineTo(514f, 281f); lineTo(482f, 291f); close() }
        c.drawPath(flag, p)

        // team units: abstract tokens, no graphic combat
        units.forEach { unit ->
            p.color = if (unit.team == 0) Color.rgb(42, 95, 210) else Color.rgb(190, 66, 54)
            c.drawCircle(unit.x, unit.y, 9f, p)
            p.color = Color.WHITE
            c.drawCircle(unit.x - 2f, unit.y - 2f, 2.5f, p)
            p.color = Color.argb(70, 0, 0, 0)
            c.drawOval(unit.x - 10f, unit.y + 7f, unit.x + 10f, unit.y + 12f, p)
        }

        // gentle decorative clouds
        p.color = Color.argb(160, 255, 255, 255)
        c.drawCircle(115f, 75f, 18f, p)
        c.drawCircle(136f, 72f, 23f, p)
        c.drawCircle(158f, 77f, 16f, p)
    }

    private fun drawHouse(c: Canvas, x: Float, y: Float, scale: Float) {
        c.save()
        c.translate(x, y)
        c.scale(scale, scale)
        p.color = Color.rgb(115, 79, 54)
        c.drawRect(0f, 24f, 66f, 70f, p)
        p.color = Color.rgb(218, 190, 145)
        c.drawRect(5f, 30f, 61f, 68f, p)
        p.color = Color.rgb(146, 72, 52)
        val roof = Path().apply { moveTo(-5f, 31f); lineTo(32f, 0f); lineTo(72f, 31f); close() }
        c.drawPath(roof, p)
        p.color = Color.rgb(91, 59, 43)
        c.drawRect(27f, 47f, 40f, 68f, p)
        p.color = Color.rgb(119, 175, 193)
        c.drawRect(9f, 40f, 21f, 52f, p)
        c.restore()
    }

    private fun drawWell(c: Canvas, x: Float, y: Float) {
        p.color = Color.rgb(122, 119, 105)
        c.drawOval(x - 20f, y - 9f, x + 20f, y + 12f, p)
        p.color = Color.rgb(65, 127, 164)
        c.drawOval(x - 12f, y - 5f, x + 12f, y + 7f, p)
    }

    private fun drawTrees(c: Canvas) {
        val points = arrayOf(70f to 225f, 75f to 300f, 385f to 145f, 610f to 140f, 850f to 260f, 900f to 330f, 650f to 390f)
        points.forEach { (x, y) ->
            p.color = Color.rgb(102, 72, 48)
            c.drawRect(x - 4f, y, x + 4f, y + 22f, p)
            p.color = Color.rgb(42, 112, 62)
            c.drawCircle(x, y - 8f, 18f, p)
            p.color = Color.rgb(63, 137, 73)
            c.drawCircle(x - 7f, y - 14f, 10f, p)
        }
    }

    private fun drawHud(c: Canvas) {
        p.color = Color.argb(220, 24, 34, 43)
        c.drawRoundRect(18f, 12f, 942f, 62f, 14f, 14f, p)
        p.color = Color.WHITE
        p.textSize = 19f
        p.textAlign = Paint.Align.LEFT
        c.drawText("الذهب: $gold", 38f, 43f, p)
        c.drawText("الطعام: $food", 170f, 43f, p)
        c.drawText("السكان: $villagers", 315f, 43f, p)
        c.drawText("الحراس: $guards", 470f, 43f, p)
        c.drawText("المنازل: $houses", 615f, 43f, p)
        c.drawText("الجولات: $rounds", 770f, 43f, p)

        p.color = Color.argb(210, 20, 29, 35)
        c.drawRoundRect(210f, 397f, 750f, 440f, 10f, 10f, p)
        p.color = Color.WHITE
        p.textSize = 17f
        p.textAlign = Paint.Align.CENTER
        c.drawText(message, 480f, 425f, p)

        // objective progress
        p.color = Color.argb(170, 20, 25, 30)
        c.drawRoundRect(390f, 72f, 570f, 88f, 8f, 8f, p)
        p.color = Color.rgb(205, 205, 205)
        c.drawRoundRect(395f, 77f, 565f, 83f, 4f, 4f, p)
        p.color = Color.rgb(62, 132, 220)
        c.drawRoundRect(395f, 77f, 395f + 170f * influence.coerceIn(0f, 1f), 83f, 4f, 4f, p)
    }

    private fun drawControls(c: Canvas) {
        drawButton(c, buttonBuild, "بناء منزل  -  50 ذهب", Color.rgb(94, 123, 73))
        drawButton(c, buttonRecruit, "تجنيد حراس  -  30 طعام", Color.rgb(61, 100, 170))
        drawButton(c, buttonStart, if (running) "إيقاف الجولة" else "بدء الجولة", Color.rgb(153, 91, 54))
    }

    private fun drawButton(c: Canvas, rect: RectF, label: String, color: Int) {
        p.color = Color.argb(75, 0, 0, 0)
        c.drawRoundRect(rect.left, rect.top + 5f, rect.right, rect.bottom + 5f, 13f, 13f, p)
        p.color = color
        c.drawRoundRect(rect, 13f, 13f, p)
        p.color = Color.WHITE
        p.textSize = 20f
        p.textAlign = Paint.Align.CENTER
        c.drawText(label, rect.centerX(), rect.centerY() + 7f, p)
    }

    private fun updateWorld() {
        tick++
        if (tick % 18 == 0) {
            gold += houses
            food = max(0, food - 1)
            if (food == 0) message = "مخزون الطعام منخفض؛ طوّر الحقول أو انتظر الإمدادات"
        }
        if (tick % 3 == 0) {
            units.filter { it.team == 0 }.forEach { moveToward(it, 1.2f) }
            units.filter { it.team == 1 }.forEach { moveToward(it, 0.7f) }
        }
        val friendlyAtCenter = units.count { it.team == 0 && distance(it.x, it.y, 480f, 315f) < 75f }
        val rivalAtCenter = units.count { it.team == 1 && distance(it.x, it.y, 480f, 315f) < 75f }
        influence = (influence + (friendlyAtCenter - rivalAtCenter) * 0.0008f).coerceIn(0f, 1f)
        if (influence >= 1f) {
            won = true
            running = false
            message = "نجحت في السيطرة على الساحة! أحسنت إدارة القرية."
        }
    }

    private fun moveToward(unit: Unit, speed: Float) {
        val dx = unit.targetX - unit.x
        val dy = unit.targetY - unit.y
        val length = kotlin.math.sqrt(dx * dx + dy * dy)
        if (length > 1f) {
            unit.x += dx / length * min(speed, length)
            unit.y += dy / length * min(speed, length)
        }
    }

    private fun distance(x1: Float, y1: Float, x2: Float, y2: Float): Float {
        val dx = x1 - x2
        val dy = y1 - y2
        return kotlin.math.sqrt(dx * dx + dy * dy)
    }

    override fun onTouchEvent(event: MotionEvent): Boolean {
        if (event.action != MotionEvent.ACTION_UP) return true
        val x = event.x * 960f / width
        val y = event.y * 540f / height
        when {
            buttonBuild.contains(x, y) -> {
                if (gold >= 50) {
                    gold -= 50; houses++; villagers += 2
                    message = "تم بناء منزل جديد؛ ازداد عدد السكان"
                } else message = "تحتاج إلى 50 ذهباً لبناء منزل"
            }
            buttonRecruit.contains(x, y) -> {
                if (food >= 30) {
                    food -= 30; guards += 2
                    repeat(2) { units.add(Unit(185f, 290f, 0, 185f, 290f)) }
                    message = "انضم حارسان جديدان إلى فريق القرية"
                } else message = "الطعام غير كافٍ للتجنيد"
            }
            buttonStart.contains(x, y) -> {
                if (!won) {
                    running = !running
                    if (running) {
                        rounds++
                        units.filter { it.team == 0 }.forEach { it.targetX = 480f; it.targetY = 315f }
                        units.filter { it.team == 1 }.forEach { it.targetX = 480f; it.targetY = 315f }
                        message = "بدأت الجولة: وجّه وحداتك بالضغط على الخريطة"
                    } else message = "توقفت الجولة مؤقتاً"
                }
            }
            y in 95f..390f -> {
                units.filter { it.team == 0 }.forEach { it.targetX = x; it.targetY = y }
                message = "تم توجيه وحداتك إلى الموقع المحدد"
            }
        }
        invalidate()
        return true
    }
}
