# EP08 — Data Integration

**Workstream:** WS08
**Size:** M
**Status:** Blocked
**Blocked by:** OD10, and the **ING-006 structural gap** below

## Goal

Ingest ERP-related data from outside the ERP database: Amazon S3, runbooks,
documents and other approved file sources. PLAN.md sections 11.2 and 11.3.

> **ING-006 has nowhere to live.** PLAN.md section 11.2 requires Amazon S3
> ingestion and it is a `MUST`, but `data-engineering/ingestion/` provides
> `erp/`, `blob-storage/` and `documents/` — and `blob-storage` is Azure Blob
> Storage, not S3. EP08-S01 resolves this before anything else here starts.

Structured and unstructured paths stay separate (PLAN.md section 11.3). They
share nothing past the orchestrator: different failure modes, schedules,
validation and consumers.

## Stories

### EP08-S01 — Resolve the S3 scope gap

**Intent:** Either S3 ingestion is in scope and needs a home, or it has been
dropped and the PRD should say so.
**Requirements:** ING-006
**Depends on:** —
**Size:** S

Acceptance criteria:
- [ ] Confirmed with the business whether S3 ingestion is still required.
- [ ] If yes: `data-engineering/ingestion/s3/` created and the requirement
      stays `MUST`.
- [ ] If no: ING-006 marked `Withdrawn` in the traceability matrix, with the
      reason, and PLAN.md section 11.2 flagged as superseded.

### EP08-S02 — Immutable landing zone

**Intent:** Reprocessing reads the raw copy again — which it will, because
chunking and embedding strategies get tuned.
**Requirements:** ING-008
**Depends on:** EP01-S04
**Size:** S

Acceptance criteria:
- [ ] Storage accounts per environment, behind private endpoints.
- [ ] Layout `<source>/<yyyy>/<mm>/<dd>/<object>`.
- [ ] **Raw files are never modified in place**, enforced by permissions
      rather than convention.
- [ ] Lifecycle policy agreed, and its cost included in OD15.

### EP08-S03 — Amazon S3 ingestion

**Intent:** The one non-Azure source in scope.
**Requirements:** ING-006, SEC-005
**Depends on:** EP08-S01, EP08-S02, EP06-S03
**Size:** M

Acceptance criteria:
- [ ] S3 credentials in Key Vault with a rotation schedule — S3 has no Managed
      Identity equivalent.
- [ ] IAM policy grants **read, on named prefixes, nothing else**.
- [ ] **Egress cost estimated and tracked.** AWS bills it, so it never appears
      on the Azure bill and is easy to overlook against NFR-004.
- [ ] Objects land in the immutable landing zone unchanged.

### EP08-S04 — Source schema contracts

**Intent:** An upstream format change should fail a check, not load silently
corrupted data.
**Requirements:** ING-006, DW-007
**Depends on:** EP08-S03
**Size:** S

Acceptance criteria:
- [ ] Expected object naming, format and schema recorded per source.
- [ ] A contract violation fails the pipeline with a message naming the
      difference.
- [ ] Contracts are version controlled alongside the ingestion config.

### EP08-S05 — Document ingestion and the metadata contract

**Intent:** Metadata captured at landing is what makes document-level access
control possible later. Reconstructing it afterwards is unreliable, and a RAG
system that cannot tell who may see a chunk cannot enforce AI-008.
**Requirements:** ING-007, AI-006
**Depends on:** EP08-S02
**Size:** M

Acceptance criteria:
- [ ] Documents, runbooks and operational descriptions land with **source,
      owner, classification, effective date and retention** recorded.
- [ ] A document arriving without classification is **rejected**, not
      defaulted to public.
- [ ] The metadata contract is documented and consumed unchanged by EP10.

### EP08-S06 — Structured and unstructured path separation

**Intent:** PLAN.md section 11.3 requires it, and collapsing them produces a
pipeline nobody can reason about.
**Requirements:** ING-008
**Depends on:** EP08-S02, EP08-S05
**Size:** S

Acceptance criteria:
- [ ] Structured data routes to the warehouse; unstructured routes to AI
      indexing.
- [ ] No single pipeline serves both.
- [ ] Each path has its own validation, schedule and failure handling.

### EP08-S07 — Integration tests

**Intent:** These cross a trust boundary, so they need real tests.
**Requirements:** ING-006, ING-007
**Depends on:** EP08-S03, EP08-S05
**Size:** M

Acceptance criteria:
- [ ] A real object is fetched from S3 and lands correctly.
- [ ] A document lands with its metadata intact and retrievable.
- [ ] A malformed object and an unclassified document are both rejected.
