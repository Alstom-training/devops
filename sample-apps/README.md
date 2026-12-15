# Sample apps

Three tiny versions of the same `inventory-app`. Learners never write code: they build, package and run these.

| Folder | Language | Used for | Run it |
|---|---|---|---|
| `java-app` | Java + Maven | Build automation: the lifecycle, dependencies, packaging a JAR | `mvn package`, then `java -jar target/inventory-app-1.0.0.jar` |
| `python-app` | Python + Flask | Containerizing an app with Docker | `docker build -t inventory-python:1.0.0 .`, then `docker run -p 5000:5000 inventory-python:1.0.0` |
| `node-app` | Node.js + Express | Containerizing an app with Docker | `docker build -t inventory-node:1.0.0 .`, then `docker run -p 3000:3000 inventory-node:1.0.0` |

The Java app also has a Dockerfile. It builds the JAR inside a Maven container and ships only the Java runtime and the JAR (a multi-stage build).

## Versions

| Item | Version |
|---|---|
| Maven image / VM Maven | `maven:3.10-eclipse-temurin-25` / 3.10.3 |
| Java runtime image | `eclipse-temurin:25-jre` |
| JUnit | 6.1.3 |
| Python image / Flask | `python:3.15-slim` / 3.1.3 |
| Node image / Express | `node:26-alpine` / 5.3.0 |

All three images were built and run successfully on 14 Dec 2026.
