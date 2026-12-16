# DevOps Foundations: Day 3 Lab Guide

**Covers:** Container Orchestration with Kubernetes · Infrastructure as Code with Ansible

**Before you start**
- You have your own lab VM (Ubuntu 24.04) with Docker, minikube, kubectl and Ansible installed.
- You cloned the course repository on Day 1. Today's labs use two new folders in it: `sample-apps/kubernetes` and `sample-apps/ansible`.
- You will not write any code. You run ready-made files, read them, and change at most one value at a time to see what happens.
- Type each command exactly as shown. Replace anything in `<angle brackets>` with your own value, and leave out the brackets.
- The Kubernetes labs run the image you built on Day 2, `inventory-python:1.0.0`. Everyone uses the Python image today, even if you picked Node yesterday.
- minikube is a one-node Kubernetes cluster that runs inside Docker on your VM. It is stopped between sessions to save memory, so you start it at the beginning of Lab 6.1.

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
   The output lists new files under `sample-apps/kubernetes/`, `sample-apps/ansible/` and `labs/`.
4. Check the new folders are there:
   ```bash
   ls sample-apps
   ```
   You see `README.md  ansible  java-app  kubernetes  node-app  python-app`.
5. Check that your Day 2 image is still on the VM:
   ```bash
   docker images inventory-python
   ```
   You see one line with `inventory-python` and tag `1.0.0`. If the list is empty (for example, you removed it in yesterday's clean-up), rebuild it now:
   ```bash
   cd sample-apps/python-app
   docker build -t inventory-python:1.0.0 .
   cd ../..
   ```

> Every lab below starts from the repository folder (the one you used in step 2).

## Module 6: Container Orchestration with Kubernetes

### Lab 6.1: Your first cluster and Deployment

**Objective:**
Start a Kubernetes cluster, run a web server as a Deployment, scale it to three copies, and watch Kubernetes replace a copy you delete.

**Prerequisites for this exercise:**
- The "Get today's files" steps are done.

**Steps:**
1. Start the cluster:
   ```bash
   minikube start
   ```
   It takes about a minute. The last line is `Done! kubectl is now configured to use "minikube" cluster and "default" namespace by default`.
2. List the cluster's nodes:
   ```bash
   kubectl get nodes
   ```
   You see one node called `minikube` with status `Ready`. In minikube, one node is both the control plane and the worker. If it says `NotReady`, wait ten seconds and run the command again.
3. Ask for a Deployment that runs the nginx web server:
   ```bash
   kubectl create deployment web --image=nginx:alpine
   ```
   The output is `deployment.apps/web created`. You said what you want; Kubernetes works out how.
4. See the three levels Kubernetes created:
   ```bash
   kubectl get deployments,replicasets,pods
   ```
   You see `deployment.apps/web`, a `replicaset.apps/web-<id>` and one `pod/web-<id>-<id>`. The Deployment owns the ReplicaSet, and the ReplicaSet owns the Pod. If the Pod shows `ContainerCreating`, wait a few seconds and run the command again until it shows `Running`.
5. Change the desired number of copies from one to three:
   ```bash
   kubectl scale deployment web --replicas=3
   ```
   The output is `deployment.apps/web scaled`.
6. List the Pods:
   ```bash
   kubectl get pods
   ```
   You see three `web-...` Pods, all `Running`. Two of them are only a few seconds old.
7. Copy the name of any one Pod from the list, then delete that Pod:
   ```bash
   kubectl delete pod <pod-name>
   ```
   The output is `pod "<pod-name>" deleted`.
8. List the Pods again:
   ```bash
   kubectl get pods
   ```
   There are still three Pods. The one you deleted is gone, and a new one with a different name and an age of a few seconds has taken its place. The ReplicaSet saw two instead of three and created a new Pod.
9. To watch this happen live, run:
   ```bash
   kubectl get pods -w
   ```
   Open a second terminal, delete another Pod there with `kubectl delete pod <pod-name>`, and watch the first terminal: one Pod goes to `Terminating` and a new Pod goes through `Pending`, `ContainerCreating` and `Running`. Press `Ctrl+C` in the first terminal to stop watching.

**Expected Result:**
Node `minikube` is `Ready`; Deployment `web` runs three `Running` Pods; every Pod you delete is replaced automatically by a Pod with a new name. Leave `web` running: Lab 6.3 uses it.

**Troubleshooting:**
- `minikube start` fails with `permission denied ... docker.sock` → Your user is not in the `docker` group in this terminal. Run `newgrp docker`, then `minikube start` again.
- `kubectl get nodes` says `The connection to the server ... was refused` → The cluster is not running. Run `minikube start` and wait for `Done!`.
- The Pod stays in `ErrImagePull` or `ImagePullBackOff` → The cluster cannot download `nginx:alpine` from Docker Hub. Copy it in from the VM, where it was downloaded on Day 2: `minikube image load nginx:alpine`. Then delete the stuck Pod; its replacement starts.

### Lab 6.2: Run inventory-app with a manifest and a Service

**Objective:**
Run three copies of your Day 2 image from a manifest file, reach them through one stable address (a Service), and see requests spread across the copies.

**Prerequisites for this exercise:**
- Lab 6.1 is done, and the cluster is running.
- The image `inventory-python:1.0.0` is on the VM (step 5 of "Get today's files").

**Steps:**
1. Copy your image from the VM's Docker into the cluster:
   ```bash
   minikube image load inventory-python:1.0.0
   ```
   It finishes after a few seconds with no output. The cluster has its own image store, so this replaces pushing to a registry for the lab.
2. Check the cluster has it:
   ```bash
   minikube image ls | grep inventory
   ```
   The output is `docker.io/library/inventory-python:1.0.0`.
3. Read the manifest:
   ```bash
   cat sample-apps/kubernetes/inventory.yaml
   ```
   It holds two objects, separated by `---`. Find these lines:

   | Line | What it says |
   |---|---|
   | `kind: Deployment` | Keep copies of a Pod running |
   | `replicas: 3` | The desired state: three copies |
   | `labels:` / `app: inventory` | A tag put on every Pod |
   | `image: inventory-python:1.0.0` | Your Day 2 image |
   | `value: dev` | The `APP_ENV` setting passed to the app |
   | `kind: Service` | One stable address in front of the Pods |
   | `selector:` / `app: inventory` | The Service sends traffic to every Pod with this label |
   | `type: NodePort` | Opens a port on the node so you can reach it from the VM |

4. Apply the manifest:
   ```bash
   kubectl apply -f sample-apps/kubernetes/inventory.yaml
   ```
   The output is `deployment.apps/inventory created` and `service/inventory created`.
5. Wait until all three copies are ready:
   ```bash
   kubectl rollout status deployment/inventory
   ```
   The last line is `deployment "inventory" successfully rolled out`.
6. List the Pods and Services:
   ```bash
   kubectl get pods,svc
   ```
   You see three `inventory-...` Pods `Running` (plus the three `web` Pods from Lab 6.1), and `service/inventory` of type `NodePort` with a port like `80:3xxxx/TCP`.
7. Get the address of the Service and keep it in a variable:
   ```bash
   URL=$(minikube service inventory --url)
   echo $URL
   ```
   The output looks like `http://192.168.49.2:32490`. The last number is the node port, so yours may differ.
8. Call the app:
   ```bash
   curl $URL
   ```
   The output is `{"app":"inventory-app","env":"dev","language":"python"}`. Same image and same answer as on Day 2, now running as three copies.
9. Wait ten seconds so the Service knows about all three Pods, then send ten requests:
   ```bash
   for i in $(seq 1 10); do curl -s $URL; echo; done
   ```
   You see the same JSON line ten times.
10. See which Pod answered each request:
    ```bash
    kubectl logs -l app=inventory --prefix | grep GET
    ```
    Each line starts with `[pod/inventory-<id>/app]`, the name of the Pod that answered. You see two or three different Pod names. The Service picks a Pod at random for each new connection, so the split is uneven, not a strict rotation.

**Expected Result:**
Three `inventory` Pods behind `service/inventory`; `curl $URL` returns `"env":"dev"`; the logs show requests answered by more than one Pod. Leave everything running for Lab 6.3.

**Troubleshooting:**
- Pods show `ErrImageNeverPull` → The image is not in the cluster. The manifest says `imagePullPolicy: Never`, so Kubernetes will not download it. Run step 1 again, then `kubectl delete pods -l app=inventory`; the replacements start.
- `curl: (3) URL rejected: No host part in the URL` or `curl` prints a help message → `$URL` is empty, usually because you opened a new terminal. Run step 7 again.
- Only one Pod name appears in step 10 → The requests went out before the Service knew all the Pods, or chance sent them all to one Pod. Run the loop in step 9 again, then repeat step 10.

### Lab 6.3: Labels, a rolling update and namespaces

**Objective:**
Select objects by label, change the app's configuration with a rolling update and undo it, see Kubernetes' own components as Pods, and deploy a second copy of the app into its own namespace.

**Prerequisites for this exercise:**
- Lab 6.2 is done: `inventory` is running, and `$URL` is set in this terminal (if not, run `URL=$(minikube service inventory --url)`).

**Steps:**
1. Show the labels on every Pod:
   ```bash
   kubectl get pods --show-labels
   ```
   The `LABELS` column shows `app=inventory,...` for the inventory Pods and `app=web,...` for the nginx Pods.
2. Select only the inventory Pods by label:
   ```bash
   kubectl get pods -l app=inventory
   ```
   You see only the three `inventory-...` Pods.
3. See how the Service uses the same label:
   ```bash
   kubectl describe service inventory | grep -E "Selector|Endpoints"
   ```
   `Selector: app=inventory`, and `Endpoints:` lists three addresses ending in `:5000`, one per Pod. The Service finds its Pods by label, not by name.
4. Change the app's setting from `dev` to `test`:
   ```bash
   kubectl set env deployment/inventory APP_ENV=test
   ```
   The output is `deployment.apps/inventory env updated`. This changes the Pod template, so Kubernetes rolls out new Pods, exactly as it would for a new image version.
5. Watch the rolling update:
   ```bash
   kubectl rollout status deployment/inventory
   ```
   You see lines like `1 out of 3 new replicas have been updated...`, then `2 out of 3`, then `successfully rolled out`. New Pods start before old ones stop, so the app keeps answering throughout.
6. List the inventory Pods:
   ```bash
   kubectl get pods -l app=inventory
   ```
   You see three new Pods with a different name in the middle (a new ReplicaSet). If you are quick, you also see the old ones `Terminating`.
7. Call the app:
   ```bash
   curl $URL
   ```
   The output now shows `"env":"test"`.
8. See the version history:
   ```bash
   kubectl rollout history deployment/inventory
   ```
   You see revisions `1` and `2`.
9. Roll back to the previous version:
   ```bash
   kubectl rollout undo deployment/inventory
   kubectl rollout status deployment/inventory
   ```
   The first command prints `deployment.apps/inventory rolled back`; the second ends with `successfully rolled out`.
10. Call the app again:
    ```bash
    curl $URL
    ```
    The output shows `"env":"dev"` again. A rollback is one command.
11. List the namespaces:
    ```bash
    kubectl get namespaces
    ```
    You see `default`, `kube-node-lease`, `kube-public` and `kube-system`. Everything you created so far is in `default`.
12. Look at Kubernetes' own components:
    ```bash
    kubectl get pods -n kube-system
    ```
    You see Pods such as `etcd-minikube`, `kube-apiserver-minikube`, `kube-scheduler-minikube`, `kube-controller-manager-minikube`, `kube-proxy-...` and `coredns-...`: the control plane from the slides, running as Pods.
13. Create a namespace for a second team:
    ```bash
    kubectl create namespace team-a
    ```
    The output is `namespace/team-a created`.
14. Deploy the same manifest into it:
    ```bash
    kubectl apply -f sample-apps/kubernetes/inventory.yaml -n team-a
    ```
    You see `deployment.apps/inventory created` and `service/inventory created`. The names are the same as in `default`, and there is no clash.
15. Compare the two namespaces:
    ```bash
    kubectl get deployments --all-namespaces
    ```
    You see `inventory` twice, once in `default` and once in `team-a`, plus `web` in `default` and `coredns` in `kube-system`.
16. Clean up everything from Module 6:
    ```bash
    kubectl delete namespace team-a
    kubectl delete -f sample-apps/kubernetes/inventory.yaml
    kubectl delete deployment web
    ```
    Deleting a namespace deletes everything in it. The last two commands remove the objects in `default`.
17. Check that only the built-in Service is left:
    ```bash
    kubectl get deployments,svc
    ```
    You see only `service/kubernetes`.
18. Stop the cluster to free memory for the Ansible labs:
    ```bash
    minikube stop
    ```
    The output ends with `1 node stopped.`

**Expected Result:**
You selected Pods by label, rolled out `"env":"test"` with no downtime and rolled back to `"env":"dev"` with one command, saw the control plane running as Pods in `kube-system`, and ran a second `inventory` in namespace `team-a`. Everything is deleted and minikube is stopped.

**Troubleshooting:**
- `curl $URL` still shows `"env":"dev"` after step 5 → You called it before the rollout finished, and an old Pod answered. Wait for `successfully rolled out` and try again.
- `Error from server (AlreadyExists): namespaces "team-a" already exists` → It is left from an earlier try. Continue with step 14.
- `kubectl delete namespace team-a` seems to hang → Deleting a namespace waits for all its Pods to stop, which can take up to 30 seconds. Wait for it to finish.

## Module 7: Infrastructure as Code with Ansible

> Ansible manages your own VM in these labs: the inventory lists one host, `localhost`, with `ansible_connection=local`, so no SSH keys are needed. On real servers, the only difference is the list of hosts in the inventory.
>
> The playbook writes its files to a folder called `inventory-app` in your home folder, outside the repository.

### Lab 7.1: Inventory and ad-hoc commands

**Objective:**
Read an inventory, then run single Ansible modules against the hosts in it: check the connection, read facts about the machine, and run a command.

**Prerequisites for this exercise:**
- The "Get today's files" steps are done. minikube does not need to be running.

**Steps:**
1. Go to the Ansible folder and list its files:
   ```bash
   cd sample-apps/ansible
   ls
   ```
   You see `app.conf.j2  inventory.ini  roles  site-role.yml  site.yml`.
2. Check the Ansible version:
   ```bash
   ansible --version
   ```
   The first line is `ansible [core 2.21.x]`. Ansible is installed only here, on the control node; managed hosts need no agent.
3. Read the inventory:
   ```bash
   cat inventory.ini
   ```
   You see a group `[local]` with one host, `localhost`, and two settings: `ansible_connection=local` (run directly, without SSH) and `ansible_python_interpreter=/usr/bin/python3` (the Python that runs the modules).
4. Check that Ansible can reach every host and run Python on it:
   ```bash
   ansible -i inventory.ini all -m ping
   ```
   The output is `localhost | SUCCESS` with `"changed": false` and `"ping": "pong"`. `all` is a group every inventory has.
5. Read facts about the machine's operating system:
   ```bash
   ansible -i inventory.ini all -m setup -a "filter=ansible_dist*"
   ```
   You see `"ansible_distribution": "Ubuntu"` and `"ansible_distribution_version": "24.04"`. Ansible gathers these facts at the start of every playbook, and templates can use them.
6. Run a command on every host:
   ```bash
   ansible -i inventory.ini all -m command -a "uptime"
   ```
   The output starts with `localhost | CHANGED | rc=0 >>`, followed by the VM's uptime. Ansible reports `CHANGED` because the `command` module cannot know whether a command changed anything. Modules built for a task, such as `file` and `template`, can know, as Lab 7.2 shows.
7. Run the same check against the group by name instead of `all`:
   ```bash
   ansible -i inventory.ini local -m ping
   ```
   The result is the same `pong`. On real servers you would target a group such as `web` or `db`.

**Expected Result:**
`"ping": "pong"` from `localhost`, facts showing Ubuntu 24.04, and the VM's uptime returned through Ansible.

**Troubleshooting:**
- `[WARNING]: Unable to parse .../inventory.ini as an inventory source` and `provided hosts list is empty` → You are not in `sample-apps/ansible`. Run `pwd`, then `cd` into that folder.
- `ansible: command not found` → Close the terminal, open a new one and try again. If it still fails, tell the trainer.
- The facts list is empty → Check the quotes: the filter must be exactly `-a "filter=ansible_dist*"`.

### Lab 7.2: Playbook, handler and idempotency

**Objective:**
Run a playbook three times and read the `PLAY RECAP` line each time: the first run makes changes, the second run finds nothing to do, and the third run changes only what you changed and restarts the app once.

**Prerequisites for this exercise:**
- Lab 7.1 is done. You are in `sample-apps/ansible`.

**Steps:**
1. Read the playbook:
   ```bash
   cat site.yml
   ```
   Find these parts:

   | Part | What it does |
   |---|---|
   | `hosts: local` | Run on the hosts in the `[local]` group |
   | `vars:` | Values used below: `app_name`, `app_env: dev`, `app_port`, `app_dir` |
   | `tasks:` | Three tasks that run in order: create a folder, write a README, write the app config from a template |
   | `notify: Restart inventory` | If the config task changes the file, run the handler |
   | `handlers:` | `Restart inventory` runs only when notified, once, at the end |

   On a real server the handler would restart a service. Here it writes a line to `restarts.log`, so you can see when it runs.
2. Read the template:
   ```bash
   cat app.conf.j2
   ```
   You see placeholders in double curly braces, such as `{{ app_env }}` (a variable from the playbook) and `{{ ansible_facts['hostname'] }}` (a fact from the host).
3. Run the playbook for the first time:
   ```bash
   ansible-playbook -i inventory.ini site.yml
   ```
   After `Gathering Facts` (`ok`), each of the three tasks prints `changed: [localhost]`, and you see `RUNNING HANDLER [Restart inventory]`. The last line is the recap: `localhost : ok=5 changed=4 ... failed=0`.
4. Look at the result:
   ```bash
   ls ~/inventory-app
   cat ~/inventory-app/app.conf
   cat ~/inventory-app/restarts.log
   ```
   You see `README.txt  app.conf  restarts.log`. `app.conf` shows `environment = dev`, your VM's host name and `os = Ubuntu 24.04`: the template, filled in. `restarts.log` has one line.
5. Run the same playbook again, unchanged:
   ```bash
   ansible-playbook -i inventory.ini site.yml
   ```
   Every task prints `ok`, the handler does not run, and the recap is `ok=4 changed=0`. The server already matches the playbook, so Ansible does nothing. This is idempotency.
6. Change one variable. Open `site.yml` in VS Code (`code site.yml`), change `app_env: dev` to `app_env: test` and save the file.
7. Run the playbook a third time:
   ```bash
   ansible-playbook -i inventory.ini site.yml
   ```
   Only `Write the app config` prints `changed`, and the handler runs. The recap is `ok=5 changed=2` (the config and the handler).
8. Check what changed:
   ```bash
   cat ~/inventory-app/app.conf
   cat ~/inventory-app/restarts.log
   ```
   `app.conf` now shows `environment = test`, and `restarts.log` has a second line. The app was "restarted" because, and only because, its configuration changed.
9. Undo your change to the playbook:
   ```bash
   git restore site.yml
   ```
   `git status .` now shows no modified files in `sample-apps/ansible`.

**Expected Result:**
Three recaps: `changed=4` with the handler on the first run, `changed=0` on the second, and `changed=2` with the handler once after you changed one variable. `~/inventory-app/app.conf` shows the values from the playbook, and `site.yml` is back to `app_env: dev`.

**Troubleshooting:**
- `[ERROR]: the playbook: site.yml could not be found` → You are not in `sample-apps/ansible`. `cd` into it and run the playbook again.
- `[ERROR]: YAML parsing failed` after step 6 → An indent or a space changed while editing. The line must read `    app_env: test`, with four spaces before it and one after the colon. Or run `git restore site.yml` and edit again.
- The second run shows `changed=1` or more → Someone edited a file in `~/inventory-app` between runs, or the playbook changed. Run it once more; the next run shows `changed=0`.

### Lab 7.3 (demo, optional): Variables, templates and a role

**Objective:**
Override a variable from the command line to render the same template for another environment, then run the same setup packaged as a reusable role. The trainer runs this as a demo; fast learners can repeat it.

**Prerequisites for this exercise:**
- Lab 7.2 is done, `site.yml` is back to `app_env: dev`, and you are in `sample-apps/ansible`.

**Steps:**
1. Run the playbook for production, without editing any file:
   ```bash
   ansible-playbook -i inventory.ini site.yml -e app_env=prod
   ```
   `Write the app config` prints `changed` and the handler runs. A value given with `-e` wins over every other source, including `vars:` in the playbook.
2. Check the rendered file:
   ```bash
   grep environment ~/inventory-app/app.conf
   ```
   The output is `environment = prod`. Same template, different variable: the same idea as the same image with a different `APP_ENV` on Day 2.
3. Run it again without `-e`:
   ```bash
   ansible-playbook -i inventory.ini site.yml
   ```
   The config changes back to `environment = dev` (recap `changed=2`). The playbook in Git is the source of truth, and each run brings the server back to it.
4. Look at the role's folders:
   ```bash
   find roles -type f
   ```
   You see `roles/inventory_app/` with `tasks/main.yml`, `handlers/main.yml`, `templates/app.conf.j2` and `defaults/main.yml`. These are the same tasks, handler, template and variables as in `site.yml`, each in its standard place.
5. Read the playbook that uses the role:
   ```bash
   cat site-role.yml
   ```
   Apart from two comment lines, it holds only a name, the host group and `roles: - inventory_app`. Any team can reuse the role this way.
6. Run it:
   ```bash
   ansible-playbook -i inventory.ini site-role.yml
   ```
   Task names start with `inventory_app :`, every task prints `ok`, and the recap is `changed=0`. The role produces exactly the same result as `site.yml`, so there is nothing to change.

**Expected Result:**
`environment = prod` after the `-e` run, `environment = dev` again after the plain run, and `changed=0` from the role-based playbook.

**Troubleshooting:**
- `[ERROR]: The role 'inventory_app' was not found` → You are not in `sample-apps/ansible`, which contains the `roles` folder. `cd` into it and run step 6 again.
- Step 6 shows `changed=2` → The last run before it used `-e app_env=prod`. Run step 3 first, then step 6.

## Wrap-up exercise: Evidence for the questions you will ask a vendor (everyone, especially leads and managers)

**Objective:**
Turn today's labs into evidence: for each question from the "Lead's lens" slides, name the command that answers it and the result that proves it, then write a one-line status update.

**Prerequisites for this exercise:**
- Labs 6.2, 6.3 and 7.2 are done. Work in pairs; a developer and a manager or architect together is ideal. No commands are needed; use your notes and the outputs above.

**Steps:**
1. "How many copies run, and what happens when one fails?" Write down the line in `sample-apps/kubernetes/inventory.yaml` that sets the number of copies, and what you saw in Lab 6.1 step 8.
2. "How do you roll back a bad release, and how long does it take?" Write down the command from Lab 6.3 step 9 and roughly how long the rollback took.
3. "Are your servers configured from code, and is there drift?" Write down the `PLAY RECAP` line from the second run in Lab 7.2 (step 5), and explain in one sentence what `changed=0` means.
4. Write a one-line status update for a business owner. Example: "inventory-app runs as three copies from a reviewed manifest; a failed copy is replaced in seconds; rollback is one command; the app servers match the playbook (last run: no changes)."
5. Write one question you would ask a vendor team whose answer to step 3 was "we configure the servers by hand."

**Expected Result:**
Three answers, each backed by a command and its output, a one-line status update, and one follow-up question for a vendor team.

**Troubleshooting:**
- No common pitfalls noted for this exercise.

## Clean up at the end of the day (optional)

```bash
minikube stop
rm -rf ~/inventory-app
cd <repository folder> && git status
```

`git status` should show no modified files. Keep the images `inventory-python:1.0.0` and `nginx:alpine` on the VM; the minikube cluster also keeps its copy of your image.
