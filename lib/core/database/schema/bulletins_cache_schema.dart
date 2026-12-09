import 'package:school_app_flutter/core/database/table_schema.dart';

/// `bulletins_list_cache` — la dernière liste des bulletins d'une classe pour
/// une étape ou une période, telle que le serveur l'a rendue, avec son `ETag`.
///
/// Une **lecture gardée**, pas un miroir : rien n'y descend par le pull, rien
/// ne s'y écrit par l'outbox. Seules les listes ouvertes sur cette tablette y
/// sont. À la réouverture, `If-None-Match` ⇒ `304` : la copie est reprise sans
/// rien télécharger. Hors ligne, elle s'affiche avec sa date. Le fichier de
/// base est celui de l'école : une autre école ne la voit jamais.
const TableSchema bulletinsListCacheTable = TableSchema(
  name: 'bulletins_list_cache',
  createTableSql: '''
    CREATE TABLE bulletins_list_cache (
      classroom_id TEXT NOT NULL,
      cible_id TEXT NOT NULL,
      etag TEXT,
      payload TEXT NOT NULL,
      fetched_at INTEGER NOT NULL,
      PRIMARY KEY (classroom_id, cible_id)
    )
  ''',
);

/// `bulletins_pdf_cache` — l'index des PDF gardés : le bulletin d'un élève
/// (`doc:<editiqueDocumentId>`) ou celui d'une classe
/// (`class:<classroomId>:<cibleId>`). Les octets vivent chiffrés hors base,
/// dans le magasin des bulletins, sous `blob_id`. `sha256` : empreinte des
/// octets en clair, comparée à la relecture et à l'`empreinte` de la liste.
/// `accessed_at` ordonne l'éviction, les plus anciens d'abord.
const TableSchema bulletinsPdfCacheTable = TableSchema(
  name: 'bulletins_pdf_cache',
  createTableSql: '''
    CREATE TABLE bulletins_pdf_cache (
      cache_key TEXT PRIMARY KEY,
      blob_id TEXT NOT NULL,
      etag TEXT,
      sha256 TEXT NOT NULL,
      size_bytes INTEGER NOT NULL,
      accessed_at INTEGER NOT NULL
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_bulletins_pdf_cache_accessed '
        'ON bulletins_pdf_cache (accessed_at)',
  ],
);

const List<TableSchema> bulletinsCacheTables = [
  bulletinsListCacheTable,
  bulletinsPdfCacheTable,
];
