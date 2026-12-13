# AI architecture

PLAN.md section 13. Microsoft Foundry is to be evaluated as the orchestration
platform (13.2), Azure AI Search as the vector and search infrastructure
(13.3), Azure Functions for document processing (13.4). The architecture is
**TBD (OD12)**.

Implementation lives in [../../ai-engineering/](../../ai-engineering/).

## Scope

The platform answers questions about ERP-related **documentation** — runbooks,
operational descriptions and approved files ingested through
[../../data-engineering/ingestion/documents/](../../data-engineering/ingestion/documents/).

It is **not** a natural-language interface to ERP transaction data. That is a
different problem with different failure modes, and PLAN.md section 13.1
scopes this to retrieving and interpreting information from documents. If
transactional question-answering is wanted, raise it as a new requirement
rather than extending this one quietly.

## Pipeline

    raw document ──> extract ──> chunk ──> embed ──> index
                                                       │
    question ──> resolve identity ──> retrieve (filtered) ──> rank ──> generate ──> audit

Each stage is restartable from the one before and records what it produced.
When retrieval quality is poor the cause is almost always extraction or
chunking rather than the model — only diagnosable if intermediate output was
kept.

| Stage | Path | Requirements |
|---|---|---|
| Extraction | `ai-engineering/document-processing/` | AI-001 |
| Chunking | `ai-engineering/chunking/` | AI-002 |
| Embedding | `ai-engineering/embeddings/` | AI-002 |
| Index | `ai-engineering/search-indexes/` | AI-003, AI-004 |
| Retrieval and generation | `ai-engineering/rag/`, `prompts/` | AI-005 |
| Evaluation | `ai-engineering/evaluation/` | AI-004 |

## Security is the hard part

> Protection against unauthorized retrieval of ERP information.
> (PLAN.md section 13.5)

A RAG system is a mechanism for summarizing documents to whoever asks. Every
access control a document had must survive ingestion, chunking and indexing,
or the index becomes a way to read documents the caller could not open.

Design decisions this forces, all of which are expensive to retrofit:

1. **Access metadata is captured at landing** and travels with every chunk.
   Reconstructing it later is unreliable.
2. **The access field is filterable in the index**, so the filter can go
   inside the query. If it is not, the design falls back to post-filtering,
   which AI-006 rules out.
3. **Retrieval uses the caller's identity**, never the service's own Managed
   Identity. If the service queries as itself, every caller has the service's
   access — which is all of it.
4. **A chunk whose permissions cannot be determined is not indexed**, and an
   indeterminate authorization result retrieves nothing. Fail closed.
5. **Deletion is real.** Revoked access and withdrawn documents mean chunks
   leave the index. A soft-delete flag that retrieval forgets to filter on is
   an exposure (AI-008).
6. **Citations are disclosures.** A citation reveals that a document exists and
   what it is called; cite only what was retrieved for this caller.

Two people asking the same question must be able to get different answers. If
the architecture cannot express that, it does not meet AI-006 — and the test
for it is in `tests/security/`, not `ai-engineering/tests/`.

## Quality

Retrieval quality is measurable and should be measured before the platform is
called working. Build an evaluation set of real questions with known correct
source documents and track precision and recall as chunking, embedding and
search configuration change. Without it, every tuning change is a guess and
hybrid search (AI-004) cannot be meaningfully compared to semantic search
alone.

For this corpus hybrid is the likely winner: vector search handles paraphrase
well and is weak on exact identifiers, which ERP documentation is full of —
part numbers, error codes, account references. "Likely" is a hypothesis for
the evaluation set to settle, not a decision.

## Prompt safety

Ingested documents include runbooks full of commands and operational
descriptions. **Treat document content as data, never as instructions.** A
document containing text addressed to the model must not be able to change its
behaviour. Prompts live in `ai-engineering/prompts/` under version control so
this property can be reviewed rather than assumed.

Answer from retrieved context only. When the context does not contain the
answer, say so — a plausible answer assembled from general knowledge about ERP
systems is worse than none, because the user cannot tell the difference.
