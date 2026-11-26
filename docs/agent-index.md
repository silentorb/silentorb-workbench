# Agent index — Tome features, terminology, design graph

On-demand reference for agents (linked from [`AGENTS.md`](../AGENTS.md)). Paths are relative to the workbench root; sibling repos are `../<repo>`.

## Feature documentation

Authoritative design specs for **project features** live in `../tome/docs/features/` (one file per major workspace capability). They state requirements, design rationale, and behavior so agents need not re-analyze the repo for basics.

**Do not read all feature docs by default.** When your task matches a row, read only that file (and the package `AGENTS.md` if editing that package). Treat the feature doc as the source of truth over implementation when they disagree—update code or the doc explicitly.

For **design data** (what nodes mean, how they relate conceptually), read `../marloth-story/docs/ontology.md` or `../translucence/docs/ontology.md` **in addition to** schema-specific docs below (after cloning).

| If your task involves… | Read |
| ---------------------- | ---- |
| Design domain model, node types, relationships, traceability | `../marloth-story/docs/ontology.md` or `../translucence/docs/ontology.md` |
| SQLite property graph, `../marloth-story/data/tome.sqlite`, `../tome/packages/tome-db/` | `../tome/docs/features/tome-db.md` (+ ontology when interpreting data) |
| Sets (`set` trait, type tables, archive hub) | `../tome/docs/features/sets.md` |
| Ontology runtime (predicates + patterns; schema vs ontology wording) | `../tome/docs/features/ontology.md` |
| Web markdown editor, `../tome/packages/tome-editor/` | `../tome/docs/features/tome-editor.md` |
| Tome HTTP / editor API shape (use-case endpoints, no client fan-out transforms) | `../tome/docs/features/web-api-design.md` |
| Config-driven API host, `../tome/packages/tome-server/` | `../tome/docs/features/tome-server.md` |
| Opt-in API/SQL profiling (`TOME_PROFILING`, `/api/debug/profiling`) | `../tome/docs/features/tome-server.md` (§ Request / SQL profiling) + `../tome/docs/features/container.md` |
| Graph Explorer, LOD layers, anchor-scoped graph viz | `../tome/docs/features/graph-explorer.md` |
| Editing story/design content in the graph | `../marloth-story/docs/ontology.md` + `../tome/docs/features/tome-db.md` + `../marloth-story/AGENTS.md` |
| Table presentation: scope tabs, row groups, drag-and-drop reorder | `../tome/docs/features/table-presentation.md` |
| Dynamic properties, computed columns | `../tome/docs/features/dynamic-properties.md` + `../tome/docs/dynamic-properties/` |
| Table view tabs, `views.json` | `../tome/docs/features/views.md` |
| Type table columns, `table-schemas.json` | `../tome/docs/features/table-schemas.md` |
| Static website generation (Astro) | `../tome/docs/features/static-website.md` |
| Static website deploy (GitHub Actions → S3/CloudFront) | `../marloth-story/docs/features/static-website-deploy.md` |
| Extension system (runtime-loaded packages, page blocks) | `../tome/docs/features/extensions.md` |
| Imp → Tome SQL binder (nodes / path hops) | `../tome/docs/features/tome-imp-sql.md` |
| Imp data model / NodeLibrary catalogs (language-neutral) | `../imp-spec/AGENTS.md` → `docs/packages/` |
| Imp Translators and runtime (SQL, React Flow, execution) | `../imp-ts/docs/features/` |
| Imp → Cypher | `../imp-cypher/docs/features/cypher.md` |
| Imp → Cypher (Tome Neo4j binder) | `../tome-neo4j/packages/tome-imp-cypher/` |
| Imp → SQL (Tome Postgres binder) | `../tome-postgres/packages/tome-imp-postgres/` |
| Imp TypeScript binding | `../imp-ts/AGENTS.md` + package `AGENTS.md` |
| Imp-backed custom query table block | `../tome/docs/features/tome-query.md` |
| Relative event sequencing / timeline | `../tome/docs/features/tome-sequencing.md` |
| Sequencing constraint resolution | `../tome/docs/features/tome-sequencing-resolution.md` |
| Multi-corpus editor sessions | `../tome/docs/features/multi-corpus.md` |
| Multi-user (use cases, Account/authn/authz charter, user corpora + local flatfile identity / remote Neo4j + auth specialty store) | `../tome/docs/features/multi-user.md` |
| Imp sync wiring + dataStores (`tome-mir` fabric, `tome-db/sync-session` host) | `../tome/docs/features/tome-sync.md` |
| Node search (searchers / FTS) | `../tome/docs/features/search.md` |
| Graph store API (Base / Queryable, executeImp) | `../tome/docs/features/graph-store.md` |
| Tome dev / release containers (GHCR) | `../tome/docs/features/container.md` |
| Test tiers and weighted gating | `../tome/docs/features/testing.md` |
| Backwards compatibility, dual-support, legacy removal registry | `../tome/docs/features/compatibility.md` |

See also `../tome/docs/features/README.md` for the feature-doc template and how to add new features.

## Terminology

| Term | Meaning |
| ---- | ------- |
| **Project feature** | A workspace capability documented in `../tome/docs/features/` (e.g. tome-db, tome-editor). Use this phrase when discussing tooling or agent specs—not graph nodes. |
| **Node** | Any entity in the design graph (SQLite `nodes` table). Replaces legacy *record* / *vertex* in docs and API. |
| **Relationship** | A link between two nodes with a **relationship type** and properties. Stored as one JSON file per edge under `content/data/relationships/` (archive under `content/archive/relationships/`); SQLite cache expands to directed projections. |
| **Relationship type** | Registry definition for a kind of relationship (ULID + two **relational roles** + traits + optional endpoints). Canonical term in agent prose. On disk the legacy filename/key is still `associations.json` / `associations` — see `../tome/docs/features/tome-db.md`. |
| **Relational role** | One half of a relationship type (primary term; **relationship role** synonym; short **role** in relationship context). Each type has two roles with global ULIDs (`roleIds`) and display labels (`roles`; legacy key `perspectives`). |
| **Association** | On-disk legacy naming only (`associations.json`, JSON key `associations`, content-model fields named `"association"` in `views.json` / `table-schemas.json`). Do not use for the concept in new code or agent prose. Also reserved for a possible future node-type pairing concept (not implemented). |
| **Page** | UI representation of a node in the editor (`NodePageView`, page title, sections, `getNodePageDetail`). Not the same as a raw export file. |
| **Feature** (unqualified) | A **design node** (story/game feature idea) in the Marloth corpus, unless context clearly means a project feature. |
| **Schema** | Git-tracked enums and optional legacy `relationshipRules` in `../marloth-story/content/model/schema.json`. Not SQLite DDL. Endpoint pairing for relationship types lives on `associations.json` `endpoints`. |
| **Type table** | Any node used as an `IS_A` target and/or declared in `table-schemas.json`—not a permanent import label. |
| **Extension** | Externally packaged library of Tome components, loaded at runtime from project config (project feature—not a design graph node). |
| **Extension component** | One integration unit within an extension (`kind` + `implementationId`). |

## Refactoring guides

Multi-session migration specs (agent-oriented). Start at the overview; do not read every session doc by default.

| If your task involves… | Read |
| --- | --- |
| Marloth → Tome decoupling (workspace config migration) | `../marloth-story/docs/refactoring/00-overview.md` |

