# PLANTILLA (variante compose): imagen SOLO de la app Spring Boot.
# Nginx y PostgreSQL usan sus imagenes oficiales en docker-compose.yml.

# CAMBIAR: version de Java = <java.version> del pom.xml
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /build
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
COPY src ./src
RUN mvn -B -q package -DskipTests

# CAMBIAR: misma version de Java (17-jre, 21-jre...)
FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=build /build/target/*.jar app.jar
# CAMBIAR: puerto de server.port en application.properties
EXPOSE 5000
ENTRYPOINT ["java", "-jar", "app.jar"]
