# AWS Cloud Resume

A personal serverless AWS project based on [The Cloud Resume Challenge](https://cloudresumechallenge.dev).

I built this project to get more practical experience with cloud infrastructure, Terraform, GitHub Actions, Docker, and CI/CD. The main focus is not the website itself, but how the different services and tools work together to deploy and manage it.

[Live Site](https://d3jvtms69toigm.cloudfront.net)

## Architecture

![Architecture Diagram](Cloud%20Resume%20Architecture.drawio.png)

Technologies used:

- **Frontend:** S3, CloudFront, HTML, CSS, JavaScript
- **Backend:** AWS Lambda (Python), API Gateway
- **Database:** DynamoDB
- **IaC:** Terraform with S3 remote state and state locking
- **CI/CD:** GitHub Actions
- **Testing and security:** pytest, TFLint, Trivy
- **Monitoring:** CloudWatch dashboards and alarms, SNS email notifications
- **Containers:** Docker, Buildx, QEMU, Docker Hub, GitHub Container Registry (GHCR)

## Design Decisions

- **No long-lived AWS keys in GitHub:** GitHub Actions uses OIDC to assume AWS roles instead of storing static AWS access keys.
- **Private website storage:** The S3 website bucket is private and CloudFront accesses it using Origin Access Control (OAC).
- **Separate deployments:** Infrastructure, frontend, and backend have separate GitHub Actions workflows. A change in one area does not need to deploy the others.
- **Infrastructure as Code:** Terraform manages the AWS resources using modules and remote state with locking. Pull requests can show a Terraform plan before changes are applied to infrastructure.
- **Backend testing:** The backend workflow runs Python unit tests with pytest and mocked DynamoDB calls. A failed test blocks the deployment. Test and coverage reports are saved as workflow artifacts.
- **Lambda versions and rollback:** The backend workflow publishes a new Lambda version and updates the `live` alias. API Gateway calls the alias instead of `$LATEST`. If needed, I can manually point the alias back to a previous working version.
- **Monitoring and notifications:** CloudWatch provides a dashboard and alarms for Lambda errors, Lambda throttles, and API Gateway 5xx errors. SNS sends email notifications when the alarms trigger.
- **CI/CD security:** Workflows use limited job permissions, SHA-pinned GitHub Actions, linting, and security scanning where applicable.
- **Focus on infrastructure:** I used AI assistance for the website and Python application code so I could focus more on infrastructure, automation, and learning how the deployment works.

## Docker

If you want to run the static web page locally as a lightweight Docker container without deploying to AWS:

Run interactively (stops and removes the container on exit):

```bash
docker container run --rm -it -p 8080:80 iivanovbg/cloud-resume
```

Or run detached in the background:

```bash
docker container run -d -p 8080:80 iivanovbg/cloud-resume
```

The Docker image serves the static website without the visitor-counter script, so it can run locally without calling the AWS backend.

## Lessons Learned

- **Learning by building:** This project helped me gain practical experience with Terraform, GitHub Actions, Git, and Docker. I understood more by working on a real project than only reading about these tools.
- **How services work together:** I learned how different AWS services and tools connect with each other, and how GitHub Actions can automate infrastructure and application deployments.
- **Shift-left security:** I learned why it is better to run linting and security scans early in the process. Finding issues before deployment makes them easier to fix and reduces the risk of deploying something insecure.
- **CI/CD and deployment control:** I started practicing CI/CD concepts such as testing before deployment, using dependent jobs, stopping a deployment when a check fails, and keeping previous Lambda versions for rollback.
- **Separate workflows:** I moved to separate infrastructure, frontend, and backend deployments. This helps limit the impact of a change and avoids redeploying parts of the project that were not modified.
- **Docker practice:** I gained hands-on experience building multi-stage Dockerfiles, separating test and build tools from the final image, running containers as a non-root user, and performing container testing and vulnerability scanning.
- **Multi-platform container builds:** I learned how Buildx and QEMU can build images for both `linux/amd64` and `linux/arm64`, and how to publish them to Docker Hub and GHCR.
- **GitHub Actions security:** I learned why pinning actions to immutable commit SHAs is useful and how limiting permissions at job level can reduce the possible impact if something goes wrong.
- **Testing and recovery:** I added Python unit tests with mocked AWS calls, test reports, Lambda versions, and a `live` alias. This helped me understand the difference between successfully deploying code and knowing that the application works, and why having a rollback option matters.
- **Monitoring:** I learned how CloudWatch metrics, alarms, and SNS notifications work together. A dashboard is useful for checking what happened, while alarms can notify me when something needs attention.
- **Still learning:** There is more I can add, like smoke tests and automated rollback, but I also learned that not every tool or feature is needed for a small project. I want to understand what I have built before adding more complexity.
