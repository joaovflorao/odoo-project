[![Doodba deployment](https://img.shields.io/badge/deployment-doodba-informational)](https://github.com/Tecnativa/doodba)
[![Last template update](https://img.shields.io/badge/last%20template%20update-v9.6.1-informational)](https://github.com/Tecnativa/doodba-copier-template/tree/v9.6.1)
[![Odoo](https://img.shields.io/badge/odoo-v16.0-a3478a)](https://github.com/odoo/odoo/tree/16.0)
[![BSL-1.0 license](https://img.shields.io/badge/license-BSL--1.0-success})](LICENSE)
[![pre-commit](https://img.shields.io/badge/pre--commit-enabled-brightgreen?logo=pre-commit&logoColor=white)](https://pre-commit.com/)

# odoo-project - a Doodba deployment

This repository contains the Odoo 16.0 deployment environment based on the Doodba stack.
The project aims to provide an isolated, standardized, and scalable development environment using Docker.

This project is a Doodba scaffolding. Check upstream docs on the matter:

- [General Doodba docs](https://github.com/Tecnativa/doodba).
- [Doodba copier template docs](https://github.com/Tecnativa/doodba-copier-template)
- [Doodba QA docs](https://github.com/Tecnativa/doodba-qa)

---

# Project Structure
```
odoo-project/
├── odoo/
│   ├── custom/
│   ├── entrypoint.d/          # Automation scripts (database/module initialization)
│       └── src/
│           ├── repos.yaml     # Git dependency configuration
│           ├── odoo/          # Odoo Core (managed by repos.yaml)
│           ├── private/       # Custom modules
│           └── [modules]/     # OCA and OCB source modules
├── .env                       # Environment variables for local customization
└── docker-compose.yml         # Service and infrastructure definition
```
### Description of Components
- **odoo/custom/src/**: Contains the core source modules, including the Odoo Community Build (OCB)
and any additional OCA modules required for the project.

- **repos.yaml**: Defines the Git repositories and branches used to populate the src/ directory.

- **docker-compose.yml**: Central orchestrator that defines the services (Odoo, PostgreSQL, Proxy) and their interactions.

- **.env**: Stores local configuration variables, such as port prefixes and project naming, which are referenced by the Docker Compose stack.

---

# Prerequisites
- Docker Engine
- Invoke (used for task automation)

Note: If the invoke command is not found, check if it is installed with:
```
pip show invoke
```
or
```
pip3 show invoke
```

## Initial Setup
To configure the environment for the first time, follow the steps below:

### Aggregate Repositories:
Doodba uses git-aggregate to manage Odoo dependencies and OCA modules.
Execute the following command to clone the repositories defined in the repos.yaml file:
```
invoke git-aggregate
```

### Initialize Containers:
Start the services defined in the docker-compose.yml file:
```
docker compose up -d
```

---

## Infrastructure Configuration Files

The project uses a modular approach to orchestrate the infrastructure via Docker Compose.
The configuration is split into distinct files to handle different environments and operational needs:

- **common.yaml**: The core configuration shared across all environments. It defines base service definitions, volumes,
and shared environment variables for Odoo, PostgreSQL, and the proxy service.

- **prod.yaml**: Optimized for production environments. It includes settings for Odoo workers, resource limits,
logging, and health checks to ensure stability and security.

- **migration.yaml**: Configured to handle database migration tasks. It executes the Odoo instance in a one-shot mode,
ensuring schema updates are applied cleanly before starting the main service.

- **devel.yaml**: Optimized for local development, allowing for easier debugging and faster iterations.

### Usage Examples
Depending on your objective, you can combine these files using the `-f` flag with `docker compose`:

| Goal | Command                                                         |
| :--- |:----------------------------------------------------------------|
| Start Development | `docker compose -f common.yaml -f devel.yaml up -d`             |
| Start Production | `docker compose -f common.yaml -f prod.yaml up -d`              |
| Run Migrations | `docker compose -f common.yaml -f migration.yaml run --rm odoo` |

---

## Maintenance
Whenever changes are made to the repos.yaml file (such as adding new modules),
it is necessary to synchronize the repositories again:
```
invoke git-aggregate
```
and
```
docker compose restart odoo
```

---
## Install or Update modules
```
docker compose exec odoo odoo -d devel -u module1,module2 --stop-after-init
```
