# flutter_gemma_mediapipe — MediaPipe / protobuf classes referenced by
# compiled code paths this app never exercises (debug-only profiling,
# annotation-processor artifacts not shipped at runtime).
-keep class com.google.mediapipe.** { *; }
-dontwarn com.google.mediapipe.**

-keep class com.google.protobuf.** { *; }
-dontwarn com.google.protobuf.**

-dontwarn com.google.auto.value.extension.memoized.Memoized
