package com.war.game3d

import android.graphics.Color
import android.opengl.GLSurfaceView
import android.os.Bundle
import android.view.MotionEvent
import android.widget.FrameLayout
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity

class MainActivity : AppCompatActivity() {

    private lateinit var glSurfaceView: GLSurfaceView
    private lateinit var gameRenderer: GameRenderer
    private lateinit var scoreTextView: TextView
    private lateinit var healthTextView: TextView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val container = FrameLayout(this)

        glSurfaceView = GLSurfaceView(this).apply {
            setEGLContextClientVersion(2)
            gameRenderer = GameRenderer { score, health ->
                runOnUiThread {
                    scoreTextView.text = "النقاط: $score"
                    healthTextView.text = "الصحة: $health%"
                }
            }
            setRenderer(gameRenderer)
        }

        scoreTextView = TextView(this).apply {
            text = "النقاط: 0"
            setTextColor(Color.WHITE)
            textSize = 20f
            setPadding(40, 40, 0, 0)
        }

        healthTextView = TextView(this).apply {
            text = "الصحة: 100%"
            setTextColor(Color.GREEN)
            textSize = 20f
            setPadding(40, 100, 0, 0)
        }

        container.addView(glSurfaceView)
        container.addView(scoreTextView)
        container.addView(healthTextView)

        setContentView(container)
    }

    override fun onTouchEvent(event: MotionEvent): Boolean {
        if (event.action == MotionEvent.ACTION_DOWN || event.action == MotionEvent.ACTION_MOVE) {
            val x = event.x / glSurfaceView.width
            val y = event.y / glSurfaceView.height
            gameRenderer.handleTouch(x, y)
            return true
        } else if (event.action == MotionEvent.ACTION_UP) {
            gameRenderer.fireWeapon()
            return true
        }
        return super.onTouchEvent(event)
    }

    override fun onPause() {
        super.onPause()
        glSurfaceView.onPause()
    }

    override fun onResume() {
        super.onResume()
        glSurfaceView.onResume()
    }
}
