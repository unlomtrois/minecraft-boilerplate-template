# Toolchain image for building a Gradle-based Minecraft mod. The project source
# is bind-mounted at run time (see compose.yaml); nothing is copied into the
# image, so changing code never rebuilds the image.
#
# CUSTOMIZE: pin the Gradle version to match gradle/wrapper/gradle-wrapper.properties.
FROM gradle:8.9-jdk21

ENV GRADLE_USER_HOME=/gradle-home
WORKDIR /workspace
