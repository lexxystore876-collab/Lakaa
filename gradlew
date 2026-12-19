#!/bin/sh
# Launcher Gradle Wrapper (minimal). Membutuhkan gradle/wrapper/gradle-wrapper.jar.
# Jika jar belum ada, jalankan:  gradle wrapper --gradle-version 8.7
# (workflow GitHub Actions melakukannya otomatis).
APP_HOME=$(cd "$(dirname "$0")" && pwd -P)
CLASSPATH="$APP_HOME/gradle/wrapper/gradle-wrapper.jar"

if [ ! -f "$CLASSPATH" ]; then
    echo "ERROR: $CLASSPATH tidak ditemukan." >&2
    echo "Jalankan 'gradle wrapper --gradle-version 8.7' atau salin gradle-wrapper.jar dari project Android lain." >&2
    exit 1
fi

if [ -n "$JAVA_HOME" ] && [ -x "$JAVA_HOME/bin/java" ]; then
    JAVACMD="$JAVA_HOME/bin/java"
else
    JAVACMD=java
fi

exec "$JAVACMD" -Xmx64m -Xms64m -classpath "$CLASSPATH" org.gradle.wrapper.GradleWrapperMain "$@"
