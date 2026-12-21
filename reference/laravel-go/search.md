# Search

- [Introduction](/go/docs/search/sections/1-introduction.md)
- [Configuration](/go/docs/search/sections/2-configuration.md)
    - [Search engines](/go/docs/search/sections/2-configuration.md)
    - [Creating indexes](/go/docs/search/sections/2-configuration.md)
- [Making models searchable](/go/docs/search/sections/3-making-models-searchable.md)
    - [Search tags](/go/docs/search/sections/3-making-models-searchable.md)
    - [Engine-specific behavior](/go/docs/search/sections/3-making-models-searchable.md)
    - [Naming the index](/go/docs/search/sections/3-making-models-searchable.md)
    - [Choosing which rows are searchable](/go/docs/search/sections/3-making-models-searchable.md)
- [Searching](/go/docs/search/sections/4-searching.md)
    - [Filtering and ordering](/go/docs/search/sections/4-searching.md)
    - [Loading relationships](/go/docs/search/sections/4-searching.md)
    - [Pagination](/go/docs/search/sections/4-searching.md)
    - [Engine options](/go/docs/search/sections/4-searching.md)
- [Semantic search](/go/docs/search/sections/5-semantic-search.md)
    - [Embedding your models](/go/docs/search/sections/5-semantic-search.md)
    - [Searching by meaning](/go/docs/search/sections/5-semantic-search.md)
    - [Hybrid search](/go/docs/search/sections/5-semantic-search.md)
    - [Letting the engine embed](/go/docs/search/sections/5-semantic-search.md)
- [Keeping the index in sync](/go/docs/search/sections/6-keeping-the-index-in-sync.md)
    - [Queueing syncs](/go/docs/search/sections/6-keeping-the-index-in-sync.md)
    - [Writes that skip model events](/go/docs/search/sections/6-keeping-the-index-in-sync.md)
    - [Pausing syncing](/go/docs/search/sections/6-keeping-the-index-in-sync.md)
    - [Importing and flushing](/go/docs/search/sections/6-keeping-the-index-in-sync.md)
- [Custom engines](/go/docs/search/sections/7-custom-engines.md)
- [Testing](/go/docs/search/sections/8-testing.md)

## Sections (43.5 KB full document)

This document is split into addressable verbatim sections (< 35 KB each). The complete unsplit document is available at [full document (43.5 KB)](/go/docs/search/full.md).

### 1. Introduction (1.9 KB)
The search package adds full-text and semantic search to models using the database engine by default or Meilisearch, Typesense, and Turbopuffer for advanced features like typo tolerance.
Mentions: `filterable`, `full-text indexes`, `database search`, `turbopuffer`, `sortable`, `full-text`, `created at`, `typo tolerance`, `time.time`, `json`, `terms`, `database engine`, `laravel keeps`, `models`, `typesense`, `rows`
[Section 1 verbatim](/go/docs/search/sections/1-introduction.md)

### 2. Configuration (5.1 KB)
Configure search with environment variables SEARCH_ENGINE, SEARCH_QUEUE, and SEARCH_PREFIX; list searchable models in bootstrap/app.go and use CLI commands to create, delete, and import indexes.
Subheadings: Search engines · Creating indexes
Mentions: `configuration`, `search tags`, `engine`, `turbopuffer`, `typesense`, `search engine`, `self-host`, `meilisearch`, `search`, `searchable`, `indexes`, `masterkey`, `index settings`, `results`, `searchindex`, `filterable`
Symbols: `SEARCH_ENGINE`, `SEARCH_QUEUE`, `SEARCH_PREFIX`, `staging_`, `SEARCH_ENGINE=discard`, `MEILISEARCH_HOST`, `MEILISEARCH_KEY`, `TYPESENSE_HOST`, `TYPESENSE_PORT`, `TYPESENSE_PROTOCOL`
[Section 2 verbatim](/go/docs/search/sections/2-configuration.md)

### 3. Making models searchable (5.3 KB)
Add search struct tags (text, filterable, sortable, weight) to model fields and list zero values in Searchable to define which fields are indexed, filtered, and sorted.
Subheadings: Search tags · Engine-specific behavior · Naming the index · Choosing which rows are searchable
Mentions: `searchable`, `making models`, `models`, `filterable`, `results`, `email`, `sortable`, `searchindex`, `turbopuffer`, `database engine`, `typesense`, `full-text`, `search tags`, `customer id`, `case insensitive`, `full-text search`
Symbols: `stripe_customer_id`, `table.FullText`, `WhereLt`, `WhereLe`, `WhereGt`, `WhereGe`, `WhereEq`, `WhereNe`, `WhereIn`, `WhereNotIn`
[Section 3 verbatim](/go/docs/search/sections/3-making-models-searchable.md)

### 4. Searching (7.1 KB)
Use search.Query with terms to retrieve matching models, filter with WhereEq, limit results, and paginate using Get, First, Keys, Paginate, or access raw engine results with Options.
Subheadings: Filtering and ordering · Loading relationships · Pagination · Engine options
Mentions: `results`, `postsearch`, `filterable`, `wherene`, `wherege`, `whereeqif`, `simplepaginate`, `paginate`, `sortable`, `whereeq`, `team id`, `where in`, `terms`, `wherelt`, `wherele`, `filter only`
Symbols: `SimplePaginate`, `*db.NotFoundError`, `WhereEq`, `WhereNe`, `WhereLt`, `WhereLe`, `WhereGt`, `WhereGe`, `WhereIn`, `WhereNotIn`
[Section 4 verbatim](/go/docs/search/sections/4-searching.md)

### 5. Semantic search (10.3 KB)
Define SearchEmbeddingDimensions and optional SearchEmbeddingInput to convert model text into embeddings for meaning-based search using OpenAI, HuggingFace, or custom embedding providers.
Subheadings: Embedding your models · Searching by meaning · Hybrid search · Letting the engine embed
Mentions: `semantic`, `semantic search`, `minsimilarity`, `cosine similarity`, `turbopuffer`, `embedding`, `huggingface`, `cosine distance`, `meilisearch`, `typesense`, `hybrid search`, `vector columns`, `similarity`, `database engine`, `semantic-search`, `results`
Symbols: `SearchEmbeddingDimensions`, `search:index`, `search:import`, `schema.EnsureVectorExtension`, `.Index()`, `SearchEmbedder`, `SearchEmbeddingInput`, `SearchNeedsReindex`, `MinSimilarity`, `OrderBy`
[Section 5 verbatim](/go/docs/search/sections/5-semantic-search.md)

### 6. Keeping the index in sync (7.4 KB)
Laravel automatically syncs searchable models to the index after Create, Update, Save, or Delete completes; use search:import to populate existing data and search:flush to clear indexes.
Subheadings: Queueing syncs · Writes that skip model events · Pausing syncing · Importing and flushing
Mentions: `sync`, `index`, `queue`, `results`, `search tags`, `row`, `debouncing`, `rows`, `whereeq`, `database engine`, `embedding`, `search`, `searchable`, `model`, `existing model`, `embedding models`
Symbols: `SearchIndexed`, `SearchEmbeddingInput`, `SearchNeedsReindex`, `search:import`, `SearchEmbeddingDimensions`, `SEARCH_QUEUE=true`, `search: syncing models.Post 42: ...`, `cfg.Search.DebounceFor`, `cfg.Search.MaxWait`, `search:flush`
[Section 6 verbatim](/go/docs/search/sections/6-keeping-the-index-in-sync.md)

### 7. Custom engines (1.6 KB)
Implement the search.Engine interface and register with app.SearchEngine to add custom search providers like Algolia without modifying core search query logic.
Mentions: `custom engines`, `engines`, `database query`, `engine`, `register`, `ctx`, `search engine`, `algolia`, `search`, `index`, `documents`, `upsert`, `error`, `searchable`, `register method`, `keys`
Symbols: `SyncIndex`, `search:index`, `SEARCH_ENGINE=algolia`, `app.SearchEngine`
[Section 7 verbatim](/go/docs/search/sections/7-custom-engines.md)

### 8. Testing (3.6 KB)
Test searches on the database engine in tests/tests.go; use integration build tags for Meilisearch, Typesense, or Turbopuffer tests; test semantic search with integration tags.
Mentions: `testing`, `go test`, `engine`, `engine-specific behavior`, `search engine`, `assertsuccessful`, `search`, `full-text search`, `database engine`, `full-text`, `defer`, `typo tolerance`, `semantic`, `func`, `rows`, `go`
Symbols: `SEARCH_ENGINE`, `SearchEmbeddingDimensions`, `SEARCH_PREFIX`, `test_blog_`, `SearchEmbedder`, `laraveltest.SeedOnce`
[Section 8 verbatim](/go/docs/search/sections/8-testing.md)
