# === Build stage ===
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -q -e -DskipTests package || true
COPY src ./src
RUN mvn -q -DskipTests package

# === Run stage ===
FROM eclipse-temurin:21-jre-alpine
ENV TZ=UTC
WORKDIR /opt/app
COPY --from=build /app/target/*.jar app.jar
EXPOSE 8080
# Actuator health per healthcheck
ENV MANAGEMENT_ENDPOINTS_WEB_EXPOSURE_INCLUDE=health,info
ENTRYPOINT ["java","-jar","/opt/app/app.jar"]
