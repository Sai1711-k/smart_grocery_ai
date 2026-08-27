# Flutter-specific ProGuard rules
-keep class io.flutter.** { *; }
-keep class io.flutter.embedding.** { *; }

# Keep Google Fonts
-keep class com.google.android.gms.** { *; }

# Keep http package
-keep class com.squareup.** { *; }

# Keep secure storage
-keep class androidx.security.** { *; }

# General Android rules
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable
-keep public class * extends java.lang.Exception

# Ignore Play Core missing class warnings
-dontwarn com.google.android.play.core.**
