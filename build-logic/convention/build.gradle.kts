plugins { `kotlin-dsl` }
gradlePlugin {
    plugins {
        register("finpulseApp")     { id = "finpulse.app";     implementationClass = "FinPulseAppConventionPlugin" }
        register("finpulseLibrary") { id = "finpulse.library"; implementationClass = "FinPulseLibraryConventionPlugin" }
        register("finpulseFeature") { id = "finpulse.feature"; implementationClass = "FinPulseFeatureConventionPlugin" }
    }
}
