## Spring Cloud Issue #2148 reproduction

This repository reproduces an issue where Spring Cloud isn't able to reload Kubernetes config map when changed.

Issue report: https://github.com/spring-cloud/spring-cloud-kubernetes/issues/2148

### Prerequisites

- java 17
- minikube
- minikube driver (https://minikube.sigs.k8s.io/docs/drivers/)
- Rancher Desktop (in alternative)

### Quick start

Run the script (it will compile the application and prepare the environment). There are ps1 files in alternative.

```bash
./reproduction/repro-start.sh
```
change the config map and check the logs.

**Actual result**: Request fails
```bash
ConfigReloadUtil : The current number of PropertySources does not match the ones loaded from Kubernetes - No reload will take place
```
**Expected result**: Updated config map is loaded

### Cleanup

Run the cleanup script:

```bash
./reproduction/repro-stop.sh
```