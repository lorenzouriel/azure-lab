# AI engineering — WS10

Retrieval-Augmented Generation over ERP-related documentation (PLAN.md
section 13). Architecture **TBD (OD12)**.

| Path | Stage | Requirements |
|---|---|---|
| [document-processing/](document-processing/) | Text extraction from raw documents | AI-001 |
| [chunking/](chunking/) | Splitting documents into retrievable units | AI-002 |
| [embeddings/](embeddings/) | Vector generation | AI-002 |
| [search-indexes/](search-indexes/) | Index schema, semantic and hybrid search | AI-003, AI-004 |
| [rag/](rag/) | Retrieval, context construction, generation | AI-005, AI-006, AI-008 |
| [prompts/](prompts/) | Prompt templates, version controlled | AI-005 |
| [evaluation/](evaluation/) | Retrieval quality measurement | AI-004 |
| [tests/](tests/) | Component tests; security tests in `../tests/security/` |

Design rationale and the security model:
[../docs/architecture/ai-architecture.md](../docs/architecture/ai-architecture.md).
Read it before writing anything here — the access control decisions are
expensive to retrofit.

## Scope

This answers questions about ERP **documentation** ingested through
[../data-engineering/ingestion/documents/](../data-engineering/ingestion/documents/).
It is not a natural-language interface to ERP transaction data. If that is
wanted, raise it as a new requirement rather than extending this one quietly.

## The five rules that are hard to retrofit

1. **Access metadata travels with every chunk**, captured at landing.
2. **The access field is filterable**, and the filter goes *inside* the search
   query — never post-filtering returned results.
3. **Retrieval uses the caller's identity**, never the service's own Managed
   Identity.
4. **Fail closed.** A chunk whose permissions cannot be determined is not
   indexed; an indeterminate authorization result retrieves nothing.
5. **Document content is data, never instructions.** Ingested runbooks are
   full of commands; a document must not be able to change model behaviour.

Two people asking the same question must be able to get different answers. If
the architecture cannot express that, it does not meet AI-006 — and that test
lives in [../tests/security/](../tests/security/), not in `tests/` here.

## Per-stage notes

**document-processing** — extraction is where quality is silently lost. Tables,
headers, lists and reading order in a PDF carry meaning that flat text
extraction discards, and a runbook is mostly structure. Scanned documents need
OCR, and OCR quality caps everything downstream. **Record extraction
confidence**: a document that extracted badly should be visible as such, not
indexed as though it were clean.

**chunking** — the decision that most affects retrieval quality. Chunk on
structure (sections, headings) before falling back to size; a runbook step
split across two chunks is useless to both. Overlap adjacent chunks. Keep the
document title and section path in every chunk — a chunk retrieved without its
context cannot be interpreted, and the model will interpret it anyway.

**embeddings** — **record the model and version with every vector.** Changing
the embedding model invalidates the whole index, since vectors from two models
are not comparable. The stored version is what makes a re-index a plan rather
than a discovery. Generate through a Managed Identity; document content never
leaves the tenant.

**search-indexes** — the index schema is as much a schema as the warehouse's
tables and belongs in version control. Re-indexing is routine: build into a new
index and swap an alias rather than mutating the live index, because a
partially rebuilt index serves an unpredictable mixture of old and new chunks.

**prompts** — version controlled so the data-as-not-instructions property can
be reviewed rather than assumed. Answer from retrieved context only; when the
context does not contain the answer, say so.

**evaluation** — an evaluation set of real questions with known correct source
documents. Without it every tuning change is a guess, and hybrid search cannot
be compared to semantic search alone. For this corpus hybrid is the likely
winner — vector search is weak on exact identifiers, and ERP documentation is
full of part numbers, error codes and account references — but "likely" is a
hypothesis for the evaluation set to settle.
