# Stage 1: build the JAR with Maven (nothing needs to be installed on your machine)
FROM maven:3.10-eclipse-temurin-25 AS build
WORKDIR /src
COPY pom.xml .
COPY src ./src
RUN mvn -q package

# Stage 2: only the Java runtime and the JAR go into the final image
FROM eclipse-temurin:25-jre
WORKDIR /app
COPY --from=build /src/target/inventory-app-1.0.0.jar app.jar
USER 1000
CMD ["java", "-jar", "app.jar"]
