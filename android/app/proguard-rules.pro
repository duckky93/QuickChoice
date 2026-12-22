# Flutter's Gradle plugin adds this file to release builds automatically.

# The AdMob SDK brings in WorkManager 2.7.0 and Room 2.2.5. Their own rules are
# "-keep class * extends X" with no member block. Since Android Gradle Plugin 9,
# R8 no longer reads that as also keeping the no-argument constructor, so it
# strips it, although both libraries create these classes by reflection.
# WorkManager starts before the first activity: without its database
# constructor, the release app crashes on launch.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class * extends androidx.work.InputMerger { <init>(); }
