package {{APP_ID}}

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.animation.AnimatedContentTransitionScope
import androidx.compose.animation.ContentTransform
import androidx.compose.animation.EnterExitState
import androidx.compose.animation.EnterTransition
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.animateDp
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.TransformOrigin
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.navigation3.rememberViewModelStoreNavEntryDecorator
import androidx.navigation3.runtime.NavKey
import androidx.navigation3.runtime.entryProvider
import androidx.navigation3.runtime.rememberNavBackStack
import androidx.navigation3.runtime.rememberSaveableStateHolderNavEntryDecorator
import androidx.navigation3.scene.Scene
import androidx.navigation3.ui.LocalNavAnimatedContentScope
import androidx.navigation3.ui.NavDisplay
import androidx.navigationevent.NavigationEvent
import kotlinx.serialization.Serializable

@Serializable data object HomeRoute : NavKey

@Serializable data object AboutRoute : NavKey

/** One rhythm for everything that moves: short, eased. */
object Motion {
    const val FAST_MS = 150
    const val BASE_MS = 200
    const val SCREEN_MS = 250

    /** What enters, leaves or answers a touch: it starts at once. */
    val EaseOut = CubicBezierEasing(0.22f, 1f, 0.36f, 1f)
}

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            MaterialTheme(colorScheme = if (isSystemInDarkTheme()) darkColorScheme() else lightColorScheme()) {
                AppNavDisplay()
            }
        }
    }
}

/**
 * The pages are a back stack the App owns: add a route to open a page, remove the last to go back.
 * Never put a BackHandler on a page only to pop it: it takes the system back gesture, and the
 * predictive back animation is lost. Work to do on leaving goes in a ViewModel's onCleared.
 */
@Composable
private fun AppNavDisplay() {
    val backStack = rememberNavBackStack(HomeRoute)
    val back: () -> Unit = { backStack.removeLastOrNull() }
    NavDisplay(
        backStack = backStack,
        onBack = back,
        // The second decorator gives each page its own ViewModels, cleared when the page is popped.
        entryDecorators = listOf(rememberSaveableStateHolderNavEntryDecorator(), rememberViewModelStoreNavEntryDecorator()),
        transitionSpec = { fadeIn(tween(Motion.BASE_MS, easing = Motion.EaseOut)) togetherWith fadeOut(tween(Motion.FAST_MS, easing = Motion.EaseOut)) },
        popTransitionSpec = { backPreview(NavigationEvent.EDGE_LEFT) },
        predictivePopTransitionSpec = { edge -> backPreview(edge) },
        entryProvider = entryProvider {
            entry<HomeRoute> { Page { HomeScreen(onAbout = { backStack.add(AboutRoute) }) } }
            entry<AboutRoute> { Page { AboutScreen(onBack = back) } }
        },
    )
}

/**
 * Back, by the system gesture or the back arrow: the page shrinks toward the side the finger came
 * from, like a card lifted off the one below, which shows at once. The gesture scrubs this, so the
 * scale follows the finger linearly; the fade waits for the end, so the page stays solid while the
 * user is still deciding. The back arrow plays it as a swipe from the left.
 */
private fun <T : Any> AnimatedContentTransitionScope<Scene<T>>.backPreview(edge: Int): ContentTransform {
    // Pinned on the far side, so the near side follows the finger.
    val pivot = if (edge == NavigationEvent.EDGE_RIGHT) TransformOrigin(0f, 0.5f) else TransformOrigin(1f, 0.5f)
    return EnterTransition.None togetherWith
        scaleOut(tween(Motion.SCREEN_MS, easing = LinearEasing), targetScale = 0.9f, transformOrigin = pivot) +
        fadeOut(tween(Motion.SCREEN_MS - BACK_FADE_DELAY_MS, delayMillis = BACK_FADE_DELAY_MS, easing = LinearEasing))
}

private const val BACK_FADE_DELAY_MS = 150

/** One destination: its corners round as it leaves, so the shrinking page reads as a card. */
@Composable
private fun Page(content: @Composable () -> Unit) {
    val corner by LocalNavAnimatedContentScope.current.transition.animateDp(
        transitionSpec = { tween(Motion.SCREEN_MS, easing = LinearEasing) },
        label = "back corners",
    ) { if (it == EnterExitState.PostExit) 28.dp else 0.dp }
    Box(Modifier.clip(RoundedCornerShape(corner))) { content() }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun HomeScreen(onAbout: () -> Unit) {
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.app_name)) },
                actions = { TextButton(onClick = onAbout) { Text(stringResource(R.string.about)) } },
            )
        },
    ) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding),
            verticalArrangement = Arrangement.Center,
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Text(stringResource(R.string.app_name), style = MaterialTheme.typography.headlineMedium)
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun AboutScreen(onBack: () -> Unit) {
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.about)) },
                navigationIcon = { TextButton(onClick = onBack) { Text(stringResource(R.string.back)) } },
            )
        },
    ) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding),
            verticalArrangement = Arrangement.Center,
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Text(stringResource(R.string.app_name), style = MaterialTheme.typography.headlineMedium)
            Text(
                stringResource(R.string.version, BuildConfig.VERSION_NAME, BuildConfig.VERSION_CODE),
                style = MaterialTheme.typography.bodyMedium,
            )
        }
    }
}
