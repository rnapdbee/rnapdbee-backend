FROM maven:3.9.11-eclipse-temurin-25-alpine AS build

WORKDIR /app

# Keep resolution off Maven Central's rate-limited path (see maven-settings.xml).
COPY maven-settings.xml /root/.m2/settings.xml

COPY pom.xml /app/pom.xml

RUN mvn dependency:resolve -DskipTests -B

COPY src /app/src

RUN mvn -Pdev clean install

#######################################

FROM eclipse-temurin:25-alpine

COPY --from=build /app/target/*.jar /app.jar

EXPOSE 8080

ENTRYPOINT ["java", \
    "-XX:+ExitOnOutOfMemoryError", \
    "-XX:+UseContainerSupport", \
    "-XX:ActiveProcessorCount=2", \
    "-Xmx512m", \
    "-Xms256m", \
    "-XX:+UseG1GC", \
    "-jar", "/app.jar"]
