# DevOps Foundations: Day 2 Lab Guide

**Covers:** Build Automation with Maven · Containerization with Docker

**Before you start**
- You have your own lab VM (Ubuntu 24.04) with Git, Java, Maven, Docker and VS Code installed.
- You cloned the course repository on Day 1. Every lab uses the `sample-apps` folder inside it.
- You will not write any application code. You build, package and run three small apps that are already written, and you change at most one line at a time to see what happens.
- Type each command exactly as shown. Replace anything in `<angle brackets>` with your own value, and leave out the brackets.
- `inventory-app` is the practice app used in every lab. It exists in three versions: Java (for Maven), Python and Node.js (for Docker). Pick Python or Node for the Docker labs, whichever is closer to your work. If you work with neither, pick Python.

## Get today's files

1. Open a terminal on the lab VM.
2. Go to the folder where you cloned the course repository on Day 1, for example:
   ```bash
   cd ~/devops
   ```
3. Download today's files:
   ```bash
   git pull
   ```
   The output lists new files under `sample-apps/` and `labs/`.
4. Check the sample apps are there:
   ```bash
   ls sample-apps
   ```
   You should see `README.md  java-app  node-app  python-app`.

> Every lab below starts from the repository folder (the one you used in step 2).

## Module 4: Build Automation with Maven

### Lab 4.1: Build and package the Java app

**Objective:**
Run the Maven lifecycle on a ready-made Java project and produce a versioned artifact (a JAR file) that you can run.

**Prerequisites for this exercise:**
- The "Get today's files" steps are done.

**Steps:**
1. Go to the Java app and look around:
   ```bash
   cd sample-apps/java-app
   ls
   ```
   You see `Dockerfile  pom.xml  src`. `pom.xml` describes the project; `src/` holds the code and the test.
2. Open `pom.xml` in VS Code (`code pom.xml`) and find three lines near the top: `groupId`, `artifactId` and `version`. These are the project's coordinates: who made it, what it is, which version. Close the file without changing it.
3. Check the tools:
   ```bash
   mvn -v
   ```
   The first line shows `Apache Maven 3.10.3`, and a later line shows `Java version: 25`.
4. Compile the code:
   ```bash
   mvn compile
   ```
   The first run downloads plugins, which takes a minute. It ends with `BUILD SUCCESS`, and a new `target/` folder appears.
5. Run the tests:
   ```bash
   mvn test
   ```
   You see `Tests run: 1, Failures: 0, Errors: 0, Skipped: 0` and `BUILD SUCCESS`. Notice that Maven compiled again first: running a phase runs every phase before it.
6. Package the app:
   ```bash
   mvn package
   ```
   Near the end you see `Building jar: .../target/inventory-app-1.0.0.jar`.
7. Find the artifact:
   ```bash
   ls target/*.jar
   ```
   The output is `target/inventory-app-1.0.0.jar`. The name carries the version from `pom.xml`.
8. Run it:
   ```bash
   java -jar target/inventory-app-1.0.0.jar
   ```
   The output is `inventory-app 1.0.0 is running`.

**Expected Result:**
`BUILD SUCCESS` with one passing test, a file called `target/inventory-app-1.0.0.jar`, and the line `inventory-app 1.0.0 is running` when you run it.

**Troubleshooting:**
- `mvn: command not found` → Close the terminal and open a new one, then run `mvn -v` again.
- `Could not transfer artifact` or `Connection timed out` on the first build → The VM cannot reach Maven Central. Tell the trainer; it is a network or proxy issue, not your project.
- `no main manifest attribute` when running the JAR → You ran a different file. Run exactly `java -jar target/inventory-app-1.0.0.jar`.

### Lab 4.2: Versions, dependencies and a failed build

**Objective:**
Change one line at a time and see how Maven reacts: a new version gives a new artifact name, a failing test stops the build, and a wrong dependency version cannot be downloaded.

**Prerequisites for this exercise:**
- Lab 4.1 is done. You are in `sample-apps/java-app`.

**Steps:**
1. See what the project depends on:
   ```bash
   mvn dependency:tree
   ```
   You see `org.junit.jupiter:junit-jupiter:jar:6.1.3:test` and, indented below it, the libraries JUnit brings in. These are transitive dependencies: Maven downloaded them for you.
2. Open `pom.xml` in VS Code and change `<version>1.0.0</version>` to `<version>1.1.0</version>`. This is the project's version, near the top, not the JUnit version. Save the file.
3. Rebuild from a clean start:
   ```bash
   mvn clean package
   ls target/*.jar
   ```
   The output is now `target/inventory-app-1.1.0.jar`. A new version means a new, separately named artifact.
4. Break the test on purpose. Open `src/test/java/com/example/AppTest.java` and change `"running"` to `"stopped"`. Save the file.
5. Rebuild:
   ```bash
   mvn clean package
   ```
   You see `Tests run: 1, Failures: 1` and `BUILD FAILURE`.
6. Check what was produced:
   ```bash
   ls target/*.jar
   ```
   The output is `No such file or directory`. A failing test means no artifact, so nothing broken can be shipped.
7. Change `"stopped"` back to `"running"` in `AppTest.java` and save.
8. Break a dependency on purpose. In `pom.xml`, change the JUnit version `<version>6.1.3</version>` to `<version>9.9.9</version>`. Save the file.
9. Rebuild:
   ```bash
   mvn clean package
   ```
   The build fails with `Could not resolve dependencies` and mentions `junit-jupiter` and `9.9.9`. That version does not exist in Maven Central.
10. Undo every change you made, using Git:
    ```bash
    git status
    git restore pom.xml src
    git status
    ```
    The first `git status` lists `pom.xml` (and `AppTest.java` if you missed step 7) as modified. After `git restore`, the second `git status` shows no modified files in `java-app`.
11. Confirm the build is healthy again:
    ```bash
    mvn clean package
    ```
    You see `BUILD SUCCESS` and `inventory-app-1.0.0.jar`.

**Expected Result:**
You saw a 1.1.0 JAR appear, a `BUILD FAILURE` with no JAR when the test failed, and a `Could not resolve dependencies` error for JUnit 9.9.9. The project is back to version 1.0.0 and builds successfully.

**Troubleshooting:**
- The JAR name did not change in step 3 → You changed the JUnit `<version>` instead of the project's. Use the one directly under `<artifactId>inventory-app</artifactId>`.
- `BUILD SUCCESS` in step 5 → The file was not saved, or you changed a different word. Check that the line reads `contains("stopped")`.
- The error is hard to read → Look for the first line that starts with `[ERROR]`. It names the cause; the lines after it are detail.

## Module 5: Containerization with Docker

> In the commands below, use the Python column if you picked Python and the Node column if you picked Node.
>
> | | Python | Node |
> |---|---|---|
> | Folder | `sample-apps/python-app` | `sample-apps/node-app` |
> | Image name | `inventory-python:1.0.0` | `inventory-node:1.0.0` |
> | Port inside the container | `5000` | `3000` |
>
> The steps show the Python values. Node learners replace them with the Node values.

### Lab 5.1: Run your first containers

**Objective:**
Run ready-made images, and practise the commands that list, inspect, enter, stop, start and remove containers.

**Prerequisites for this exercise:**
- None beyond the course prerequisites.

**Steps:**
1. Run the test image:
   ```bash
   docker run hello-world
   ```
   The output starts with `Hello from Docker!`. The container printed its message and stopped.
2. Start a web server in the background:
   ```bash
   docker run -d --name web -p 8080:80 nginx:alpine
   ```
   The output is a long container ID. `-d` runs it in the background; `-p 8080:80` connects port 8080 on the VM to port 80 inside the container.
3. Check it answers:
   ```bash
   curl -s localhost:8080 | head -4
   ```
   You see HTML containing `<title>Welcome to nginx!</title>`. If the VM has a browser, you can also open `http://localhost:8080`.
4. List running containers:
   ```bash
   docker ps
   ```
   You see one line with the name `web`, the image `nginx:alpine` and `0.0.0.0:8080->80/tcp`.
5. Read what the container has logged:
   ```bash
   docker logs web
   ```
   You see nginx start-up lines and a `GET /` line for your `curl` request.
6. Open a shell inside the container:
   ```bash
   docker exec -it web sh
   ```
   The prompt changes to `/ #`. Run `ls /usr/share/nginx/html` to see the web page files, then type `exit` to leave.
7. Stop and start it:
   ```bash
   docker stop web
   docker ps -a
   docker start web
   docker ps
   ```
   After `stop`, `docker ps -a` shows `web` with status `Exited`. After `start`, `docker ps` shows it `Up` again.
8. See every detail Docker knows about it:
   ```bash
   docker inspect web | head -20
   ```
   You see JSON with the container's ID, state and creation time.
9. Remove it:
   ```bash
   docker rm -f web
   docker ps -a
   ```
   `web` is no longer listed.

**Expected Result:**
You ran two images, reached nginx on port 8080, looked inside a running container, and removed it. `docker ps -a` no longer shows `web`.

**Troubleshooting:**
- `permission denied while trying to connect to the Docker daemon socket` → Your user is not in the `docker` group yet. Run `newgrp docker`, or log out and back in, then try again.
- `port is already allocated` in step 2 → Another container uses port 8080. Run `docker ps` to find it, then `docker rm -f <name>`.
- `Conflict. The container name "/web" is already in use` → A `web` container is left from an earlier try. Run `docker rm -f web` and repeat the step.

### Lab 5.2: Build an image of your app

**Objective:**
Build your own image from the app's Dockerfile, run it as a container, and see that the app runs even though its language is not installed on the VM.

**Prerequisites for this exercise:**
- Lab 5.1 is done.

**Steps:**
1. Go to your app's folder (Node: `sample-apps/node-app`):
   ```bash
   cd sample-apps/python-app
   ls
   ```
   You see `Dockerfile`, the app file (`app.py` or `server.js`) and its dependency list (`requirements.txt` or `package.json`).
2. Read the Dockerfile:
   ```bash
   cat Dockerfile
   ```
   Match each line to what it does:

   | Instruction | What it does |
   |---|---|
   | `FROM` | Starts from a base image that already has Python (or Node) installed |
   | `WORKDIR` | Sets the folder inside the image where the next steps run |
   | `COPY` | Copies files from this folder into the image |
   | `RUN` | Runs a command while the image is built, here to install the libraries |
   | `USER` | Runs the app as a normal user, not as root |
   | `EXPOSE` | Documents the port the app listens on |
   | `CMD` | The command that runs when a container starts |

3. Build the image (Node: `inventory-node:1.0.0`). The `.` at the end means "use this folder":
   ```bash
   docker build -t inventory-python:1.0.0 .
   ```
   You see one numbered step per Dockerfile instruction, ending with `naming to docker.io/library/inventory-python:1.0.0`.
4. Build it again without changing anything:
   ```bash
   docker build -t inventory-python:1.0.0 .
   ```
   It finishes in a second or two, and the steps show `CACHED`. Docker reuses layers that have not changed.
5. Find your image:
   ```bash
   docker images
   ```
   You see `inventory-python` with tag `1.0.0` and its size.
6. Run it (Node: `-p 3000:3000 inventory-node:1.0.0`):
   ```bash
   docker run -d --name inv -p 5000:5000 inventory-python:1.0.0
   ```
7. Call the app (Node: `localhost:3000`):
   ```bash
   curl localhost:5000
   ```
   The output is `{"app":"inventory-app","env":"dev","language":"python"}`. Node shows the same keys, in a different order, with `"language":"node"`.
8. Check whether the language is installed on the VM itself:
   ```bash
   node --version
   ```
   The output is `node: command not found`, yet your Node app runs. The runtime lives inside the image. Python learners can run the same check: the VM's Python is version 3.12, but the app runs on 3.15 from its image.
9. Remove the container, but keep the image for the next lab:
   ```bash
   docker rm -f inv
   ```

**Expected Result:**
An image `inventory-python:1.0.0` (or `inventory-node:1.0.0`) in `docker images`, and a JSON answer from the running app with `"env":"dev"`.

**Troubleshooting:**
- `failed to read dockerfile` or `no such file or directory` → You are in the wrong folder, or left out the `.` at the end. Run `ls` and check that `Dockerfile` is listed.
- `pull access denied` or a timeout on the `FROM` step → The base image could not be downloaded. Tell the trainer; the base images should already be on the VM.
- `curl: (7) Failed to connect` → The app is still starting. Wait three seconds and try again. If it still fails, run `docker logs inv` to see why it stopped.

### Lab 5.3: Ports, settings, stored data and networks

**Objective:**
Run one image with different settings, keep data after a container is gone, and let one container reach another by its name.

**Prerequisites for this exercise:**
- Lab 5.2 is done, so your image exists. Node learners: use `inventory-node:1.0.0` and replace the port `5000` after the colon with `3000`.

**Steps:**
1. Run the same image twice, as a "test" and a "prod" copy, on two different VM ports:
   ```bash
   docker run -d --name inv-test -e APP_ENV=test -p 5001:5000 inventory-python:1.0.0
   docker run -d --name inv-prod -e APP_ENV=prod -p 5002:5000 inventory-python:1.0.0
   ```
2. Call both:
   ```bash
   curl localhost:5001
   curl localhost:5002
   ```
   The first shows `"env":"test"`, the second `"env":"prod"`. Same image, different settings: this is how one tested image moves from test to production without being rebuilt.
3. Remove them:
   ```bash
   docker rm -f inv-test inv-prod
   ```
4. Write a file into a volume from a short-lived container:
   ```bash
   docker run --rm -v notes:/data alpine sh -c "echo hello > /data/note.txt"
   ```
   `--rm` deletes the container as soon as it finishes. `-v notes:/data` mounts a volume called `notes` at `/data`.
5. Read the file from a brand-new container:
   ```bash
   docker run --rm -v notes:/data alpine cat /data/note.txt
   ```
   The output is `hello`. The first container is gone, but the data stayed in the volume.
6. Create a network and run your app on it:
   ```bash
   docker network create app-net
   docker run -d --name inv --network app-net inventory-python:1.0.0
   ```
7. From another container on the same network, call your app by its name (Node: `http://inv:3000`):
   ```bash
   docker run --rm --network app-net alpine wget -qO- http://inv:5000
   ```
   The output is your app's JSON. Containers on the same network find each other by name, with no IP addresses.
8. Clean up:
   ```bash
   docker rm -f inv
   docker network rm app-net
   docker volume rm notes
   ```

**Expected Result:**
Two copies of one image answered with `test` and `prod`, the volume kept `hello` after its container was deleted, and the app answered another container at `http://inv:5000`.

**Troubleshooting:**
- Both `curl` calls show `"env":"dev"` → `-e APP_ENV=...` was missing or placed after the image name. Options must come before the image name.
- `wget: bad address 'inv'` → The app or the caller is not on `app-net`. Check that both `docker run` commands include `--network app-net`.
- `Connection refused` in step 7 → You used the VM port. Inside the network, use the app's own port: `5000` for Python, `3000` for Node.

### Lab 5.4 (demo, optional): A multi-stage Java image

**Objective:**
See a Dockerfile that builds the JAR inside a Maven container and ships only the Java runtime and the JAR. The trainer runs this as a demo; fast learners can repeat it.

**Prerequisites for this exercise:**
- Lab 4.2 is done, and `pom.xml` is back to version `1.0.0`.

**Steps:**
1. Go to the Java app and read its Dockerfile:
   ```bash
   cd sample-apps/java-app
   cat Dockerfile
   ```
   You see two `FROM` lines. The first stage uses a Maven image to build the JAR. The second starts from a Java runtime and copies only the JAR from the first stage.
2. Build and run it:
   ```bash
   docker build -t inventory-java:1.0.0 .
   docker run --rm inventory-java:1.0.0
   ```
   The output is `inventory-app 1.0.0 is running`. Maven ran inside Docker, so the build does not depend on what is installed on the machine.
3. Compare sizes:
   ```bash
   docker images
   ```
   `inventory-java` is much smaller than the `maven` image it was built with. The build tools never reach production.

**Expected Result:**
The image `inventory-java:1.0.0` runs and prints the status line, and it is smaller than the Maven build image.

**Troubleshooting:**
- `COPY failed: ... inventory-app-1.0.0.jar: not found` → `pom.xml` still says `1.1.0`. Run `git restore pom.xml` and build again.

## Wrap-up exercise: Trace one release (everyone, especially leads and managers)

**Objective:**
Answer the question every manager should be able to answer — "which exact version is running, and how do you know?" — using what you built today, then turn it into a one-line status update.

**Prerequisites for this exercise:**
- Labs 4.1 and 5.2 are done. Work in pairs; a developer and a manager or architect together is ideal.

**Steps:**
1. Which code? From the repository folder, run:
   ```bash
   git log -1 --oneline
   ```
   Write down the short commit ID at the start of the line.
2. Which build? Write down the artifact name from Lab 4.1: `inventory-app-1.0.0.jar`.
3. Which image? Run (Node: `inventory-node:1.0.0`):
   ```bash
   docker image inspect inventory-python:1.0.0 --format '{{.Id}} {{.Created}}'
   ```
   Write down the first 12 characters after `sha256:`, and the date.
4. Write a one-line status update for a business owner that names the version, the image and the commit. Example: "Release 1.0.0 is image `inventory-python:1.0.0` (ID `3f2a…`), built from commit `a1b2c3d`; it passed its tests."
5. Write two questions you would ask a vendor team who could not give you these three answers.

**Expected Result:**
A one-line status update that names one commit, one artifact and one image, and two questions for a vendor team.

**Troubleshooting:**
- `No such image` in step 3 → Run `docker images` and use the exact name and tag listed there.

## Clean up at the end of the day (optional)

```bash
docker rm -f web inv inv-test inv-prod 2>/dev/null
docker rmi inventory-python:1.0.0 inventory-node:1.0.0 inventory-java:1.0.0 2>/dev/null
cd <repository folder>/sample-apps/java-app && mvn -q clean
```

The base images (`python`, `node`, `nginx`, `alpine`) stay on the VM; later days use them.
