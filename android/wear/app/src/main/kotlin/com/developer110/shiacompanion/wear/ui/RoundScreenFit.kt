package com.developer110.shiacompanion.wear.ui

import androidx.compose.foundation.BorderStroke
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.graphics.GraphicsLayerScope
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.graphics.painter.Painter
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.unit.dp
import androidx.wear.compose.foundation.lazy.TransformingLazyColumnItemScrollProgress
import androidx.wear.compose.material3.lazy.TransformationSpec
import androidx.wear.compose.material3.lazy.TransformedContainerPainterScope
import androidx.wear.compose.material3.lazy.rememberTransformationSpec
import kotlin.math.ceil
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min

/**
 * [rememberTransformationSpec]'s shrinking and fading, plus a guarantee that
 * no list item is ever drawn past a round screen's edge.
 *
 * Wear's own spec scales an item down only once it is deep in the top or
 * bottom edge zone. Just inside that zone a full-width row is still almost
 * full size while the circle is already narrower, so its corners and the
 * ends of its text land outside the screen. Play's review rejected the watch
 * app twice for exactly that (100146: event rows and the "waiting for phone"
 * text; 100147: the hijri date line on home, event cards in the calendar).
 *
 * This spec works out where each item will be drawn and scales it down as
 * far as it takes for its rounded box to fit inside the circle, whenever that
 * is smaller than what Wear's spec would do. An item that would need to be
 * smaller than [MIN_SCALE] to fit (one half off the screen) fades out rather
 * than shrinking to nothing. On a square screen it is Wear's spec unchanged.
 *
 * Every item using it must fill the list's width, as all the app's rows do:
 * the spec sizes each item's slot before the item is laid out, so it takes
 * the width from the list's padding, not from the item.
 * `RoundScreenFitTest` scrolls every list screen and fails on any pixel drawn
 * outside the circle.
 */
@Composable
fun rememberRoundScreenTransformationSpec(): TransformationSpec {
    val base = rememberTransformationSpec()
    val configuration = LocalConfiguration.current
    val density = LocalDensity.current
    return remember(base, configuration, density) {
        if (!configuration.isScreenRound) return@remember base
        with(density) {
            val width = configuration.screenWidthDp.dp.toPx()
            val height = configuration.screenHeightDp.dp.toPx()
            // ScreenScaffold's default horizontal padding: 5.2% of the
            // screen's width, rounded up to a whole dp.
            val padding = ceil(configuration.screenWidthDp * 0.052f).dp.toPx()
            RoundScreenFitSpec(
                base = base,
                screenHeight = height,
                radius = min(width, height) / 2f - EDGE_MARGIN.toPx(),
                itemWidth = width - 2 * padding,
                cornerRadius = CORNER_RADIUS.toPx(),
            )
        }
    }
}

/** Kept clear between an item and the screen's edge. */
private val EDGE_MARGIN = 2.dp

/**
 * The corner radius assumed for every item. The app's rows and Wear's
 * buttons are at least this round; a rounder shape only fits more easily.
 */
private val CORNER_RADIUS = 16.dp

/** Below this an item is not shrunk further; it has faded out by then. */
private const val MIN_SCALE = 0.3f

/** How far above [MIN_SCALE] an item starts to fade. */
private const val FADE_RANGE = 0.15f

internal class RoundScreenFitSpec(
    private val base: TransformationSpec,
    private val screenHeight: Float,
    private val radius: Float,
    private val itemWidth: Float,
    private val cornerRadius: Float,
) : TransformationSpec {

    override fun getTransformedHeight(
        measuredHeight: Int,
        scrollProgress: TransformingLazyColumnItemScrollProgress,
    ): Int {
        val baseHeight = base.getTransformedHeight(measuredHeight, scrollProgress)
        if (scrollProgress.isUnspecified || measuredHeight == 0) return baseHeight
        val scale = scale(measuredHeight.toFloat(), scrollProgress, baseHeight)
        return min(baseHeight, ceil(scale * measuredHeight).toInt())
    }

    override fun GraphicsLayerScope.applyContentTransformation(
        scrollProgress: TransformingLazyColumnItemScrollProgress
    ) = with(base) { applyContentTransformation(scrollProgress) }

    override fun GraphicsLayerScope.applyContainerTransformation(
        scrollProgress: TransformingLazyColumnItemScrollProgress
    ) {
        with(base) { applyContainerTransformation(scrollProgress) }
        if (scrollProgress.isUnspecified || size.height <= 0f) return
        val height = size.height
        val baseHeight = base.getTransformedHeight(ceil(height).toInt(), scrollProgress)
        val fit = fitScale(height, scrollProgress)
        val scale = scale(height, scrollProgress, baseHeight)
        // The same placement as Wear's spec: the list puts the item at the
        // top of a slot `scale` times its height, so shrink it to the top.
        scaleX = scale
        scaleY = scale
        translationY = -height * (1f - scale) / 2f
        alpha *= ((fit - MIN_SCALE) / FADE_RANGE).coerceIn(0f, 1f)
    }

    override fun TransformedContainerPainterScope.createTransformedContainerPainter(
        painter: Painter,
        shape: Shape,
        border: BorderStroke?,
    ): Painter = with(base) { createTransformedContainerPainter(painter, shape, border) }

    /** Wear's scale or the fitting one, whichever is smaller, but not below [MIN_SCALE]. */
    private fun scale(height: Float, progress: TransformingLazyColumnItemScrollProgress, baseHeight: Int): Float {
        val baseScale = (baseHeight / height).coerceAtMost(1f)
        return max(min(baseScale, fitScale(height, progress)), MIN_SCALE)
    }

    /**
     * The largest scale, up to 1, at which an item [height] tall, at
     * [progress], stays inside the circle; 0 if none does.
     *
     * The list measures items outward from the one at the centre: below it,
     * each item hangs from its top edge (exactly `topOffsetFraction` down);
     * above it, each sits on its bottom edge. Scaled by `s`, an item is then
     * `itemWidth * s` wide and `height * s` tall, and fits when its rounded
     * corners do.
     */
    internal fun fitScale(height: Float, progress: TransformingLazyColumnItemScrollProgress): Float {
        val center = screenHeight / 2f
        val top = progress.topOffsetFraction * screenHeight
        val bottom = progress.bottomOffsetFraction * screenHeight
        val above = bottom <= center
        fun fits(s: Float): Boolean {
            val (from, to) = if (above) (bottom - height * s) to bottom else top to (top + height * s)
            val far = max(center - from, to - center)
            val corner = cornerRadius * s
            val x = max(0f, itemWidth * s / 2f - corner)
            val y = max(0f, far - corner)
            return hypot(x, y) + corner <= radius
        }
        if (fits(1f)) return 1f
        if (!fits(0f)) return 0f
        var low = 0f
        var high = 1f
        repeat(14) {
            val mid = (low + high) / 2f
            if (fits(mid)) low = mid else high = mid
        }
        return low
    }
}
