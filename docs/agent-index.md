# Agent index: Tome features, terminology, design graph

An on-demand reference for agents, linked from the tome workspace ([`workspaces/tome/AGENTS.md`](../workspaces/tome/AGENTS.md)). Paths are relative to the workbench root, and sibling repos are `../<repo>`.

## Where Tome docs live

Tome has two layers (working titles):

| Layer | Docs |
| --- | --- |
| **Core Tome**: graph model, storage, ontology, corpora, querying, access, server config, Core HTTP API | **Contracts:** `../tome-spec` (language-neutral; `model/`, `interface/`, `architecture/`). **TS notes:** the Core feature docs in `../tome/docs/features/` |
| **Doc Tome**: documentation system and editor (pages, views, page blocks, dynamic properties, sequencing, static site, editor routes) | `../tome/docs/features/` |

**Don't read all docs by default.** When your task matches a row below, read only that doc, plus the package `AGENTS.md` if you're editing that package. A spec or feature doc is the source of truth over the implementation when they disagree; update the code or the doc explicitly.

For **design data** (what nodes mean, how they relate conceptually), also read `../marloth-story/docs/ontology.md` or `../translucence/docs/ontology.md`.

## Core Tome (contracts in tome-spec)

| If your task involves… | Read |
| ---------------------- | ---- |
| Core vs Doc Tome boundary, glossary | `../tome-spec/docs/model/overview.md` |
| Nodes, relationships, projections, enums, archive semantics | `../tome-spec/docs/model/graph.md` |
| Relationship types, traits, predicates, member scopes (ontology) | `../tome-spec/docs/model/ontology.md` (TS: `../tome/docs/features/ontology.md`) |
| Typing (core is-a), canonical core ids, built-in membership type | `../tome-spec/docs/model/core-ontology.md` (TS: `../tome/docs/features/ontology.md` § Core ontology) |
| Sets, type tables, membership scalars | `../tome-spec/docs/model/sets-and-type-tables.md` (TS: `../tome/docs/features/sets.md`, `table-schemas.md`) |
| Multi-corpus sessions, ownership, dual-write, model merge | `../tome-spec/docs/model/corpora.md` (TS + editor chrome: `../tome/docs/features/multi-corpus.md`) |
| Identity, sessions, authorizers | `../tome-spec/docs/model/access.md` (TS program charter: `../tome/docs/features/multi-user.md`) |
| Imp queries and search over Tome | `../tome-spec/docs/model/querying.md`, `../tome-spec/docs/interface/imp-query.md` |
| `content/` layout, node and relationship files | `../tome-spec/docs/interface/storage-format.md` |
| Core model files (`associations.json`, `schema.json`, `table-schemas.json`, `corpus.json`, `ontology.json`) and the superset rule | `../tome-spec/docs/interface/model-files/` |
| Server config (`tome-server.json`), `TOME_*` env, readiness | `../tome-spec/docs/interface/server-config.md` (TS host: `../tome/docs/features/tome-server.md`) |
| Core HTTP routes | `../tome-spec/docs/interface/web-api.md` (TS + Doc routes: `../tome/docs/features/web-api-design.md`) |
| Query cache, sync, write path, graph store tiers (server internals) | `../tome-spec/docs/architecture/` (TS: `tome-db.md`, `tome-sync.md`, `graph-store.md`, `tome-imp-sql.md`, `search.md`) |
| Building a Core Tome server in another language | `../tome-spec/docs/architecture/porting-guide.md` |
| Legacy registry: Core surfaces | `../tome-spec/docs/interface/compatibility.md` |

## TS implementation and Doc Tome (tome feature docs)

| If your task involves… | Read |
| ---------------------- | ---- |
| SQLite cache, `../tome/packages/tome-db/` / `tome-flatfile` / `tome-sqlite` | `../tome/docs/features/tome-db.md` |
| Opt-in API/SQL profiling (`TOME_PROFILING`, `/api/debug/profiling`) | `../tome/docs/features/tome-server.md` (§ Request / SQL profiling) + `container.md` |
| Web markdown editor, `../tome/packages/tome-editor/` | `../tome/docs/features/tome-editor.md` |
| Doc Tome HTTP use-case routes (no client fan-out) | `../tome/docs/features/web-api-design.md` |
| Graph Explorer, LOD layers | `../tome/docs/features/graph-explorer.md` |
| Editing story/design content in the graph | `../marloth-story/docs/ontology.md` + `../tome/docs/features/tome-db.md` + `../marloth-story/AGENTS.md` |
| Table presentation: scope tabs, row groups, drag-and-drop reorder | `../tome/docs/features/table-presentation.md` |
| Dynamic properties, computed columns | `../tome/docs/features/dynamic-properties.md` + `../tome/docs/dynamic-properties/` |
| Table view tabs, `views.json` | `../tome/docs/features/views.md` |
| Static website generation (Astro) | `../tome/docs/features/static-website.md` |
| Static website deploy (GitHub Actions → S3/CloudFront) | `../marloth-story/docs/features/static-website-deploy.md` |
| Extension system (runtime-loaded packages, page blocks) | `../tome/docs/features/extensions.md` |
| Imp-backed custom query table block | `../tome/docs/features/tome-query.md` |
| Relative event sequencing / timeline | `../tome/docs/features/tome-sequencing.md` |
| Sequencing constraint resolution | `../tome/docs/features/tome-sequencing-resolution.md` |
| Imp sync wiring + dataStores (`tome-mir` fabric, `tome-db/sync-session` host) | `../tome/docs/features/tome-sync.md` |
| Tome dev / release containers (GHCR) | `../tome/docs/features/container.md` |
| MCP server for Claude Desktop (`tome-mcp`, `scripts/tome-mcp`) | `../tome/docs/features/tome-mcp.md` |
| Test tiers and weighted gating | `../tome/docs/features/testing.md` |
| Legacy registry: Doc / TS surfaces | `../tome/docs/features/compatibility.md` |

## Imp and other backends

| If your task involves… | Read |
| ---------------------- | ---- |
| Imp data model / NodeLibrary catalogs (language-neutral) | `../imp-spec/AGENTS.md` → `docs/packages/` |
| Imp Translators and runtime (SQL, React Flow, execution) | `../imp-ts/docs/features/` |
| Imp TypeScript binding | `../imp-ts/AGENTS.md` + package `AGENTS.md` |
| Imp → Tome SQL binder | `../tome/docs/features/tome-imp-sql.md` |
| Imp → Cypher | `../imp-cypher/docs/features/cypher.md` |
| Imp → Cypher (Tome Neo4j binder) | `../tome-neo4j/packages/tome-imp-cypher/` |
| Imp → SQL (Tome Postgres binder) | `../tome-postgres/packages/tome-imp-postgres/` |
| Rust Core Tome server | `../tome-rust-server/AGENTS.md` |

## Terminology

| Term | Meaning |
| ---- | ------- |
| **Core Tome** | Working title for the graph data layer: model, storage, ontology, corpora, querying, access, server, Core HTTP API. Specified in `../tome-spec` |
| **Doc Tome** | Working title for the documentation system and editor built on Core Tome. Specified in `../tome/docs/features/` |
| **Project feature** | A workspace capability documented in `../tome/docs/features/` (for example tome-db or tome-editor). Use this phrase when discussing tooling, not graph nodes |
| **Node** | Any entity in the design graph. Replaces the legacy *record* / *vertex* |
| **Relationship** | A link between two nodes, with a **relationship type** and properties. One JSON file per edge under `content/data/relationships/`. See `../tome-spec/docs/model/graph.md` |
| **Relationship type** | A registry definition: ULID, two **relational roles**, traits, optional endpoints. On disk the legacy filename/key is `associations.json` / `associations` |
| **Relational role** | One half of a relationship type ("relationship role" is a synonym; "role" in context). Each type has two roles, with global ULIDs (`roleIds`) and display labels (`roles`; legacy key `perspectives`) |
| **Association** | On-disk legacy naming only (`associations.json`, the `associations` key, `"association"` fields). Don't use it for the concept. Also reserved for a possible future node-type pairing concept |
| **Page** | Doc Tome's UI representation of a node (`NodePageView`, sections, `getNodePageDetail`). Not a raw export file |
| **Feature** (unqualified) | A **design node** in the Marloth corpus, unless the context clearly means a project feature |
| **Schema** | `schema.json` enums and legacy `relationshipRules`. Not SQLite DDL. Endpoint pairing lives on `associations.json` `endpoints` |
| **is-a** | Core relationship type `01TMEC0RE000000000000001SA`: b is a kind of a (instance or subtype alike). The source of type identity; a node's types are the is-a closure |
| **Type table** | A type: a node other nodes are is-a, and/or declared in `table-schemas.json`. Legacy: set membership into a declared type table still types (compat `set-membership-typing`) |
| **Extension** | An externally packaged library of Tome components, loaded at runtime from project config (a Doc Tome project feature) |
| **Extension component** | One integration unit within an extension (`kind` + `implementationId`) |

## Refactoring guides

Multi-session migration specs (agent-oriented). Start at the overview, and don't read every session doc by default.

| If your task involves… | Read |
| --- | --- |
| Marloth → Tome decoupling (workspace config migration) | `../marloth-story/docs/refactoring/00-overview.md` |
