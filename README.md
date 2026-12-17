# QR Restaurant / Cafe Ordering System

Quality toolchain for course 603490 (Software Quality Management & Process Improvement), Phase 2, Abdallah Alshami, Group 2, University of Petra.

## Where the code comes from

The application code (`src`, `public`, `includes`, `config`), the database schema and the unit tests were written by Osama Saleh for course 603406: https://github.com/Osama-2005/QR-Restaurant-Osama-Phase2

The Dockerfile, Compose file, CI pipeline, SonarQube settings and GitHub templates in this repository were prepared for 603490 with AI assistance (Claude).

## Run

1. Copy `.env.example` to `.env` and replace every value.
2. `docker compose up -d --build`
3. Open http://localhost:8080/index.php?table=table-1-a7f3

## Quality checks

`docker build --target test .` checks the syntax, runs the unit tests and stops below 70% line coverage.
