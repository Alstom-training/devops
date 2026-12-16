#!/usr/bin/env bash
# Day 4, Lab 8.1: install Jenkins, pre-configured, as a standalone Docker Compose service (no minikube needed)
# Run from the course repository: bash sample-apps/jenkins/install-jenkins.sh   (about 10 minutes)
# - No setup wizard; admin user + settings from Configuration as Code (~/jenkins/casc/jenkins.yaml)
# - Plugins pre-installed (latest compatible) from ~/jenkins/plugins.txt
# - Image adds: docker CLI, kubectl, maven, ansible; pipelines use the VM's Docker via docker.sock
# - Admin password generated on the VM: ~/jenkins/secrets/admin_password (dir mode 700)
# - Optional: ~/jenkins/k8s-connect.sh links Jenkins to minikube; k8s-disconnect.sh removes the link
set -euo pipefail

JDIR="$HOME/jenkins"
mkdir -p "$JDIR/kube" "$JDIR/casc" "$JDIR/secrets"
chmod 700 "$JDIR/secrets"
cd "$JDIR"

echo "==> [1/6] Pre-checks"
docker info >/dev/null || { echo "Docker not reachable (docker group active? try: newgrp docker)"; exit 1; }
DOCKER_GID=$(getent group docker | cut -d: -f3)
echo "docker GID = ${DOCKER_GID}"

echo "==> [2/6] Admin password (generated once, kept on the VM only)"
if [ ! -s "$JDIR/secrets/admin_password" ]; then
  tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 20 > "$JDIR/secrets/admin_password"
fi
chmod 644 "$JDIR/secrets/admin_password"   # dir is 700 (host-private); 644 lets the jenkins uid read the mounted secret
echo "stored in $JDIR/secrets/admin_password"

echo "==> [3/6] plugins.txt + Configuration as Code"
cat > "$JDIR/plugins.txt" <<'P'
configuration-as-code
workflow-aggregator
pipeline-stage-view
pipeline-graph-view
git
github
github-branch-source
credentials-binding
ssh-agent
docker-workflow
ansible
kubernetes-cli
junit
timestamper
ws-cleanup
build-timeout
matrix-auth
P

cat > "$JDIR/casc/jenkins.yaml" <<'Y'
jenkins:
  systemMessage: "DevOps Lab Jenkins - configured as code (~/jenkins/casc/jenkins.yaml)"
  numExecutors: 2
  mode: NORMAL
  securityRealm:
    local:
      allowsSignup: false
      users:
        - id: "admin"
          name: "Lab Admin"
          password: "${admin_password}"
  authorizationStrategy:
    loggedInUsersCanDoAnything:
      allowAnonymousRead: false
unclassified:
  location:
    url: "http://localhost:8080/"
Y

echo "==> [4/6] Dockerfile + docker-compose.yml + optional Kubernetes helpers"
cat > "$JDIR/Dockerfile" <<'DOCKERFILE'
# Versions checked 2026-12-11: Jenkins LTS 2.580.3 on JDK 25, Maven 3.10.3, kubectl v1.37.4, Ansible latest (pip)
FROM jenkins/jenkins:2.580.3-lts-jdk25
ARG MAVEN_VERSION=3.10.3
ARG KUBECTL_VERSION=v1.37.4
USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl gnupg python3-venv \
 && install -m 0755 -d /etc/apt/keyrings \
 && curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc \
 && chmod a+r /etc/apt/keyrings/docker.asc \
 && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian $(. /etc/os-release && echo "$VERSION_CODENAME") stable" > /etc/apt/sources.list.d/docker.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends docker-ce-cli docker-buildx-plugin \
 && MURL="https://repo.maven.apache.org/maven2/org/apache/maven/apache-maven/${MAVEN_VERSION}/apache-maven-${MAVEN_VERSION}-bin.tar.gz" \
 && curl -fsSLo /tmp/maven.tgz "$MURL" \
 && echo "$(curl -fsSL "${MURL}.sha512" | cut -d' ' -f1)  /tmp/maven.tgz" | sha512sum -c - \
 && tar -xzf /tmp/maven.tgz -C /opt && ln -s "/opt/apache-maven-${MAVEN_VERSION}" /opt/maven \
 && ln -s /opt/maven/bin/mvn /usr/local/bin/mvn && rm /tmp/maven.tgz \
 && python3 -m venv /opt/ansible && /opt/ansible/bin/pip install --no-cache-dir ansible \
 && ln -s /opt/ansible/bin/ansible* /usr/local/bin/ \
 && ARCH=$(dpkg --print-architecture) \
 && curl -fsSLo /usr/local/bin/kubectl "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${ARCH}/kubectl" \
 && chmod 0755 /usr/local/bin/kubectl \
 && rm -rf /var/lib/apt/lists/*
USER jenkins
COPY plugins.txt /usr/share/jenkins/ref/plugins.txt
RUN jenkins-plugin-cli --plugin-file /usr/share/jenkins/ref/plugins.txt
DOCKERFILE

cat > "$JDIR/docker-compose.yml" <<COMPOSE
services:
  jenkins:
    build: .
    image: lab-jenkins:lts
    container_name: jenkins
    restart: unless-stopped
    ports:
      - "8080:8080"
      - "50000:50000"
    group_add:
      - "${DOCKER_GID}"
    environment:
      JAVA_OPTS: "-Xmx1g -Djenkins.install.runSetupWizard=false"
      CASC_JENKINS_CONFIG: /casc/jenkins.yaml
      KUBECONFIG: /kube/config
    secrets:
      - admin_password
    mem_limit: 2g
    volumes:
      - jenkins_home:/var/jenkins_home
      - /var/run/docker.sock:/var/run/docker.sock
      - ./casc:/casc:ro
      - ./kube:/kube:ro
secrets:
  admin_password:
    file: ./secrets/admin_password
volumes:
  jenkins_home:
COMPOSE

cat > "$JDIR/k8s-connect.sh" <<'K'
#!/usr/bin/env bash
# Optional: let Jenkins talk to minikube (Jenkins -> Kubernetes demo)
set -euo pipefail
cd "$HOME/jenkins"
minikube status >/dev/null 2>&1 || minikube start
kubectl wait --for=condition=Ready node/minikube --timeout=180s
kubectl config view --flatten --minify --context=minikube > kube/config
chmod 644 kube/config
docker network connect minikube jenkins 2>/dev/null || true
if [ "$(docker inspect -f '{{.State.Running}}' jenkins)" = true ]; then docker exec jenkins kubectl get nodes; fi
echo "Jenkins connected to minikube. Undo with: ~/jenkins/k8s-disconnect.sh"
K
cat > "$JDIR/k8s-disconnect.sh" <<'K'
#!/usr/bin/env bash
# Remove the Jenkins <-> minikube link so Jenkins starts without minikube
docker network disconnect minikube jenkins 2>/dev/null || true
rm -f "$HOME/jenkins/kube/config"
echo "Jenkins disconnected from minikube."
K
chmod +x "$JDIR/k8s-connect.sh" "$JDIR/k8s-disconnect.sh"

echo "==> [5/6] Build (plugins download here) and start Jenkins"
docker compose up -d --build

echo "Waiting for Jenkins UI..."
for i in $(seq 1 72); do
  [ "$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8080/login)" = 200 ] && break
  sleep 5
done

PW=$(cat "$JDIR/secrets/admin_password")
echo
echo "==> [6/6] Verification"
docker ps --filter name=jenkins --format 'container: {{.Names}}  {{.Status}}  {{.Ports}}'
echo "--- UI HTTP:        $(curl -s -o /dev/null -w '%{http_code}' http://localhost:8080/login)"
echo "--- admin login:    $(curl -s -u "admin:$PW" http://localhost:8080/whoAmI/api/json | jq -r '.name + " authenticated=" + (.authenticated|tostring)')"
echo "--- jenkins core:   $(curl -s -u "admin:$PW" -I http://localhost:8080/api/json | grep -i '^x-jenkins:' | tr -d '\r')"
echo "--- plugins active: $(curl -s -u "admin:$PW" 'http://localhost:8080/pluginManager/api/json?depth=1' | jq '[.plugins[] | select(.active)] | length')"
for p in configuration-as-code workflow-aggregator git docker-workflow ansible kubernetes-cli; do
  v=$(curl -s -u "admin:$PW" 'http://localhost:8080/pluginManager/api/json?depth=1' | jq -r --arg p "$p" '.plugins[] | select(.shortName==$p) | .version')
  echo "      plugin $p: ${v:-MISSING}"
done
echo "--- docker from Jenkins:  $(docker exec jenkins docker version --format 'client {{.Client.Version}} / server {{.Server.Version}}')"
echo "--- kubectl (client):     $(docker exec jenkins kubectl version --client | head -1)"
echo "--- maven:   $(docker exec jenkins mvn -v | head -1)"
echo "--- ansible: $(docker exec jenkins ansible --version | head -1)"
echo "--- java:    $(docker exec jenkins java -version 2>&1 | head -1)"
echo "--- minikube: $(minikube status --format '{{.Host}}' 2>/dev/null || echo Stopped)  (not needed by Jenkins)"
echo
echo "==> Stopping Jenkins to free CPU/RAM"
docker compose stop
echo
echo "DONE. Jenkins is installed, configured and stopped."
echo "Login:  admin / password in ~/jenkins/secrets/admin_password  (cat it; don't share screenshots of it)"
echo "Start:  cd ~/jenkins && docker compose start    -> http://localhost:8080"
echo "Stop:   cd ~/jenkins && docker compose stop"
echo "Optional K8s demo: ~/jenkins/k8s-connect.sh   (undo: ~/jenkins/k8s-disconnect.sh)"
