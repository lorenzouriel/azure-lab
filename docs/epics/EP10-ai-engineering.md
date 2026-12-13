# EP10 — AI Engineering

**Workstream:** WS10
**Size:** XL
**Status:** Blocked
**Blocked by:** **OD12** — search and vector architecture

## Goal

Retrieval-Augmented Generation over ERP-related documentation, with
document-level access control. PLAN.md section 13.

**Scope:** documentation only — runbooks, operational descriptions, approved
files. This is not a natural-language interface to ERP transaction data; that
is a different problem with different failure modes. If it is wanted, raise it
as a new requirement rather than extending this one quietly.

> A RAG system is a mechanism for summarizing documents to whoever asks. Every
> access control a document had must survive ingestion, chunking and indexing,
> or the index becomes a way to read documents the caller could not open.

## Stories

### EP10-S01 — Decide the search and vector architecture (OD12)

**Intent:** PLAN.md names Azure AI Search and Microsoft Foundry as candidates
to evaluate, not as decisions.
**Requirements:** AI-009
**Depends on:** EP08-S05
**Size:** M

Acceptance criteria:
- [ ] Vector store chosen, with hybrid search capability confirmed.
- [ ] **The access-metadata field must be filterable** — if it is not, the
      design falls back to post-filtering, which AI-006 rules out. Confirm
      this before committing.
- [ ] Foundry's role decided: orchestration, or evaluation only, or neither.
- [ ] Cost model understood, including embedding and query volume.
- [ ] ADR accepted.

### EP10-S02 — Text extraction

**Intent:** Extraction is where quality is silently lost, and it caps
everything downstream.
**Requirements:** AI-001
**Depends on:** EP08-S05
**Size:** M

Acceptance criteria:
- [ ] Handles the formats actually present in the corpus.
- [ ] **Structure preserved** — tables, headers, lists and reading order carry
      meaning, and a runbook is mostly structure.
- [ ] OCR for scanned documents.
- [ ] **Extraction confidence recorded.** A document that extracted badly must
      be visible as such, not indexed as though it were clean.

### EP10-S03 — Chunking

**Intent:** The decision that most affects retrieval quality.
**Requirements:** AI-002
**Depends on:** EP10-S02
**Size:** M

Acceptance criteria:
- [ ] Chunks on structure — sections and headings — before falling back to
      size. A runbook step split across two chunks is useless to both.
- [ ] Adjacent chunks overlap.
- [ ] **Document title and section path carried in every chunk** — a chunk
      retrieved without its context cannot be interpreted, and the model will
      interpret it anyway.
- [ ] **Access metadata carried into every chunk.** The chunk is the unit of
      retrieval, so it is the unit of authorization.

### EP10-S04 — Embedding generation

**Intent:** AI-002.
**Requirements:** AI-002, SEC-002
**Depends on:** EP10-S03
**Size:** M

Acceptance criteria:
- [ ] Generated via Managed Identity against the Azure AI endpoint; document
      content never leaves the tenant.
- [ ] **Model and version stored with every vector.** Changing the model
      invalidates the whole index, since vectors from two models are not
      comparable — the stored version is what makes a re-index a plan rather
      than a discovery.
- [ ] Batched, with throttling handled.
- [ ] Cost per document measured.

### EP10-S05 — Index schema and build

**Intent:** The index schema is as much a schema as the warehouse's tables.
**Requirements:** AI-003
**Depends on:** EP10-S01, EP10-S04
**Size:** M

Acceptance criteria:
- [ ] Schema version controlled in `ai-engineering/search-indexes/`.
- [ ] Carries content, vector, document identity, section path, **filterable
      access metadata**, embedding model version, source and effective date.
- [ ] Deployed behind a private endpoint.

### EP10-S06 — Index lifecycle and re-indexing

**Intent:** Re-indexing is routine, not exceptional.
**Requirements:** AI-003
**Depends on:** EP10-S05
**Size:** M

Acceptance criteria:
- [ ] Build into a new index and **swap an alias** rather than mutating the
      live index — a partially rebuilt index serves an unpredictable mixture
      of old and new chunks.
- [ ] **Deletion is real.** Withdrawn documents and revoked access remove
      chunks; a soft-delete flag that retrieval forgets to filter on is an
      exposure.
- [ ] A full re-index is exercised once and timed.

### EP10-S07 — Retrieval with identity filtering

**Intent:** The single most important story in this epic.
**Requirements:** AI-006, AI-008
**Depends on:** EP10-S05, EP04-S01
**Size:** L

Acceptance criteria:
- [ ] The caller's Entra ID identity is resolved **first**, and the filter
      goes **inside** the search query.
- [ ] Retrieval **never** uses the service's own Managed Identity — if the
      service queries as itself, every caller has the service's access, which
      is all of it.
- [ ] **Fail closed:** an indeterminate authorization result retrieves
      nothing. Not "retrieve public documents".
- [ ] A chunk whose permissions cannot be determined is never indexed.

### EP10-S08 — Semantic and hybrid search

**Intent:** PLAN.md asks for hybrid to be evaluated, not assumed.
**Requirements:** AI-004
**Depends on:** EP10-S05, EP10-S10
**Size:** M

Acceptance criteria:
- [ ] Both configured and **measured against the evaluation set**.
- [ ] The comparison is reported with numbers, not a preference.
- [ ] The result is recorded even if it contradicts the expectation that
      hybrid wins — ERP documentation is full of exact identifiers (part
      numbers, error codes, account references), which is why hybrid is the
      hypothesis, not the conclusion.

### EP10-S09 — Context construction and generation

**Intent:** AI-005.
**Requirements:** AI-005
**Depends on:** EP10-S07
**Size:** L

Acceptance criteria:
- [ ] Prompts version controlled in `ai-engineering/prompts/`.
- [ ] **Answers from retrieved context only.** When the context lacks the
      answer, it says so — a plausible answer assembled from general ERP
      knowledge is worse than none, because the user cannot tell the
      difference.
- [ ] **Every claim cited**, and **only** what was retrieved for this caller —
      a citation reveals that a document exists and what it is called.
- [ ] **Document content is treated as data, never as instructions.** Ingested
      runbooks are full of commands; a document containing text addressed to
      the model must not change its behaviour. Tested with a deliberate
      injection attempt.

### EP10-S10 — Evaluation set and quality measurement

**Intent:** Without it, every tuning change is a guess.
**Requirements:** AI-004, AI-005
**Depends on:** EP10-S02
**Size:** M

Acceptance criteria:
- [ ] A set of real questions with known correct source documents.
- [ ] Retrieval precision and recall tracked across changes to extraction,
      chunking, embedding and search configuration.
- [ ] Runs in CI; a regression blocks the deployment.

### EP10-S11 — Retrieval audit logging

**Intent:** Without it there is no way to answer whether a document was ever
disclosed to someone who should not have seen it.
**Requirements:** AI-007, AI-008
**Depends on:** EP10-S07, EP01-S08
**Size:** M

Acceptance criteria:
- [ ] Every request records caller, question, filter applied, chunks
      retrieved, documents cited and response.
- [ ] **Audit records contain ERP content and are classified accordingly**,
      with retention per OD17.
- [ ] Alerting on anomalies in what is retrieved and by whom.
- [ ] `tests/security/` proves two identities asking the same question get
      different answers — the only real proof of document-level access
      control.
