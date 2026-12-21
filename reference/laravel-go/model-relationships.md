# Database: Model Relationships

- [Introduction](/go/docs/model-relationships/sections/1-introduction.md)
- [Declaring relationships](/go/docs/model-relationships/sections/2-declaring-relationships.md)
    - [Has one and has many](/go/docs/model-relationships/sections/2-declaring-relationships.md)
    - [Belongs to](/go/docs/model-relationships/sections/2-declaring-relationships.md)
    - [Belongs to many](/go/docs/model-relationships/sections/2-declaring-relationships.md)
    - [Has one of many](/go/docs/model-relationships/sections/2-declaring-relationships.md)
    - [Has one through and has many through](/go/docs/model-relationships/sections/2-declaring-relationships.md)
    - [Filtered relationships](/go/docs/model-relationships/sections/2-declaring-relationships.md)
- [Querying related models](/go/docs/model-relationships/sections/3-querying-related-models.md)
- [Filtering by related models](/go/docs/model-relationships/sections/4-filtering-by-related-models.md)
    - [Filtering by a parent model](/go/docs/model-relationships/sections/4-filtering-by-related-models.md)
    - [Filtering by the number of related models](/go/docs/model-relationships/sections/4-filtering-by-related-models.md)
- [Eager loading](/go/docs/model-relationships/sections/5-eager-loading.md)
    - [Nested eager loading](/go/docs/model-relationships/sections/5-eager-loading.md)
    - [Constraining eager loads](/go/docs/model-relationships/sections/5-eager-loading.md)
    - [Counting related models](/go/docs/model-relationships/sections/5-eager-loading.md)
    - [Sums, extremes, averages, and existence](/go/docs/model-relationships/sections/5-eager-loading.md)
    - [Loading into models you already have](/go/docs/model-relationships/sections/5-eager-loading.md)
    - [Reading loaded relationships](/go/docs/model-relationships/sections/5-eager-loading.md)
- [Creating and updating related models](/go/docs/model-relationships/sections/6-creating-and-updating-related-models.md)
- [Attaching and syncing join rows](/go/docs/model-relationships/sections/7-attaching-and-syncing-join-rows.md)
    - [Writing join-row columns](/go/docs/model-relationships/sections/7-attaching-and-syncing-join-rows.md)
- [Defining join-row models](/go/docs/model-relationships/sections/8-defining-join-row-models.md)
    - [Accessing join-row attributes](/go/docs/model-relationships/sections/8-defining-join-row-models.md)
    - [Querying join rows directly](/go/docs/model-relationships/sections/8-defining-join-row-models.md)
    - [Filtering and ordering by join-row columns](/go/docs/model-relationships/sections/8-defining-join-row-models.md)
- [Polymorphic relationships](/go/docs/model-relationships/sections/9-polymorphic-relationships.md)
    - [Declaring polymorphic relationships](/go/docs/model-relationships/sections/9-polymorphic-relationships.md)
    - [Loading polymorphic relationships](/go/docs/model-relationships/sections/9-polymorphic-relationships.md)
    - [Filtering by the model a relationship refers to](/go/docs/model-relationships/sections/9-polymorphic-relationships.md)
    - [Writing polymorphic relationships](/go/docs/model-relationships/sections/9-polymorphic-relationships.md)
    - [Many-to-many polymorphic relationships](/go/docs/model-relationships/sections/9-polymorphic-relationships.md)
- [Serializing relationships](/go/docs/model-relationships/sections/10-serializing-relationships.md)

## Sections (75.4 KB full document)

This document is split into addressable verbatim sections (< 35 KB each). The complete unsplit document is available at [full document (75.4 KB)](/go/docs/model-relationships/full.md).

### 1. Introduction (2.4 KB)
Relationships declare connections between models using `model` tags like `belongs_to` and `has_many`, enabling eager loading and querying without manual joins.
Mentions: `belongs to`, `time.time`, `json`, `created at`, `fromroute`, `comment`, `model`, `belongs relationships`, `eager loading`, `userid`, `query`, `models`, `relationships`, `scenes`, `import`, `db`
[Section 1 verbatim](/go/docs/model-relationships/sections/1-introduction.md)

### 2. Declaring relationships (16.8 KB)
Declare relationships with field tags specifying type (`has_one`, `has_many`, `belongs_to`, `belongs_to_many`, `has_one_through`, `has_many_through`, `morph_to`) and configure foreign keys, local keys, and scopes.
Subheadings: Has one and has many · Belongs to · Belongs to many · Has one of many · Has one through and has many through · Filtered relationships
Mentions: `model`, `relationships`, `email`, `haswhere`, `join table`, `latestorder`, `post json`, `polymorphic relationships`, `related rows`, `carowner`, `belongs to many`, `withcount`, `snake case`, `filtered relationships`, `join rows`, `foreign key`
Symbols: `BlogPosts`, `blog_posts`, `has_many`, `user_id`, `_id`, `blog_post_id`, `BlogPost`, `has_one`, `foreign_key`, `local_key`
[Section 2 verbatim](/go/docs/model-relationships/sections/2-declaring-relationships.md)

### 3. Querying related models (2.1 KB)
Use `model.Related` to query a subset of related models with conditions, ordering, and aggregates while implicitly filtering to the parent's foreign key.
Mentions: `models`, `relationships`, `where group`, `results`, `or where eq`, `orwhere`, `join table`, `signed-in`, `polymorphic relationships`, `belongs to many`, `query`, `model`, `go`, `joins`, `func`, `belongs to`
Symbols: `PublishedPosts`, `OrWhere`, `morph_to`, `belongs_to_many`
[Section 3 verbatim](/go/docs/model-relationships/sections/3-querying-related-models.md)

### 4. Filtering by related models (5.6 KB)
Filter models by related model existence using `Has`, `DoesntHave`, `WhereRelation`, `HasWhere`, `HasCount`, and `OrderByCountDesc` to find only records with matching related records.
Subheadings: Filtering by a parent model · Filtering by the number of related models
Mentions: `filtering`, `models`, `relationships`, `haswhere`, `wherebelongsto`, `doesnthave`, `whererelation`, `hascount`, `orderbycountdesc`, `doesnthavewhere`, `wheredoesnthaverelation`, `orwhererelation`, `orwherebelongsto`, `hascountwhere`, `morph to relationship`, `orhas`
Symbols: `DoesntHave`, `WhereRelation`, `WhereRelationEq`, `morph_to`, `HasWhere`, `DoesntHaveWhere`, `WhereDoesntHaveRelation`, `WhereDoesntHaveRelationEq`, `OrDoesntHave`, `OrWhereRelation`
[Section 4 verbatim](/go/docs/model-relationships/sections/4-filtering-by-related-models.md)

### 5. Eager loading (13.1 KB)
Load related models efficiently with `With` to avoid N+1 queries, supporting nested eager loading, constraints via callbacks, and counting or aggregating related records.
Subheadings: Nested eager loading · Constraining eager loads · Counting related models · Sums, extremes, averages, and existence · Loading into models you already have · Reading loaded relationships
Mentions: `eager loading`, `withwhere`, `commentscount`, `withcount`, `withrequiredwhere`, `withcountwhere`, `withsum`, `withmax`, `withexists`, `relationloaded`, `loadmissing`, `aggregate`, `counting related models`, `clauses`, `nested eager loading`, `sole`
Symbols: `ChunkByID`, `LazyByID`, `WithWhere`, `WithRequiredWhere`, `comments_count`, `WithCount`, `CommentsCount`, `WithCountWhere`, `WithSum`, `WithAvg`
[Section 5 verbatim](/go/docs/model-relationships/sections/5-eager-loading.md)

### 6. Creating and updating related models (3.6 KB)
Create related models using `model.CreateRelated` to auto-set foreign keys, associate parent models with `model.Associate`, and update existing relationships.
Mentions: `updating relationships`, `updating related models`, `relationships`, `models`, `storecomment`, `email`, `join tables`, `polymorphic relationships`, `foreign key`, `web.fail`, `join`, `join table`, `model`, `body`, `go`, `creates`
Symbols: `post_id`, `model.CreateRelated`, `foreign_key=author_email,local_key=email`, `has_one`, `has_many`, `morph_one`, `morph_many`, `belongs_to_many`, `model.CreateManyRelated`, `model.CreateMany`
[Section 6 verbatim](/go/docs/model-relationships/sections/6-creating-and-updating-related-models.md)

### 7. Attaching and syncing join rows (7.1 KB)
Manage `belongs_to_many` relationships by attaching, detaching, syncing, and toggling join table rows, with optional column values via `model.Attach`, `Detach`, and `Sync`.
Subheadings: Writing join-row columns
Mentions: `join rows`, `join`, `attaching`, `rows`, `posttags`, `grantrole`, `join table`, `roleid`, `syncwith`, `column values`, `updated`, `addtag`, `updatetags`, `attachwith`, `attachmissingwith`, `updatejoinrow`
Symbols: `has_many`, `belongs_to_many`, `post_tag`, `model.AttachMissing`, `role_user`, `user_id`, `role_id`, `model.AttachWith`, `model.SyncWith`, `SyncWith`
[Section 7 verbatim](/go/docs/model-relationships/sections/7-attaching-and-syncing-join-rows.md)

### 8. Defining join-row models (5.4 KB)
Define join row structs with an embedded related model and a `model:"join"` field to read and filter join table columns like timestamps and custom metadata.
Subheadings: Accessing join-row attributes · Querying join rows directly · Filtering and ordering by join-row columns
Mentions: `models`, `userrole`, `haswhere`, `join table`, `join rows`, `withwhere`, `created at`, `membership`, `join-row columns`, `updatedat`, `join`, `belongs to many`, `role`, `chunkbyid`, `withcountwhere`, `doesnthavewhere`
Symbols: `CreatedAt`, `created_at`, `user_id`, `role_id`, `UpdatedAt`, `updated_at`, `role_user`, `UserRole`, `ChunkByID`, `*db.NotFoundError`
[Section 8 verbatim](/go/docs/model-relationships/sections/8-defining-join-row-models.md)

### 9. Polymorphic relationships (14.2 KB)
Use `morph_to`, `morphed_by_many`, and `morph_to_many` to link models to multiple parent types in a single table via type and ID columns, with automatic type tracking on writes.
Subheadings: Declaring polymorphic relationships · Loading polymorphic relationships · Filtering by the model a relationship refers to · Writing polymorphic relationships · Many-to-many polymorphic relationships
Mentions: `polymorphic relationships`, `polymorphic`, `model`, `relationships`, `morph to relationship`, `haswhere`, `commentable`, `withwhere`, `imageowner`, `morphname`, `imageabletype`, `imageableid`, `aboutgo`, `orhaswhere`, `wherebelongsto`, `join table`
Symbols: `commentable_type`, `commentable_id`, `morph_to`, `BlogPost`, `blog_post`, `MorphName`, `morph_many`, `morph_one`, `ImageableType`, `ImageableID`
[Section 9 verbatim](/go/docs/model-relationships/sections/9-polymorphic-relationships.md)

### 10. Serializing relationships (3.1 KB)
Loaded relationships encode as JSON with `json` tag names, omitting unloaded relationships via `omitzero`, and join rows nest under a dedicated `join` field.
Mentions: `serializing`, `model`, `relationships`, `morph to relationship`, `polymorphic relationships`, `join`, `join rows`, `aggregates`, `aggregate`, `json`, `fromroute`, `model columns`, `row`, `polymorphic`, `models`, `false`
Symbols: `comments_count`, `posts_votes`, `morph_to`
[Section 10 verbatim](/go/docs/model-relationships/sections/10-serializing-relationships.md)
