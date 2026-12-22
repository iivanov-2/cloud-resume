# AWS Cloud Resume

A production-grade, serverless implementation of [The Cloud Resume Challenge](https://cloudresumechallenge.dev).

This project demonstrates how to build, secure, and automate a static website using modern cloud infrastructure and DevOps best practices.

[Live Site](https://d3jvtms69toigm.cloudfront.net)

## Architecture

![Architecture Diagram](Cloud%20Resume%20Architecture.drawio.png)

Technologies used:

- **Frontend:** S3, CloudFront
- **Backend:** Lambda, API Gateway
- **Database:** DynamoDB
- **IaC:** Terraform
- **CI/CD:** GitHub Actions

## Design Decisions

- **Zero Long-Lived Credentials**: GitHub Actions authenticates securely to AWS via OIDC (OpenID Connect), eliminating the need to store static AWS secret keys.
- **Hardened Security**: The S3 bucket is completely private. Public access is routed strictly through CloudFront using Origin Access Control (OAC).
- **Decoupled Automation**: Built with three independent CI/CD pipelines separating frontend, backend, and infrastructure workflows so each domain handles its own lifecycle.
- **Focus on Infrastructure**: To maximize time spent on DevOps, cloud architecture, and automation, frontend assets (HTML/CSS/JS) were generated using AI assistance.

## Why this exists

Beyond serving as a learning exercise, this repository acts as a production-ready blueprint.
It provides a working starting point to deploy any static website, landing page, or documentation site "the right way"—without having to solve the underlying Infrastructure as Code and CI/CD pipeline architecture from scratch.

## Docker

If you want to run the static web page locally as a lightweight, hardened Docker container without deploying to AWS:

```bash
# Run interactively (stops and removes container on exit)
docker container run --rm -it -p 8080:80 iivanovbg/cloud-resume
```

or

```bash
# Run detached in the background
docker container run -d -p 8080:80 iivanovbg/cloud-resume
```

## Lessons Learned

- **Decoupled Cloud Workflows**: Shifted from monolithic deployments to separating frontend, backend, and infrastructure states, ensuring changes in one domain don't risk the others.
- **Multi-Stage Docker Optimization**: Learned how to structure Dockerfiles to strictly isolate build tools and testing utilities (vim, curl) from the final production image, keeping the artifact lean and secure.
- **Container Security Hardening**: Gained practical experience dropping root privileges by configuring proper directory ownership (chown) and running the production container as a non-root user (USER 33).
- **Static Asset Isolation**: By intentionally omitting dynamic backend scripts (script.js) from the containerized build, the Docker image serves as a purely static, offline-capable resume, avoiding client-side CORS errors when run locally.
- **Multi-Platform CI/CD Builds**: Mastered cross-architecture builds using GitHub Actions, Buildx, and QEMU emulation to simultaneously publish linux/amd64 and linux/arm64 manifests, preventing architecture mismatch errors across different host environments.
- **Multi-Registry Distribution Strategy**: Simultaneously publishing immutable manifests to both Docker Hub and GitHub Container Registry (GHCR), ensuring high availability and redundancy
- **Shift-Left Security & Supply Chain Hardening**: Integrating static analysis and vulnerability scanning (`Trivy`) directly into CI/CD prevents credential leaks, template injection, and compromised dependencies before code ever reaches production.
- **Immutable CI/CD Governance**: Importance of pinning GitHub Actions to immutable commit SHAs rather than mutable version tags, protecting the build pipeline from upstream supply chain hijacking.
- **Staged Pipeline Architecture**: Structured the workflow into dependent jobs so the final production image only builds if tests and scans pass.
- **Build Cache Optimization**: Configured `cache-from` and `cache-to` with `type=gha,mode=max` to cache intermediate build stages, speeding up subsequent pipeline runs.
- **Concurrency Control**: Used concurrency groups `(frontend-docker-build)` to prevent multiple workflow runs from stepping on each other during rapid pushes.
- **Least Privilege Permissions**: Scoped job permissions explicitly (like `packages: write` or `security-events: write`) so each step only has access to what it strictly needs.
