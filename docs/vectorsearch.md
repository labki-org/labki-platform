# VectorSearch

The image includes [VectorSearch](https://github.com/labki-org/VectorSearch) for semantic search over wiki pages. The platform does not load it. A site enables it in `LocalSettings.user.php` after meeting its requirements:

- MariaDB 11.8.10 or later. The default Labki Compose stack runs MariaDB 10.11, where the schema update refuses to enable VectorSearch.
- An approved OpenAI-compatible embeddings endpoint and API key. Page text and search queries are sent to this provider.
- Outbound HTTPS from both the `wiki` and `wiki-jobrunner` containers to that endpoint.

```php
wfLoadExtension( 'VectorSearch' );
$wgVectorSearchEnabled = true;
$wgVectorSearchNamespaces = [ NS_MAIN ];
$wgVectorSearchEmbeddingEndpoint = getenv( 'VECTORSEARCH_EMBEDDING_ENDPOINT' );
$wgVectorSearchEmbeddingApiKey = getenv( 'VECTORSEARCH_EMBEDDING_API_KEY' );
```

Run the MediaWiki updater after enabling it. Indexing and the extension's automatic index repair both run in the standard `wiki-jobrunner` service. See the extension README for backfill and repair, rights, rate limits, structured-value indexing, and the search API.

Sites using SemanticSchemas can include `NS_CATEGORY` in the namespace list and enable structured values to search category definitions by their descriptions, fields and parents. Search with `namespace=14` to restrict results to categories. Reconcile the index and drain jobs after enabling a namespace or upgrading the structured extractor.

The semantic map (`Special:VectorSearch/Map`) is built by the `wiki-jobrunner` service and stored in the object cache, so viewers get it without waiting; after edits they see the previous map until the next build finishes.
