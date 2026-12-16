# Sample apps

Three tiny versions of the same `inventory-app`. Learners never write code: they build, package and run these.

| Folder | Language | Used for | Run it |
|---|---|---|---|
| `java-app` | Java + Maven | Build automation: the lifecycle, dependencies, packaging a JAR | `mvn package`, then `java -jar target/inventory-app-1.0.0.jar` |
| `python-app` | Python + Flask | Containerizing an app with Docker | `docker build -t inventory-python:1.0.0 .`, then `docker run -p 5000:5000 inventory-python:1.0.0` |
| `node-app` | Node.js + Express | Containerizing an app with Docker | `docker build -t inventory-node:1.0.0 .`, then `docker run -p 3000:3000 inventory-node:1.0.0` |

Two more folders hold the Day 3 lab files. They contain configuration only, no app code:

| Folder | Used for | Run it |
|---|---|---|
| `kubernetes` | Running `inventory-python:1.0.0` as 3 replicas behind a NodePort Service | `minikube image load inventory-python:1.0.0`, then `kubectl apply -f kubernetes/inventory.yaml` |
| `ansible` | Inventory, ad-hoc commands, a playbook with a template and a handler, and the same setup as a role. It manages the lab VM itself (`localhost`) | `cd ansible`, then `ansible-playbook -i inventory.ini site.yml` (writes to `~/inventory-app`) |

Day 4 adds three more:

| Folder | Used for | Run it |
|---|---|---|
| `jenkins` | Installs Jenkins on the lab VM as a pre-configured Docker Compose service in `~/jenkins` | `bash jenkins/install-jenkins.sh` (about 10 minutes) |
| `java-app/Jenkinsfile` | CI pipeline: build, test, archive the JAR (Labs 8.3, 8.4) | Jenkins job "Pipeline script from SCM", Script Path `sample-apps/java-app/Jenkinsfile` |
| `capstone` | Git → Maven → Docker → Kubernetes pipeline, its Dockerfile and manifest | `~/jenkins/k8s-connect.sh`, then a Jenkins job with Script Path `sample-apps/capstone/Jenkinsfile` |

`java -jar target/inventory-app-1.0.0.jar serve` keeps the Java app running and answers HTTP on port 8080, for the capstone. Without `serve` it prints its status line and exits, as in the Day 2 labs.

The Java app also has a Dockerfile. It builds the JAR inside a Maven container and ships only the Java runtime and the JAR (a multi-stage build).

## Versions

| Item | Version |
|---|---|
| Maven image / VM Maven | `maven:3.10-eclipse-temurin-25` / 3.10.3 |
| Java runtime image | `eclipse-temurin:25-jre` |
| JUnit | 6.1.3 |
| Python image / Flask | `python:3.15-slim` / 3.1.3 |
| Node image / Express | `node:26-alpine` / 5.3.0 |

All three images were built and run successfully on 14 Dec 2026. The Kubernetes and Ansible files were tested on 16 Dec 2026 (Kubernetes v1.37.4 on minikube, ansible-core 2.21).
