-keep class io.flutter.** { *; }
-dontwarn io.flutter.**
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod
-dontwarn com.google.android.play.core.**
-keepclassmembers enum * { *; }

# Hedge rules: plugins that use reflection/Gson/JNI in release (R8) builds.
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keep class com.revenuecat.purchases.** { *; }
-dontwarn com.revenuecat.purchases.**
-keep class com.google.android.gms.ads.** { *; }
-keep class com.google.android.ump.** { *; }
-dontwarn com.google.android.gms.**
-keep class io.flutter.plugins.googlemobileads.** { *; }

# Audio plugins (just_audio / audio_session)
-keep class com.ryanheise.just_audio.** { *; }
-dontwarn com.ryanheise.just_audio.**
-keep class com.ryanheise.audio_session.** { *; }
-dontwarn com.ryanheise.audio_session.**
