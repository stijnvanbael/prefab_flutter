# THROWAWAY: Prefab OpenAPI probe (PF-78)

**This is not part of Prefab Flutter and is not built, tested or published.**
It is the prototype behind the verified derivation table in
`backlog/decisions/decision-3 - OpenAPI-model-scaffolding.md`. Delete it when
it is no longer useful.

| Path | What |
|---|---|
| `src/`, `pom.xml` | A small Prefab service: `Category`, `Product` (validators, enum, date, filters, an extra `@Update` operation) and `Review` (nested under a product) |
| `openapi.json` | The document that service serves at `/v3/api-docs` (Prefab commit `0b14289` plus later `main`, Spring Boot 4, SpringDoc, OpenAPI 3.1) |
| `scaffold-output/` | What `dart run prefab_flutter_generator:scaffold openapi.json --out ...` wrote for that document |

## Reproduce

1. Clone `stijnvanbael/prefab`, run `mvn -DskipTests -pl core,annotation-processor,rest,openapi,postgres -am install`
   (the modules that need the Confluent repository are not required).
2. Start a PostgreSQL with a database `probe` (user and password `probe`, port 5432).
3. In this directory, point `<relativePath>` of the parent in `pom.xml` at the Prefab checkout and run
   `mvn spring-boot:run` (port 8099, see `application.yml`).
4. `curl localhost:8099/v3/api-docs`.
