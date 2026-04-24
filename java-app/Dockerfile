# Stage 1 – Build
FROM gradle:8.7-jdk21 AS builder

WORKDIR /app

# Copy gradle wrapper and config first for layer caching
COPY gradlew gradlew
COPY gradle gradle
COPY build.gradle settings.gradle ./

# Download dependencies before copying source (cache layer)
RUN ./gradlew dependencies --no-daemon || true

COPY src src

RUN ./gradlew clean bootWar --no-daemon

# Stage 2 – Runtime (Tomcat 10.1 + JDK 21)
FROM tomcat:10.1-jdk21-temurin

# Remove default Tomcat apps
RUN rm -rf /usr/local/tomcat/webapps/*

# Copy built WAR as ROOT.war so it serves at /
COPY --from=builder /app/build/libs/*.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080

CMD ["catalina.sh", "run"]
