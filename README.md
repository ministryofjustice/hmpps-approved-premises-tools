# Approved Premises Tools

## Overview

This project provides a tool to simplify running the HMPPS CAS UI and API projects

The tool manages local instances of the following:

* Approved Premises API - Either via docker or gradle (to run local code)
* CAS1, CAS2 or CAS3 UI - Either via docker or node (to run local code)
* Postgres - Used by the API
* Redis - Used by the UI and API
* Wiremock - Can optionally be used as a proxy for all upstream requests, allowing us to selectively mock responses
* Localstack - Provides SQS for the API

All other upstream services (e.g. hmpps-auth, prisoner api etc.) are provided by the [Cloud Platform's](https://user-guide.cloud-platform.service.justice.gov.uk/) 'Dev' environment

We use tilt to start all required components. Tilt uses a [tiltfile](tiltfile) to decide what to do, and this delegates to a [docker-compose.yml](docker-compose.yml) file for docker managed components.

As this project was created to support the approved premises project (CAS1), we refer to it as the Approved Premises Tools (AP Tools), but it is used for CAS 1, 2 & 3.

## Setup

For setup instructions, [click here](SETUP.md)

## Commands

The simplest way to run the tools is with the following command

```bash
ap-tools start
```

You will be prompted to select which CAS you want to run and if you want to run the UI and/or API locally instead of via Docker

You can then check the startup progress in the [tilt console](http://localhost:10350)

If you'd rather define the answers as part of the command, use the `ap-tools server` command e.g.

```bash
ap-tools server start --cas1
```

```bash
ap-tools server start --cas1 --local-ui --local-api
```

```bash
ap-tools server start --cas2
```

```bash
ap-tools server start --cas2v2
```

```bash
ap-tools server start --cas3
```

To run the API without a UI
```bash
ap-tools server start --local-api --no-ui
```

To stop ap-tools, use the following which will prompt

```bash
ap-tools stop
```

You will be prompted to see if you want to clear the database.

If you'd rather define the answers as part of the command, use the `ap-tools server` command e.g.

```bash
ap-tools server stop --clear-databases
```

## Copilot CAS Workspace

To clone all CAS repositories into a single workspace folder, with a shared `AGENTS.md` for AI coding agents such as GitHub Copilot, see [copilot-cas-workspace](copilot-cas-workspace/README.md)

## Accessing the User Interface

Once ap-tools has started and the [tilt console](http://localhost:10350) is all green, you can access the user interface on http://localhost:3000

## Users Credentials

The same credentials used to login to the dev instance of the CAS UIs should be used. For more information, see the [Dev & Test Users documentation](https://dsdmoj.atlassian.net/wiki/spaces/AP/pages/5624791477/Dev+Test+Users)

A [sync-secrets.sh](bin/sync-secrets.sh) script is provided to sync secrets from the secrets mastered in k8s secrets to the CAS 1Password Vault and Github Secrets (for build pipelines)

## Wiremock

By default, Wiremock is not used as it can have some performance impacts. It can be configured as a middle man between the API and upstream services, allowing requests to be selectively mocked. For more information, [click here](./wiremock/README.md)

## Known Limitations

* We can't run all CAS UIs concurrently because auth only supports requests from localhost:3000 (i.e. we can't run each UI in different ports)
* We could solve this by installing a reverse proxy (such as traefik), but we'd need to configure that to optionally forward traffic to instances running in node, not docker
