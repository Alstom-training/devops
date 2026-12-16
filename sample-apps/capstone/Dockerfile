# Capstone image: only the Java runtime and the JAR that the pipeline has just built and tested.
# Build context: sample-apps/java-app/target (the pipeline passes it).
FROM eclipse-temurin:25-jre
WORKDIR /app
COPY inventory-app-1.0.0.jar app.jar
USER 1000
EXPOSE 8080
CMD ["java", "-jar", "app.jar", "serve"]
