# Terraform & Docker Infrastructure Validation

CIS4930 Option 4 deploys Nginx (`web`) and an Alpine test container
(`test-client`) onto one Terraform-managed bridge network. The test client
resolves `web` by container name and verifies the response contains the
expected content. This is a smoke test for a deployment's internal DNS,
networking and HTTP behavior.

Nginx serves the custom `index.html` through a read-only bind mount. Updating
the host file changes the served content during local development. The Docker
image also bundles the page so the build contains the application. Neither
container publishes a host port.

## GitHub Actions

A push to `main` starts the **CI/CD Pipeline Integration** workflow. The job
checks out this repository on a fresh GitHub-hosted Ubuntu runner and uses
the Docker daemon on that same runner. It builds the custom Nginx image,
uses Terraform to deploy both containers and the network, and runs the HTTP
smoke test. It then checks for infrastructure drift and destroys the
Terraform-managed resources. No external cloud account or secrets are needed.

Open the repository's **Actions** tab and select a run to see the deployment,
runtime test, and cleanup logs.

## Local deployment and testing

Use Terraform 1.5 or newer and a running Docker engine with Linux containers.
Run the commands from the repository root using a POSIX shell such as Git
Bash or Bash. If Terraform needs an explicit endpoint, set `DOCKER_HOST` to
the endpoint shown by `docker context inspect` for your active Docker context.
The container names `web` and `test-client` must be available on that engine.

```sh
terraform version
docker version
docker ps
docker build -t cis4930-validation-web:1 .
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
docker ps --filter network=cis4930-validation
docker network inspect cis4930-validation
docker exec test-client wget -qO- http://web
sh test.sh
echo "Test exit code: $?"
terraform plan
```

The second plan should report no changes. Save the verification output before
running cleanup.

```sh
terraform destroy
```
