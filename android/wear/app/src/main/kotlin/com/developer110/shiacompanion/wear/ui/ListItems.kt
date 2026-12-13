package com.developer110.shiacompanion.wear.ui

import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.paint
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.painter.ColorPainter
import androidx.wear.compose.material3.SurfaceTransformation

/*
 * On a round screen a list row is only as wide as the circle where it sits:
 * a full-width row that scrolls to the top or bottom edge has its corners
 * and text cut off by the bezel. Wear's TransformingLazyColumn answers this
 * by shrinking and fading each item as it nears an edge, but only for items
 * that apply the transformation themselves. Material components take it as
 * `transformation = SurfaceTransformation(spec)`; the app's own rows use the
 * modifiers below, each after `Modifier.transformedHeight(this, spec)` so the
 * list packs the shrunken rows together.
 *
 * Wear's own spec alone still let rows run past the circle just inside the
 * edge zones (Play rejected 100146 and 100147), so the screens take theirs
 * from rememberRoundScreenTransformationSpec (RoundScreenFit.kt), which also
 * shrinks each item until it fits. RoundScreenFitTest checks every screen.
 */

/**
 * A rounded [color] background in [shape] that shrinks with [transformation]
 * near the screen's edges, as a Material button's container does. Padding
 * after this goes inside the background.
 */
@Composable
fun Modifier.transformingSurface(
    transformation: SurfaceTransformation,
    color: Color,
    shape: Shape,
): Modifier {
    val painter = remember(transformation, color, shape) {
        transformation.createContainerPainter(ColorPainter(color), shape)
    }
    // The same order as Wear Material's own surfaces: the container's
    // transformation outermost, then the background, then the content's.
    return Modifier
        .graphicsLayer { with(transformation) { applyContainerTransformation() } }
        .then(this)
        .paint(painter, sizeToIntrinsics = false)
        .graphicsLayer {
            this.shape = shape
            with(transformation) { applyContentTransformation() }
            clip = true
        }
}

/** The same shrinking and fading for an item with no background, such as a line of text. */
fun Modifier.transforming(transformation: SurfaceTransformation): Modifier =
    graphicsLayer { with(transformation) { applyContainerTransformation() } }
        .graphicsLayer { with(transformation) { applyContentTransformation() } }
