// ClickHouseParser.g4
//
// Parser rules for the ClickHouse SQL grammar. See ClickHouseLexer.g4 for
// the token layer and ../README.md for design background.
//
// Checkpoint 2 scope: identifiers, literals, full data-type lattice, and the
// complete expression ladder (operator precedence + primary expressions).
// Statement rules are placeholder until checkpoints 3–6.
parser grammar ClickHouseParser;

options { tokenVocab = ClickHouseLexer; }

// =============================================================================
// Top-level
// =============================================================================

query           : SEMICOLON* (statementChain (SEMICOLON+ statementChain)*)? SEMICOLON* EOF ;

statementChain
    : (EXECUTE AS accessEntityNameTarget)? statement (PARALLEL WITH statement)*
    | EXECUTE AS accessEntityNameTarget                  // switches the session user
    ;

statement
    : selectUnion                       # stmtSelect
    | insertStatement                   # stmtInsert
    | updateStatement                   # stmtUpdate
    | deleteStatement                   # stmtDelete
    | useStatement                      # stmtUse
    | setStatement                      # stmtSet
    | transactionStatement              # stmtTxn
    | createStatement                   # stmtCreate
    | alterStatement                    # stmtAlter
    | dropStatement                     # stmtDrop
    | undropStatement                   # stmtUndrop
    | renameStatement                   # stmtRename
    | truncateStatement                 # stmtTruncate
    | optimizeStatement                 # stmtOptimize
    | checkStatement                    # stmtCheck
    | describeStatement                 # stmtDescribe
    | existsStatement                   # stmtExists
    | systemStatement                   # stmtSystem
    | showStatement                     # stmtShow
    | explainStatement                  # stmtExplain
    | killStatement                     # stmtKill
    | watchStatement                    # stmtWatch
    | attachStatement                   # stmtAttach
    | detachStatement                   # stmtDetach
    | grantStatement                    # stmtGrant
    | revokeStatement                   # stmtRevoke
    | checkGrantStatement               # stmtCheckGrant
    | setRoleStatement                  # stmtSetRole
    | createFunctionStatement           # stmtCreateFunction
    | dropFunctionStatement             # stmtDropFunction
    | createNamedCollectionStatement    # stmtCreateNamedCollection
    | alterNamedCollectionStatement     # stmtAlterNamedCollection
    | dropNamedCollectionStatement      # stmtDropNamedCollection
    | createResourceStatement           # stmtCreateResource
    | dropResourceStatement             # stmtDropResource
    | createWorkloadStatement           # stmtCreateWorkload
    | dropWorkloadStatement             # stmtDropWorkload
    | createAccessStatement             # stmtCreateAccess
    | alterAccessStatement              # stmtAlterAccess
    | dropAccessStatement               # stmtDropAccess
    | backupStatement                   # stmtBackup
    | restoreStatement                  # stmtRestore
    | snapshotStatement                 # stmtSnapshot
    | copyStatement                     # stmtCopy
    | parallelWithStatement             # stmtParallelWith
    | preparedStatement                 # stmtPrepared
    | deallocateStatement               # stmtDeallocate
    | expr                              # stmtExpr   // bare expression (e.g. `1 + 2`)
    ;

// =============================================================================
// Identifiers and qualified names
// =============================================================================

identifier
    : implicitAlias
    | SHUFFLE
    ;

// A bare (no `AS`) alias after a table or select expression. Upstream refuses
// these words as implicit aliases (ExpressionElementParsers.cpp restricted
// keywords) because a clause starting with them may follow; `AS shuffle` and
// `shuffle` as a column name stay legal through `identifier`.
implicitAlias
    : IDENT
    | QUOTED_IDENT
    | nonReservedKeyword
    ;

// Keywords that ClickHouse accepts in identifier position. This set is the
// practical floor — grown empirically from the test corpus.
nonReservedKeyword
    : ABI | ACCESS | ACTION | ADD | ADMIN | AFTER | AGGREGATE | ALGORITHM | ALIAS
    | ALL | ALLOCATE | ANALYZE | AND | ANTI | ANY | APPEND | APPLY | ARGUMENTS | ARRAY
    | AS | ASC | ASCENDING | ASOF | ASSUME | AST | ASYNC | ASYNCHRONOUS
    | AT_KW | ATTACH | AUTHENTICATION | AUTO_INCREMENT | AVRO | AZURE
    | BACKGROUND | BACKUP | BAGEXPANSION | BCRYPT_HASH | BCRYPT_PASSWORD | BEGIN
    | BIDIRECTIONAL | BINARY | BLOBS | BLOCKING | BOTH | BOUNDED
    | CACHE | CACHES | CANCEL | CASCADE | CAST | CHANGE | CHANGED | CHAR | CHARACTER
    | CLEANUP | CLEAR | CLIENT | CLONE | CLUSTER | CLUSTERS | CN | CODEC
    | COLLATE | COLLECTION | COLUMN | COLUMNS | COMMENT | COMMIT | COMPILED
    | COMPRESSION | CONDITION | CONFIG | CONNECTIONS | CONST | CONSTRAINT
    | COPY | COVERAGE | CURRENT | CURRENTUSER | CURRENT_USER | CURSOR
    | D_KW | DATA | DATABASE | DATABASES | DATE | DAY | DAYS | DD | DDL | DIV | MOD
    | DOUBLE_SHA1_HASH | DOUBLE_SHA1_PASSWORD
    | DEALLOCATE | DEDUPLICATE | DEFAULT | DEFINER | DELAY | DELETED | DELTA
    | DEPENDS | DESC | DESCENDING | DETACHED | DETERMINISTIC | DICTIONARIES | DICTIONARY
    | DISABLE | DISK | DISTINCT | DISTRIBUTED | DNS | DOW | DOY | DRY
    | EMBEDDED | EMPTY | ENABLE | ENABLED | ENCRYPTION | END | ENFORCED | ENGINE | ENGINES | ENUM
    | EPHEMERAL | EPOCH | ESCAPE | ESTIMATE | EVENT | EVENTS | EVERY | EXCEPT | EXCHANGE
    | EXECUTE | EXISTS | EXPLAIN | EXPRESSION | EXTEND | EXTENDED | EXTERNAL | EXTRACT
    | FAKE | FAILPOINT | FAILPOINTS | FAMILIES | FETCH | FETCHES | FIELDS | FILE | FILELOG | FILES | FILESYSTEM
    | FORMAT | FROM | FULL
    | FILL | FILTER | FINAL | FIRST | FLUSH | FOLLOWING | FOR | FORCE | FOREIGN
    | FORGET | FORMAT | FREE | FREEZE | FULL | FULLTEXT | FUNCTION | FUNCTIONS
    | FUZZER
    | GRANTEES | GRANTS | GRANULARITY | GROUPS
    | H_KW | HANDLER | HASH | HDFS | HEADER | HEADERS | HH | HIERARCHICAL | HOST | HOUR | HOURS
    | HTTP | HYPOTHETICAL
    | GROUP | GROUPING
    | CHECK | COMMIT
    | ICEBERG | ID | IDENTIFIED | IDLE | IF | IGNORE | ILIKE | IMPLICIT | IN | INCREMENTAL | INDEX
    | INDEXES | INSERT | INTERVAL
    | INDICES | INFILE | INHERIT | INJECTIVE | INNER | INSTRUMENT | INTO
    | INVISIBLE | INVOKER | IP | IPV4_PREFIX_BITS | IPV6_PREFIX_BITS | ISODOW | ISOYEAR
    | JEMALLOC | JOIN | JWT
    | KERBEROS | KERNEL | KEY | KEYED | KEYS | KILL | KIND
    | LANGUAGE | LARGE | LAST | LATERAL | LAYOUT | LDAP | LEADING | LEFT | LESS | LEVEL
    | LIFETIME | LIGHTWEIGHT | LIKE | LIMIT | LIMITS | LINEAR | LIST | LISTEN | LIVE | LOAD
    | LOADING | LOCAL | LOG | LOGS
    | M_KW | MANIFEST | MARK | MASK | MASKING | MASTER | MATCH | MATERIALIZE | MATERIALIZED
    | MAX | MCS | MEMORY | MERGE | MERGES | METADATA | METHODS | METRIC | METRICS | MI
    | MICROSECOND | MICROSECONDS | MILLENNIUM | MILLISECOND | MILLISECONDS
    | MIN | MINUTE | MINUTES | MM | MMAP | MODEL | MODELS | MODIFY | MONTH
    | MONTHS | MOVE | MOVES | MS | MUTATION
    | N_KW | NAME | NAMED | NANOSECOND | NANOSECONDS | NATIONAL | NATURAL | NEW
    | NEXT | NULL_KW
    | NO | NO_PASSWORD | NONE | NOTIFY | NS | NULLS
    | SSH_KEY
    | OBJECT | OFFSET | ONLY | OPTIMIZE | OPTION | OR | ORDER | OUTER | OUTFILE | OVER
    | OVERRIDABLE | OVERRIDE
    | PAGE | PAIMON | PARALLEL | PARQUET | PART | PARTIAL | PARTITION | PARTITIONS | PARTS | PASTE | PATCHES
    | PLAINTEXT_PASSWORD
    | PATH | PAUSE | PERIODIC | PERMANENTLY | PERMISSIVE | PERSISTENT
    | PIPELINE | PLACING | PLAN | POINT | POLICIES | POLICY | POLYGON | POPULATE | POSTINGS | PRECEDING
    | PREWHERE
    | PRECISION | PREFIX | PREPARE | PREWARM | PRIMARY | PRIORITY | PRIVILEGES
    | PROCESSLIST | PROFILE | PROFILES | PROJECTION | PROJECTIONS | PROTOBUF | PROTOCOL | PULL | PULLING
    | PURGE
    | Q_KW | QQ | QUARTER | QUARTERS | QUERIES | QUERY | QUEUE | QUEUES | QUOTA | QUOTAS
    | RANDOMIZE | RANDOMIZED | RANGE | RANGES | READ | READONLY | READY | REALM | RECENT | REGEXP
    | RIGHT
    | ROLLUP | CUBE | RECURSIVE
    | RECOMPRESS | RECONNECT | REDUCE | REFERENCES | REFRESH | RELOAD | REMOVE
    | RENAME | REPLACE | REPLICA | REPLICAS | REPLICATED | REPLICATION | RESERVATION | RESET
    | RESOURCE | RESPECT | RESTART | RESTORE | RESTRICT | RESTRICTIVE | RESUME
    | RETURNING | RETURNS | REVOKE | REWRITE | ROLE | ROLES | ROLLBACK | ROW | ROWS | RUN | RUNNER
    | S_KW | S3 | SALT | SAMPLE | SAMPLES | SAN | SCHEDULE | SCHEMA | SCHEME | SEMI | SET
    | SQL_TSI_NANOSECOND | SQL_TSI_MICROSECOND | SQL_TSI_MILLISECOND
    | SQL_TSI_SECOND | SQL_TSI_MINUTE | SQL_TSI_HOUR
    | SQL_TSI_DAY | SQL_TSI_WEEK | SQL_TSI_MONTH | SQL_TSI_QUARTER | SQL_TSI_YEAR
    | SCRAM_SHA256_HASH | SCRAM_SHA256_PASSWORD | SECOND | SECONDS
    | SECURITY | SENDS | SEQUENTIAL | SERIES | SERVER | SETS | SETTING | SETTINGS
    | SHA256_HASH | SHA256_PASSWORD
    | SHARD | SHARED | SHOW | SHUTDOWN | SIGNED | SIMILAR | SIMILARITY | SIMPLE | SKIP_KW
    | SNAPSHOT | SOURCE | SPATIAL | SQL | SS | STALENESS | START | STATISTICS
    | STDOUT | STEP | STOP | STORAGE | STREAM | STRICT | SUBPARTITION | SUBPARTITIONS
    | SUSPEND | SYNC | SYNTAX | SYSTEM
    | TABLE | TABLES | TAG | TAGS | TEMPORARY | TEST | TEXT | THAN | THREAD
    | TIES | TIME | TIMEOUT | TIMESTAMP | TIMEZONE_HOUR | TIMEZONE_MINUTE | TO | TOKEN | TOKENS | TOP | TOTALS | TRACING | TRACKING
    | TRAILING | TRANSACTION | TREE | TRIGGER | TRUNCATE | TTL | TYPE | TYPEOF
    | UNBOUNDED | UNCOMPRESSED | UNDROP | UNFREEZE | UNION | UNIQUE | UNKNOWN | UNLOAD
    | UNLOCK | UNORDERED | UNREADY | UNSET | UNSIGNED | UNTIL | UPDATE | URL | USER | USERS
    | UUID
    | VALID | VALUES | VARYING | VECTOR | VIEW | VIEWS | VIRTUAL | VISIBLE
    | VOLUME
    | WAIT | WATCH | WATERMARK | WEEK | WEEKS | WHATIF | WINDOW | WK | WORKER | WORKLOAD
    | WRITABLE | WRITE | WW
    | YEAR | YEARS | YY | YYYY
    | ZKPATH | ZONE | ZOOKEEPER
    | AI | AMBER | CALL | GCS | HOP | NODE | PROCTIME | RESULT | SEGMENTS | SFTP | SHARDS
    | SUBSTRAIT | TAIL | TUMBLE | VORTEX | WAREHOUSE
    // Every keyword token has to be listed somewhere here (or in reservedKeyword),
    // otherwise the word cannot be used as a name: `SETTINGS base_backup = ...`.
    | ALLOWED_LATENESS | BASE_BACKUP | CATALOG | CENTURY | CHANGEABLE_IN_READONLY
    | CLUSTER_HOST_IDS | DECADE | IS_OBJECT_ID | NO_AUTHENTICATION | PART_MOVE_TO_SHARD
    | SSL_CERTIFICATE | STRICTLY_ASCENDING | WASM | WITH_ITEMINDEX
    ;

// Compound identifier: dotted chain, each part is a simple identifier or a
// quoted identifier. Used for column references (a.b.c), database.table, etc.
compoundIdentifier
    : identifier (DOT (identifier | reservedKeyword))*   // any word may follow a dot: `ab.by`
    ;

// Qualified asterisk: table.* or db.table.* with optional COLUMNS-style
// transformers (EXCEPT, APPLY, REPLACE, RENAME).
qualifiedAsteriskExpr
    : identifier DOT (identifier DOT)? STAR columnsTransformer*
    ;

// Bare asterisk with optional transformers: `SELECT * EXCEPT (a) APPLY f`.
asteriskExpr
    : STAR columnsTransformer*
    ;

// Database-qualified name. Each side may also be a `{name:Identifier}` query
// parameter (ClickHouse test fixtures commonly parameterize DB names).
databaseAndTableName
    : nameOrParam (DOT nameOrParam)?
    ;

nameOrParam
    : identifier
    | queryParameter
    ;

// Function names can be bare identifiers only; ClickHouse does not use
// db-qualified function calls.
functionName
    : identifier
    ;

// =============================================================================
// Literals
// =============================================================================

literal
    : NULL_KW                       # literalNull
    | TRUE                          # literalTrue
    | FALSE                         # literalFalse
    | numberLiteral                 # literalNumber
    | STRING_LITERAL                # literalString
    | HEX_STRING_LITERAL            # literalHexString
    | BIN_STRING_LITERAL            # literalBinString
    | HEREDOC                       # literalHeredoc
    ;

// Number literal rule handles both integers and floats (NUMBER DOT NUMBER) —
// see the rationale in ClickHouseLexer.g4's header.
// NUMBER | NUMBER DOT | NUMBER DOT NUMBER — the trailing-dot form (`3.`) is
// a valid ClickHouse float.
// Float forms accepted: `1`, `1.`, `1.5`, and `.5` (the leading-dot form is
// unambiguous here because it is only tried as a primary expression, not as
// the continuation of an identifier chain).
numberLiteral
    : NUMBER (DOT NUMBER?)?
    | DOT NUMBER
    ;

// Signed numeric literal for contexts that want a single token-ish unit
// (enum element values, range boundaries, etc.).
signedNumberLiteral
    : (PLUS | MINUS)? numberLiteral
    ;

// =============================================================================
// Interval units (date parts). Used in INTERVAL, EXTRACT, Interval type, etc.
// =============================================================================

intervalUnit
    : NANOSECOND  | MICROSECOND  | MILLISECOND  | SECOND  | MINUTE  | HOUR
    | DAY         | WEEK         | MONTH        | QUARTER | YEAR
    | NANOSECONDS | MICROSECONDS | MILLISECONDS | SECONDS | MINUTES | HOURS
    | DAYS        | WEEKS        | MONTHS       | QUARTERS| YEARS
    | DECADE      | CENTURY      | MILLENNIUM
    | EPOCH       | DOW          | DOY          | ISODOW  | ISOYEAR
    | NS          | MCS          | MS           | SS      | MI       | HH
    | D_KW        | H_KW         | M_KW         | N_KW    | Q_KW     | S_KW
    | WK          | MM           | QQ           | YY      | YYYY     | DD
    | SQL_TSI_NANOSECOND | SQL_TSI_MICROSECOND | SQL_TSI_MILLISECOND
    | SQL_TSI_SECOND | SQL_TSI_MINUTE | SQL_TSI_HOUR
    | SQL_TSI_DAY    | SQL_TSI_WEEK   | SQL_TSI_MONTH
    | SQL_TSI_QUARTER | SQL_TSI_YEAR
    ;

// =============================================================================
// Data types (ParserDataType.cpp)
// =============================================================================

dataType
    : nationalType                                                  # dtNational
    | sizedCharType                                                 # dtSizedChar
    | doublePrecisionType                                           # dtDouble
    | intervalType                                                  # dtInterval
    | typeName LPAREN NUMBER? RPAREN (SIGNED | UNSIGNED)?           # dtIntMySQL
    | typeName (SIGNED | UNSIGNED)                                  # dtIntSignedUnsigned
    | typeName LPAREN dataTypeArgList? RPAREN                       # dtParametric
    | typeName                                                      # dtSimple
    ;

// Bare type name; since ARRAY/DATE/TIMESTAMP/UUID/TIME are in the
// nonReservedKeyword set, `identifier` already covers them here.
typeName
    : identifier
    ;

// SQL-standard compatibility shapes handled specially in ParserDataType.cpp.
nationalType
    : NATIONAL (CHARACTER | CHAR) (LARGE OBJECT | VARYING)? (LPAREN NUMBER RPAREN)?
    ;

sizedCharType
    : (BINARY | CHARACTER | CHAR | identifier) (LARGE OBJECT | VARYING) (LPAREN NUMBER RPAREN)?
    | (BINARY | CHARACTER | CHAR) (LPAREN NUMBER RPAREN)?
    ;

doublePrecisionType
    : typeName PRECISION (LPAREN NUMBER (COMMA NUMBER)? RPAREN)?
    ;  // matches DOUBLE PRECISION etc.; the name stays permissive to mirror
       // ParserDataType.cpp's text-based DOUBLE check.

intervalType
    : INTERVAL intervalUnit
    ;

dataTypeArgList
    : dataTypeArg (COMMA dataTypeArg)* COMMA?
    ;

// Data-type argument alternatives are loosely specified to cover the union of
// shapes ParserDataType.cpp accepts across type families (Enum, Tuple, Nested,
// JSON, Dynamic, AggregateFunction, Decimal, FixedString, DateTime64, ...).
// Order matters: more specific alternatives first.
dataTypeArg
    : SKIP_KW REGEXP STRING_LITERAL                   # dtaSkipRegexp
    | SKIP_KW compoundIdentifier                      # dtaSkipPath
    | enumElement                                     # dtaEnum
    | identifier EQ (signedNumberLiteral | STRING_LITERAL)  # dtaNamedParam
    | compoundIdentifier dataType                     # dtaPathWithType
    | identifier dataType                             # dtaNameAndType
    // JSON lazy type hint `SHARED some.path Type`. Listed after the plain-path
    // forms: `shared DOUBLE PRECISION` is the path `shared`, as upstream decides.
    | SHARED compoundIdentifier dataType              # dtaSharedPathWithType
    | functionCall                                    # dtaFuncCall
    | dataType                                        # dtaNestedType
    | signedNumberLiteral                             # dtaNumber
    | STRING_LITERAL                                  # dtaString
    | compoundIdentifier                              # dtaIdent
    ;

// Enum element name is a string literal; ClickHouse also accepts the binary
// and hex string-literal forms (b'...' / x'...') as the element name.
enumElement
    : (STRING_LITERAL | BIN_STRING_LITERAL | HEX_STRING_LITERAL) EQ (PLUS | MINUS)? NUMBER
    ;

// =============================================================================
// Expressions — the operator precedence ladder
// (ExpressionListParsers.cpp:2972–3022)
// =============================================================================

expr
    : primaryExpr                                                                   # eePrimary
    | expr LBRACKET expr? RBRACKET                                                  # eeArrayElement     // (14) — `[]` allowed for JSON-style unwrap
    | expr DOT (MINUS? NUMBER | identifier (LPAREN functionArgList? RPAREN)? | STAR | CARET identifier | AT identifier | COLON dataType)  # eeTupleElement   // (14) JSON subcolumn forms included; negative idx via `.-N`
    | expr DOUBLE_COLON dataType                                                    # eeCastOp           // (14)
    | (PLUS | MINUS) expr                                                           # eeUnaryMinus       // (13) — unary +/-
    | expr (STAR | SLASH | PERCENT | MOD | DIV) expr                                # eeMul              // (12)
    | expr (PLUS | MINUS) expr                                                      # eeAdd              // (11)
    | expr CONCAT expr                                                              # eeConcat           // (10)
    | expr IS NOT? NULL_KW                                                          # eeIsNull           // (6)
    | expr IS NOT? (TRUE | FALSE | UNKNOWN)                                         # eeIsBool           // (6) — IS [NOT] TRUE/FALSE/UNKNOWN
    | expr IS NOT? DISTINCT FROM expr                                               # eeDistinctFrom     // (6)
    | expr GLOBAL? NOT? IN expr                                                     # eeIn               // (9)
    | expr NOT? (LIKE | ILIKE) expr ESCAPE STRING_LITERAL                           # eeLikeEscape       // (9) — `s LIKE p ESCAPE '!'`
    | expr NOT? (LIKE | ILIKE | REGEXP | MATCH) expr                                # eeLike             // (9)
    | expr NOT? SIMILAR TO expr (ESCAPE STRING_LITERAL)?                            # eeSimilarTo        // (9) — SQL-standard regex match
    | expr (EQ | NE | LE | GE | LT | GT | SPACESHIP) (ANY | ALL | SOME)? expr       # eeCompare          // (9)
    | expr PIPE expr                                                                # eeCompose          // (8) — `f(_) | g(_)` function composition
    | expr NOT? BETWEEN expr AND expr                                               # eeBetween          // (7)
    | NOT expr                                                                      # eeNot              // (5)
    | expr AND expr                                                                 # eeAnd              // (4)
    | expr OR expr                                                                  # eeOr               // (3)
    | expr QUESTION expr COLON expr                                                 # eeTernary          // (2–3)
    | <assoc=right> expr ARROW expr                                                 # eeLambda           // (1)
    ;

// Primary (atom) expressions — literals, identifiers, function calls, etc.
primaryExpr
    : literal                                                   # peLiteral
    | caseExpr                                                  # peCase
    | castFunction                                              # peCast
    | extractFunction                                           # peExtract
    | intervalExpr                                              # peInterval
    | substringFunction                                         # peSubstring
    | trimFunction                                              # peTrim
    | positionFunction                                          # pePosition
    | overlayFunction                                           # peOverlay
    | columnsMatcher                                            # peColumnsMatcher
    | qualifiedAsteriskExpr                                     # peQualifiedAsterisk
    | asteriskExpr                                              # peAsterisk
    | functionCall                                              # peFunctionCall
    | queryParameter                                            # peQueryParam
    | LPAREN arrayElementExpr COMMA (arrayElementExpr (COMMA arrayElementExpr)*)? COMMA? RPAREN  # peTuple   // includes 1-element (x,)
    | LPAREN expr AS identifier RPAREN                          # peParenAliased
    | LPAREN expr RPAREN                                        # peParen
    // After the expression forms: `(from IN (1))` is both a column named `from`
    // and the FROM-first subquery `(FROM in(1))`; upstream reads the column,
    // and ANTLR resolves a true ambiguity to the lowest alternative.
    | LPAREN selectSubquery RPAREN                              # peSubquery
    | LPAREN RPAREN                                             # peEmptyTuple
    | DOUBLE_AT identifier (DOT identifier)*                    # peMysqlGlobal   // @@session.foo
    | AT identifier                                             # peMysqlSession  // @user-variable
    | LBRACKET (arrayElementExpr (COMMA arrayElementExpr)* COMMA?)? RBRACKET # peArray
    | (DATE | TIME | TIMESTAMP) STRING_LITERAL                  # peTypedLiteral // SQL-standard typed date/time literal
    | LBRACE (mapElement (COMMA mapElement)* COMMA?)? RBRACE    # peMap
    | compoundIdentifier                                        # peIdentifier
    // `case` is a column when no CASE expression follows (`SELECT fn, case`);
    // upstream tries ParserCase first and falls back to the identifier.
    | CASE                                                      # peCaseIdentifier
    ;

// Subquery shape allowed in primary expressions. Accepts either a SELECT
// (possibly with UNION/INTERSECT/EXCEPT) or a bare expression list for
// cases like `(1, 2, 3)` which `peTuple` also matches — the parser prefers
// `selectUnion` when it starts with WITH/SELECT tokens.
selectSubquery
    : selectUnion
    | explainStatement                         // (EXPLAIN PLAN ... SELECT ...) is a valid subquery shape
    ;

mapElement
    : expr COLON expr
    ;

// Array element with optional inline alias (`[x AS a, y AS b]`). ClickHouse
// assigns the alias as the tuple-field name when the array is later treated
// as a named tuple.
arrayElementExpr
    : expr (AS identifier)?
    ;

// {name:Type} query parameter substitution.
queryParameter
    : LBRACE identifier COLON dataType RBRACE
    ;

// ---- CASE --------------------------------------------------------------------

caseExpr
    : CASE expr? caseWhen+ caseElse? END
    ;
// Inline AS-aliases after THEN/ELSE are legal in ClickHouse and reachable
// from outer expressions.
caseWhen : WHEN expr THEN expr (AS identifier)? ;
caseElse : ELSE expr (AS identifier)? ;

// ---- CAST --------------------------------------------------------------------

castFunction
    : CAST LPAREN expr (AS? identifier)? AS dataType RPAREN                       // CAST(x AS Type) and CAST(x alias AS Type)
    | CAST LPAREN expr (AS? identifier)? COMMA expr (AS? identifier)? RPAREN      // CAST(x, 'Type') and with optional aliases
    ;

// ---- EXTRACT -----------------------------------------------------------------

extractFunction
    : EXTRACT LPAREN intervalUnit FROM expr RPAREN
    ;

// ---- INTERVAL expression -----------------------------------------------------

intervalExpr
    : INTERVAL STRING_LITERAL (AS identifier)? (intervalUnit (TO intervalUnit)?)?
    | INTERVAL expr intervalUnit
    ;

// ---- SQL-standard string functions -------------------------------------------
// These forms use keyword-separated argument lists instead of comma-separated.

substringFunction
    : identifier LPAREN expr (AS? identifier)? FROM expr (AS? identifier)? (FOR expr (AS? identifier)?)? RPAREN
    ;

trimFunction
    : identifier LPAREN (LEADING | TRAILING | BOTH)? (expr (AS? identifier)?)? FROM expr (AS? identifier)? RPAREN
    ;

positionFunction
    : identifier LPAREN expr IN expr RPAREN
    ;

overlayFunction
    : identifier LPAREN expr PLACING expr FROM expr (FOR expr)? RPAREN
    ;

// ---- Function calls, window, filter, nulls -----------------------------------

// Split into parametric (two paren pairs, e.g. `quantile(0.5)(x)`) and
// regular (one pair). Keeping the parametric form as a separate alternative
// avoids ANTLR's greedy prediction committing to the optional first parens
// when only a single-pair call is actually present.
functionCall
    : functionName LPAREN functionArgList? RPAREN LPAREN (DISTINCT | ALL)? functionArgList? RPAREN
        filterClause? nullsAction? overClause?                              # parametricFunctionCall
    | functionName LPAREN (DISTINCT | ALL)? functionArgList? RPAREN
        filterClause? nullsAction? overClause?                              # regularFunctionCall
    ;

functionArgList
    : functionArg (COMMA functionArg)* COMMA?
    ;

// Named arguments (a=>b), SETTINGS k=v pairs (accepted by many table/aggregate
// functions), nested SELECTs (e.g. `view(SELECT ...)`), and plain expressions —
// with an optional inline alias.
functionArg
    : identifier ARROW expr
    | SETTINGS settingAssignment (COMMA settingAssignment)*
    | selectUnion
    | expr (AS? identifier)?
    ;

filterClause
    : FILTER LPAREN WHERE expr RPAREN
    ;

nullsAction
    : (RESPECT | IGNORE) NULLS
    ;

overClause
    : OVER (identifier | windowDefinition)
    ;

windowDefinition
    : LPAREN windowDefinitionElements? RPAREN
    ;

windowDefinitionElements
    : identifier?
      (PARTITION BY expr (AS identifier)? (COMMA expr (AS identifier)?)*)?
      (ORDER BY orderByElement (COMMA orderByElement)*)?
      windowFrame?
    ;

windowFrame
    : frameType BETWEEN frameBound AND frameBound
    | frameType frameBound
    ;

frameType
    : ROWS | RANGE | GROUPS
    ;

frameBound
    : UNBOUNDED PRECEDING
    | UNBOUNDED FOLLOWING
    | CURRENT ROW
    | expr PRECEDING
    | expr FOLLOWING
    ;

orderByElement
    : expr (AS identifier)?
           (ASC | DESC | ASCENDING | DESCENDING)?
           (NULLS (FIRST | LAST))?
           (COLLATE STRING_LITERAL)?
           withFillSpec?
    ;

withFillSpec
    : WITH FILL (FROM expr)? (TO expr)? (STEP expr)? (STALENESS expr)?
    ;

// ---- COLUMNS matcher + transformers ------------------------------------------

columnsMatcher
    : (databaseAndTableName DOT)? COLUMNS LPAREN columnsMatcherBody RPAREN columnsTransformer*
    ;

columnsMatcherBody
    : STRING_LITERAL
    | compoundIdentifier (COMMA compoundIdentifier)*
    ;

columnsTransformer
    : APPLY LPAREN (functionName (LPAREN functionArgList? RPAREN)? | expr) (COMMA STRING_LITERAL)? RPAREN (AS identifier)?  // `, 'prefix_'` names the results
    | APPLY functionName (LPAREN functionArgList? RPAREN)? (AS identifier)?  // no outer parens
    | EXCEPT STRICT? LPAREN identifier (COMMA identifier)* RPAREN
    | EXCEPT STRICT? LPAREN STRING_LITERAL RPAREN
    | EXCEPT STRICT? STRING_LITERAL                    // single regex literal, no parens
    | EXCEPT STRICT? identifier                        // single column, no parens
    | REPLACE STRICT? LPAREN columnsReplaceItem (COMMA columnsReplaceItem)* RPAREN
    | REPLACE STRICT? columnsReplaceItem               // single item, no parens
    | RENAME LPAREN columnsRenameItem (COMMA columnsRenameItem)* RPAREN
    ;

columnsReplaceItem
    : expr AS identifier
    ;

columnsRenameItem
    : identifier AS identifier
    ;

// =============================================================================
// SELECT (ParserSelectQuery.cpp, ParserSelectWithUnionQuery.cpp)
// =============================================================================

selectUnion
    : selectElement (selectUnionOp selectElement)* pipeOperator* (settingsClause | outfileClause | formatClause)*
    ;

selectUnionOp
    : UNION (DISTINCT | ALL)?
    | INTERSECT (DISTINCT | ALL)?
    | EXCEPT (DISTINCT | ALL)?
    ;

selectElement
    : LPAREN selectUnion RPAREN
    | selectQuery
    ;

// A query may start with its FROM clause, and then SELECT may be omitted
// (`FROM t WHERE x` means `SELECT * FROM t WHERE x`).
selectQuery
    : withClause?
      ( FROM tableExpression (COMMA tableExpression)* (SELECT selectHead)?
      | SELECT selectHead (FROM tableExpression (COMMA tableExpression)*)?
      )
      (PREWHERE expr (AS identifier)?)?
      (WHERE expr (AS identifier)?)?
      groupByClause?
      (HAVING expr (AS identifier)?)?
      windowClause?
      (QUALIFY expr)?
      (orderByClause | SHUFFLE)?        // SHUFFLE replaces ORDER BY (random row order)
      limitByClause?
      limitClause?
      offsetFetchClause?
      (settingsClause | outfileClause | formatClause)*
    ;

selectHead
    : (ALL | DISTINCT (ON LPAREN expr (COMMA expr)* RPAREN)?)?
      (TOP (LPAREN NUMBER RPAREN | NUMBER) (WITH TIES)?)?
      selectItemList
    ;

// Pipe operators (ParserPipeOperators.cpp): each one wraps the query so far
// into `SELECT ... FROM (query)`. A set operation's operand list is written
// in parentheses upstream when another operator follows; accepted loosely here.
pipeOperator
    : PIPE_OP
      ( WHERE expr (AS identifier)?
      | SELECT DISTINCT? selectItemList
      | EXTEND selectItemList
      | SET identifier EQ expr (COMMA identifier EQ expr)*
      | DROP identifier (COMMA identifier)*
      | AS identifier
      | AGGREGATE selectItemList (GROUP BY selectItem (COMMA selectItem)*)?
      | DISTINCT
      | orderByClause
      | LIMIT expr (OFFSET expr)?
      | OFFSET expr
      | selectUnionOp selectElement (COMMA selectElement)*
      | joinElement+
      )
      settingsClause?
    ;

withClause
    : WITH RECURSIVE? withElement (COMMA withElement)* COMMA?
    ;

withElement
    : identifier cteKeyClause? AS MATERIALIZED? LPAREN selectSubquery RPAREN   # weSubquery
    | identifier LPAREN identifier (COMMA identifier)* RPAREN cteKeyClause?
        AS MATERIALIZED? LPAREN selectSubquery RPAREN                        # weSubqueryAliases
    | expr (AS identifier)?                                                  # weExprAlias
    ;

// `WITH RECURSIVE t USING KEY (k) AS (...)` (ParserWithElement.cpp).
cteKeyClause
    : USING KEY LPAREN identifier (COMMA identifier)* RPAREN
    ;

selectItemList
    : selectItem (COMMA selectItem)* COMMA?
    ;

selectItem
    : expr (AS (identifier | reservedKeyword) | implicitAlias)?
    ;

groupByClause
    : GROUP BY (ROLLUP | CUBE) LPAREN expr (COMMA expr)* RPAREN (WITH (ROLLUP | CUBE | TOTALS))*
    | GROUP BY (ROLLUP | CUBE)? groupByElement (COMMA groupByElement)* (WITH (ROLLUP | CUBE | TOTALS))*
    | GROUP BY GROUPING SETS LPAREN groupingSet (COMMA groupingSet)* RPAREN (WITH (ROLLUP | CUBE | TOTALS))*
    | GROUP BY ALL (WITH (ROLLUP | CUBE | TOTALS))*
    | (WITH (ROLLUP | CUBE | TOTALS))+                  // no GROUP BY, just trailing modifiers
    ;

// GROUP BY supports inline aliases for its expressions (`GROUP BY x AS alias`).
groupByElement
    : expr (AS identifier)?
    ;

groupingSet
    : LPAREN (expr (COMMA expr)*)? RPAREN
    | expr
    ;

windowClause
    : WINDOW windowDefinitionItem (COMMA windowDefinitionItem)*
    ;

windowDefinitionItem
    : identifier AS windowDefinition
    ;

orderByClause
    : ORDER BY ALL interpolateClause?
    | ORDER BY orderByElement (COMMA orderByElement)* interpolateClause?
    ;

interpolateClause
    : INTERPOLATE (LPAREN (interpolateElement (COMMA interpolateElement)*)? RPAREN)?
    ;

interpolateElement
    : identifier (AS expr)?
    ;

limitByClause
    : LIMIT expr (COMMA expr | OFFSET expr)? BY limitByElement (COMMA limitByElement)*
    ;

limitByElement
    : expr (AS identifier)?
    ;

limitClause
    : LIMIT expr (COMMA expr | OFFSET expr)? (WITH TIES)? limitRange?
    | LIMIT limitRange
    ;

// `AFTER start [ALL] [UNTIL end]` / `UNTIL end` (parseLimitRange in
// ParserSelectQuery.cpp). AFTER and UNTIL stay non-reserved: `LIMIT after`
// is still a count when no boundary expression follows.
limitRange
    : AFTER expr (AS identifier)? ALL? (UNTIL expr (AS identifier)?)?
    | UNTIL expr (AS identifier)?
    ;

offsetFetchClause
    : OFFSET expr (ROW | ROWS)? (FETCH (FIRST | NEXT) expr (ROW | ROWS) (ONLY | WITH TIES))?
    | FETCH (FIRST | NEXT) expr (ROW | ROWS) (ONLY | WITH TIES)
    ;

settingsClause
    : SETTINGS (LPAREN settingAssignment (COMMA settingAssignment)* RPAREN
               | settingAssignment (COMMA settingAssignment)*)
    ;

settingAssignment
    : settingName (EQ expr)?
    ;

// Upstream reads the name with ParserCompoundIdentifier, which accepts any
// bare word — reserved keywords included (`SETTINGS select = 'x', order = 'y'`).
settingName
    : identifier
    | reservedKeyword
    ;

// Reserved words (absent from nonReservedKeyword) that upstream still reads
// as a bare name where a name is required (ParserIdentifier/CompoundIdentifier).
reservedKeyword
    : ALTER | BETWEEN | BY | CASE | CREATE | CROSS | DELETE | DESCRIBE | DETACH
    | DROP | ELSE | FALSE | GLOBAL | GRANT | HAVING | INTERPOLATE | INTERSECT
    | IS | NOT | ON | QUALIFY | SELECT | SOME | THEN | TRUE | USE | USING
    | WHEN | WHERE | WITH
    ;

formatClause
    : FORMAT (identifier | NULL_KW)
    ;

outfileClause
    : INTO OUTFILE STRING_LITERAL (APPEND | TRUNCATE)?
        (COMPRESSION STRING_LITERAL (LEVEL NUMBER)?)?
    ;

// =============================================================================
// Tables in FROM: name / subquery / table function, with JOINs
// (ParserTablesInSelectQuery.cpp)
// =============================================================================

tableExpression
    : tableExpressionAtom joinElement*
    ;

joinElement
    : arrayJoinClause
    | crossJoinClause
    | pasteJoinClause
    | naturalJoinClause
    | joinKind JOIN LATERAL? tableExpressionAtom joinConstraint? sampleClause?   // LATERAL (subquery); otherwise `lateral` is a table name
    | COMMA tableExpressionAtom              // implicit CROSS JOIN via comma
    ;

arrayJoinClause
    : (INNER | LEFT)? ARRAY JOIN (arrayJoinItem (COMMA arrayJoinItem)*)?
    ;

arrayJoinItem
    : expr (AS identifier)?
    ;

crossJoinClause
    : GLOBAL? CROSS JOIN tableExpressionAtom
    ;

pasteJoinClause
    : PASTE JOIN tableExpressionAtom
    ;

naturalJoinClause
    : GLOBAL? NATURAL (LEFT OUTER? | RIGHT OUTER? | FULL OUTER? | INNER)? JOIN tableExpressionAtom joinConstraint?
    ;

joinKind
    : GLOBAL? (
          ANY | ALL | ASOF
        | SEMI | ANTI
        | (INNER | LEFT OUTER? | RIGHT OUTER? | FULL OUTER?)
        | (INNER | LEFT OUTER? | RIGHT OUTER? | FULL OUTER?) (ANY | ALL | ASOF | SEMI | ANTI)
        | (ANY | ALL | ASOF | SEMI | ANTI) (LEFT OUTER? | RIGHT OUTER? | FULL OUTER? | INNER)
      )?
    ;

joinConstraint
    : ON expr
    | USING LPAREN usingItem (COMMA usingItem)* RPAREN
    | USING usingItem (COMMA usingItem)*
    | USING STAR                       // JOIN ... USING *
    ;

// Upstream reads USING as an expression list: columns, inline aliases
// (`USING (x AS y)`) and JSON subcolumns (`USING (j.a.:`UInt32`)`).
usingItem
    : expr (AS identifier)?
    ;

tableExpressionAtom
    : tableExpressionPrimary
        (AS (identifier | queryParameter | SELECT) | implicitAlias)?  // SELECT is a legal table alias only with explicit AS
        (LPAREN identifier (COMMA identifier)* RPAREN)?   // column-name alias list
        (FINAL)?
        sampleClause?
        streamClause?
    ;

// ParserStreamSettings.cpp. A bare `STREAM` is also a legal alias, which the
// alias alternative above wins; acceptance is identical either way.
streamClause
    : STREAM BOUNDED? UNORDERED? (CURSOR cursorObject | TAIL)?
        ((WATERMARK FOR identifier AS expr | PROCTIME) (IDLE TIMEOUT streamInterval)?)?
        (TUMBLE streamInterval | HOP streamInterval EVERY streamInterval)?
    ;

streamInterval
    : INTERVAL? NUMBER intervalUnit
    ;

// Nested `{'key': int | {...}, ...}` object flattened into dotted paths upstream.
cursorObject
    : LBRACE (STRING_LITERAL COLON (NUMBER | cursorObject) (COMMA STRING_LITERAL COLON (NUMBER | cursorObject))*)? RBRACE
    ;

tableExpressionPrimary
    : databaseAndTableName
    | tableFunctionCall
    | LPAREN selectSubquery RPAREN      // (SELECT ...) and (EXPLAIN ... SELECT ...)
    | LPAREN tableExpression RPAREN     // grouped table expression for joins
    | LPAREN VALUES (valuesRow (COMMA valuesRow)* COMMA?)? RPAREN  // (VALUES ...) table constructor
    ;

tableFunctionCall
    : identifier LPAREN functionArgList? RPAREN settingsClause?
    ;

sampleClause
    : SAMPLE sampleRatio (OFFSET sampleRatio)?
    ;

sampleRatio
    : signedNumberLiteral (SLASH signedNumberLiteral)?
    ;

// =============================================================================
// INSERT (ParserInsertQuery.cpp)
// =============================================================================

insertStatement
    : withClause? INSERT INTO (TABLE? FUNCTION | TABLE)? insertTarget insertColumns?
        returningClause?
        partitionByClause?
        settingsClause?
        insertBody
    ;

insertTarget
    : databaseAndTableName
    | tableFunctionCall
    ;

insertColumns
    : LPAREN identifier (COMMA identifier)* RPAREN
    ;

// `RETURNING (SELECT ...)` runs a query over the inserted rows. Upstream reads
// it before the data, since everything after VALUES/FORMAT is data.
returningClause
    : RETURNING LPAREN selectUnion RPAREN
    ;

partitionByClause
    : PARTITION BY expr
    ;

insertBody
    : VALUES (valuesItem (COMMA? valuesItem)* COMMA?)? # ibValues
    | selectUnion (FORMAT identifier formatDataTail)?  # ibSelect   // inline data only for `... FROM input() FORMAT f <data>`
    | FORMAT identifier formatDataTail                  # ibFormatOnly
    | FROM INFILE STRING_LITERAL (COMPRESSION STRING_LITERAL)? settingsClause?
        ( FORMAT identifier formatDataTail
        | selectUnion (FORMAT identifier formatDataTail)?
        )?                                              # ibFromInfile
    ;

// Anything after `... FORMAT <name>` is raw data for the named format; we
// consume every remaining token so the parser doesn't trip on it. Data never
// starts with `;`: upstream rejects that for inline-data INSERTs, and for
// `INSERT ... SELECT ... FORMAT f;` (no input()) the `;` ends the statement,
// which also keeps `EXPLAIN ... INSERT ... FORMAT f;` from eating the file.
formatDataTail
    : ( ~(EOF | SEMICOLON) ( ~EOF )* )?
    ;

valuesRow
    : LPAREN (expr (COMMA expr)* COMMA?)? RPAREN
    ;

// The Values format, not the SQL parser, validates the rows, so a bare
// literal (`VALUES 1`) still parses upstream and fails only at execution.
valuesItem
    : valuesRow
    | literal
    ;

// =============================================================================
// UPDATE / DELETE (ParserUpdateQuery.cpp, ParserDeleteQuery.cpp) — lightweight
// =============================================================================

updateStatement
    : UPDATE databaseAndTableName onCluster?
        SET assignmentList
        (IN PARTITION partitionKey)?
        WHERE expr
        settingsClause?
    ;

assignmentList
    : assignment (COMMA assignment)*
    ;

assignment
    : identifier EQ expr
    ;

deleteStatement
    : DELETE FROM databaseAndTableName onCluster?
        (IN PARTITION partitionKey)?
        WHERE expr
        settingsClause?
    ;

onCluster
    : ON CLUSTER (identifier | STRING_LITERAL)
    ;

// =============================================================================
// USE / SET / Transaction control
// =============================================================================

useStatement
    : USE DATABASE? nameOrParam
    ;

setStatement
    : SET settingAssignment (COMMA settingAssignment)*
    | SET TRANSACTION SNAPSHOT expr
    | SET transactionIsoLevel
    | SET TIME ZONE EQ? STRING_LITERAL
    ;

transactionIsoLevel
    : TRANSACTION identifier
    ;

transactionStatement
    : BEGIN TRANSACTION?
    | START TRANSACTION
    | COMMIT
    | ROLLBACK
    ;

// =============================================================================
// CREATE (ParserCreateQuery.cpp, ParserCreateIndexQuery.cpp, ...)
// =============================================================================

createStatement
    : createTable
    | createView
    | createDatabase
    | createDictionary
    | createIndex
    | createHypothetical
    | createIcebergWarehouse
    ;

createOrReplace
    : CREATE (OR REPLACE)?
    | REPLACE
    | ATTACH
    ;

ifNotExists : IF NOT EXISTS ;

createTable
    : createOrReplace TEMPORARY? TABLE ifNotExists?
        databaseAndTableName uuidClause? onCluster?
        tableBody?
        (engineClause | sqlSecurity | asSelect | commentClause | settingsClause | formatClause)*
    ;

uuidClause
    : UUID STRING_LITERAL
    ;

asSelect
    : AS selectUnion
    | AS tableFunctionCall                         // CREATE TABLE t AS remote(...)
    | AS databaseAndTableName                      // CREATE ... AS other_table
    | CLONE AS databaseAndTableName                // REPLACE TABLE t CLONE AS src
    | EMPTY AS selectUnion
    | POPULATE AS? selectUnion
    ;

tableBody
    : LPAREN tableElement (COMMA tableElement)* COMMA? RPAREN
    ;

tableElement
    : columnDeclaration
    | codecDeclaration
    | indexDeclaration
    | constraintDeclaration
    | projectionDeclaration
    | primaryKeyDeclaration
    | foreignKeyDeclaration
    | tableStatistics
    ;

columnDeclaration
    : compoundIdentifier dataType?
        (nullableClause
         | defaultClause
         | codecClause
         | ttlClause
         | statisticsClause
         | commentClause
         | primaryKeyMarker
         | columnSettingsClause
         | columnCompatAttr
        )*
    ;

// `CODEC col.sub (codecs)` sets the codec of a column or subcolumn
// (ParserCodecDeclaration). Upstream reads an undotted `codec Nullable(String)`
// as a column unless the parentheses name known codecs; the grammar cannot
// see codec names, so that ambiguity resolves to columnDeclaration.
codecDeclaration
    : CODEC compoundIdentifier LPAREN codecArg (COMMA codecArg)* RPAREN
    ;

// MySQL-compat column attributes that ClickHouse's parser tolerates
// (and may either ignore or treat as syntax errors at the analysis stage).
columnCompatAttr
    : AUTO_INCREMENT
    | COLLATE (STRING_LITERAL | identifier)
    | UNIQUE KEY?
    ;

// Per-column SETTINGS(...) clause (used by MergeTree column-level tuning).
columnSettingsClause
    : SETTINGS LPAREN settingAssignment (COMMA settingAssignment)* RPAREN
    ;

nullableClause
    : NOT NULL_KW
    | NULL_KW
    ;

defaultClause
    : (DEFAULT | MATERIALIZED | ALIAS) expr
    | EPHEMERAL expr?                              // EPHEMERAL may omit the expression
    ;

codecClause
    : CODEC LPAREN codecArg (COMMA codecArg)* RPAREN
    ;

codecArg
    : identifier (LPAREN functionArgList? RPAREN)?
    ;

ttlClause
    : TTL ttlElement (COMMA ttlElement)*
    ;

ttlElement
    : expr ttlAction? (WHERE expr)? (SETTINGS LPAREN settingAssignment (COMMA settingAssignment)* RPAREN)?
    ;

ttlAction
    : DELETE
    | TO DISK ifExists? STRING_LITERAL
    | TO VOLUME ifExists? STRING_LITERAL
    | GROUP BY expr (COMMA expr)* (SET assignmentList)?
    | RECOMPRESS CODEC LPAREN codecArg (COMMA codecArg)* RPAREN
    ;

statisticsClause
    : STATISTICS LPAREN identifier (COMMA identifier)* RPAREN
    ;

commentClause
    : COMMENT STRING_LITERAL
    ;

primaryKeyMarker
    : PRIMARY KEY
    ;

indexDeclaration
    : INDEX ifNotExists? (identifier | reservedKeyword) (LPAREN expr RPAREN | expr) (TYPE codecArg)? (GRANULARITY NUMBER)?
    ;

constraintDeclaration
    : CONSTRAINT identifier (CHECK | ASSUME) expr
    ;

projectionDeclaration
    : PROJECTION identifier projectionBody
    ;

projectionBody
    : (INDEX expr (COMMA expr)* TYPE codecArg)?  // PROJECTION p INDEX *, _part_offset TYPE t
      (LPAREN selectUnion RPAREN)?
      (WITH SETTINGS LPAREN settingAssignment (COMMA settingAssignment)* RPAREN)?
    ;

primaryKeyDeclaration
    : PRIMARY KEY expr
    | PRIMARY KEY LPAREN (expr (COMMA expr)*)? RPAREN
    ;

foreignKeyDeclaration
    : FOREIGN KEY LPAREN identifier (COMMA identifier)* RPAREN
        REFERENCES databaseAndTableName LPAREN identifier (COMMA identifier)* RPAREN
        (ON DELETE (RESTRICT | CASCADE | SET NULL_KW | SET DEFAULT | NO ACTION))?
        (ON UPDATE (RESTRICT | CASCADE | SET NULL_KW | SET DEFAULT | NO ACTION))?
    ;

tableStatistics
    : STATISTICS identifier (COMMA identifier)* TYPE codecArg (COMMA codecArg)*
    ;

// ENGINE declaration. Both the `ENGINE = <name>` head and the trailing option
// list (`ORDER BY`, `PARTITION BY`, ...) are independently optional — the
// reference parser accepts `CREATE TABLE t(...) ORDER BY k AS SELECT ...`
// without an explicit ENGINE.
engineClause
    : ENGINE EQ? identifier (LPAREN functionArgList? RPAREN)? engineOption*
    | engineOption+
    ;

engineOption
    : PARTITION BY expr
    | PRIMARY KEY expr
    | ORDER BY engineOrderBy
    | SAMPLE BY expr
    | TTL ttlElement (COMMA ttlElement)*
    | WATERMARK expr                              // window-view: ENGINE = Memory WATERMARK toIntervalSecond(5)
    | UNIQUE KEY (LPAREN expr (COMMA expr)* RPAREN | expr)
    | settingsClause
    | timeSeriesTarget
    ;

// TimeSeries engine inner targets (ParserViewTargets.cpp): each target keyword
// names an existing table, or defines the inner one by UUID, column list or
// storage. An inner storage is itself an engineClause, so a trailing target of
// the outer engine may be absorbed into it — accepted, but nested loosely.
timeSeriesTarget
    : (DATA | SAMPLES | TAGS | METRICS | METRIC FAMILIES | RECENT SAMPLES | TIME RANGES)
      ( INNER UUID STRING_LITERAL
      | INNER COLUMNS tableBody
      | INNER? engineClause
      | databaseAndTableName
      )
    ;

engineOrderBy
    : engineOrderByExpr
    | LPAREN (engineOrderByExpr (COMMA engineOrderByExpr)*)? RPAREN
    ;

// Engine-level ORDER BY can annotate each expression with ASC/DESC for
// reverse primary keys.
engineOrderByExpr
    : expr (ASC | DESC)?
    ;

// --- CREATE VIEW variants -----------------------------------------------------

createView
    : createOrReplace TEMPORARY? (MATERIALIZED | LIVE | WINDOW)? VIEW ifNotExists?
        databaseAndTableName uuidClause? onCluster?
        (viewTargets | refreshStrategy)*
        tableBody?
        engineClause?
        sqlSecurity?
        asSelect
        commentClause?
    ;

viewTargets
    : TO databaseAndTableName tableBody? (INNER engineClause)?
    | TO INNER UUID STRING_LITERAL tableBody?
    | INNER engineClause
    ;

refreshStrategy
    : REFRESH
      ( (EVERY | AFTER) expr intervalUnit?
        (OFFSET expr intervalUnit?)?
        (RANDOMIZE FOR expr intervalUnit?)?
        (DEPENDS ON refreshDependsList)?
      | DEPENDS ON refreshDependsList   // shorthand for AFTER 0 SECOND DEPENDS ON
      )
      settingsClause?                   // refresh SETTINGS come before APPEND upstream
      (APPEND INCREMENTAL?)?
      (TO databaseAndTableName)?
      settingsClause?
    ;

refreshDependsList
    : databaseAndTableName (COMMA databaseAndTableName)*
    ;

sqlSecurity
    : sqlSecurityType definerClause?
    | definerClause sqlSecurityType?
    ;

sqlSecurityType
    : SQL SECURITY (DEFINER | INVOKER | NONE)
    ;

definerClause
    : DEFINER EQ? (identifier | STRING_LITERAL)
    ;

// --- CREATE DATABASE ----------------------------------------------------------

createDatabase
    : createOrReplace DATABASE ifNotExists?
        databaseAndTableName uuidClause? onCluster?
        engineClause?
        (commentClause | formatClause | settingsClause)*
    ;

// --- CREATE DICTIONARY --------------------------------------------------------

createDictionary
    : createOrReplace DICTIONARY ifNotExists?
        databaseAndTableName uuidClause? onCluster?
        LPAREN dictionaryAttribute (COMMA dictionaryAttribute)* COMMA? RPAREN
        (PRIMARY KEY (LPAREN expr (COMMA expr)* RPAREN | expr (COMMA expr)*))?
        dictionaryBodyClause*
        sqlSecurity?
        commentClause?
    ;

dictionaryAttribute
    : identifier dataType dictionaryAttributeOption*
    ;

dictionaryAttributeOption
    : DEFAULT expr
    | EXPRESSION expr
    | HIERARCHICAL
    | BIDIRECTIONAL
    | INJECTIVE
    | IS_OBJECT_ID
    ;

// SOURCE/LAYOUT/LIFETIME/RANGE/SETTINGS may appear in any order after the
// dictionary attribute list.
dictionaryBodyClause
    : SOURCE LPAREN sourceArg* RPAREN
    | LIFETIME LPAREN lifetimeArg RPAREN
    | LAYOUT LPAREN layoutArg RPAREN
    | RANGE LPAREN rangeArg RPAREN
    | settingsClause
    ;

// Dictionary SOURCE(...) / LAYOUT(...) args use whitespace-separated
// key/value and nested-section forms rather than a comma list.
sourceArg
    : identifier LPAREN sourceArg* RPAREN            // nested section: MYSQL(...)
    | identifier EQ expr
    | identifier expr                                 // HOST 'localhost'
    | identifier                                      // bare flag
    ;

lifetimeArg
    : NUMBER
    | MIN NUMBER MAX NUMBER
    | MAX NUMBER MIN NUMBER
    ;

layoutArg
    : identifier (LPAREN sourceArg* RPAREN)?
    ;

rangeArg
    : MIN identifier MAX identifier
    | MAX identifier MIN identifier
    ;

// --- CREATE INDEX -------------------------------------------------------------

createIndex
    : CREATE UNIQUE? INDEX ifNotExists? identifier onCluster? ON databaseAndTableName createIndexBody
    ;

createIndexBody
    : (LPAREN indexColumn (COMMA indexColumn)* RPAREN | expr)
        (TYPE codecArg)?
        (GRANULARITY NUMBER)?
    ;

// Session-scoped what-if objects read by EXPLAIN WHATIF (ParserHypotheticalObjectQuery.cpp).
createHypothetical
    : CREATE HYPOTHETICAL INDEX ifNotExists? identifier ON databaseAndTableName createIndexBody
    | CREATE HYPOTHETICAL PROJECTION ifNotExists? identifier ON databaseAndTableName projectionBody
    ;

// ParserIcebergWarehouseQueries.cpp
createIcebergWarehouse
    : CREATE ICEBERG WAREHOUSE ifNotExists? identifier
        SETTINGS settingAssignment (COMMA settingAssignment)*
    ;

indexColumn
    : expr (ASC | ASCENDING | DESC | DESCENDING)?
    ;

// =============================================================================
// ALTER (ParserAlterQuery.cpp)
// =============================================================================

alterStatement
    : ALTER (TABLE | TEMPORARY TABLE | DATABASE | USER | ROLE | QUOTA | POLICY | SETTINGS PROFILE)?
        databaseAndTableName onCluster?
        alterCommand (COMMA alterCommand)*
        (settingsClause | formatClause)*
    ;

alterCommand
    : alterColumn
    | alterIndex
    | alterProjection
    | alterConstraint
    | alterStatistics
    | alterTableLevel
    | alterPartition
    | alterMutation
    | alterCleanup
    | LPAREN alterCommand RPAREN
    ;

alterColumn
    : ADD COLUMN ifNotExists? columnDeclaration (AFTER compoundIdentifier | FIRST)?
    | DROP COLUMN ifExists? compoundIdentifier
    | CLEAR COLUMN ifExists? compoundIdentifier (IN PARTITION partitionKey)?
    | RENAME COLUMN ifExists? compoundIdentifier TO compoundIdentifier
    | COMMENT COLUMN ifExists? compoundIdentifier STRING_LITERAL
    | MATERIALIZE COLUMN compoundIdentifier (IN PARTITION partitionKey)?
    | (MODIFY | ALTER) COLUMN ifExists? columnDeclaration (AFTER compoundIdentifier | FIRST)?
    | (MODIFY | ALTER) COLUMN ifExists? compoundIdentifier TYPE dataType
    | (MODIFY | ALTER) COLUMN ifExists? compoundIdentifier REMOVE (DEFAULT | MATERIALIZED | ALIAS | CODEC | COMMENT | TTL | SETTINGS)
    | (MODIFY | ALTER) COLUMN ifExists? compoundIdentifier RESET SETTING identifier (COMMA identifier)*
    | (MODIFY | ALTER) COLUMN ifExists? compoundIdentifier MODIFY SETTING settingAssignment (COMMA settingAssignment)*
    | (MODIFY | ALTER) COLUMN ifExists? compoundIdentifier ADD ENUM VALUES LPAREN addedEnumValue (COMMA addedEnumValue)* RPAREN
    ;

// Without a number, the next free one is assigned.
addedEnumValue
    : enumElement
    | STRING_LITERAL | BIN_STRING_LITERAL | HEX_STRING_LITERAL
    ;

ifExists : IF EXISTS ;

alterIndex
    : ADD indexDeclaration (AFTER identifier | FIRST)?
    | DROP INDEX ifExists? identifier
    | CLEAR INDEX ifExists? identifier (IN PARTITION partitionKey)?
    | MATERIALIZE INDEX identifier (IN PARTITION partitionKey)?
    ;

alterProjection
    : ADD PROJECTION ifNotExists? identifier projectionBody
        (AFTER identifier | FIRST)?
    | MODIFY PROJECTION ifExists? identifier LPAREN selectUnion RPAREN
        (WITH SETTINGS LPAREN settingAssignment (COMMA settingAssignment)* RPAREN)?
    | DROP PROJECTION ifExists? identifier
    | CLEAR PROJECTION ifExists? identifier (IN PARTITION partitionKey)?
    | MATERIALIZE PROJECTION ifExists? identifier (IN PARTITION partitionKey)?
    ;

alterConstraint
    : ADD CONSTRAINT ifNotExists? identifier (CHECK | ASSUME) expr
    | MODIFY CONSTRAINT ifExists? identifier (CHECK | ASSUME) expr
    | DROP CONSTRAINT ifExists? identifier
    ;

alterStatistics
    : ADD STATISTICS ifNotExists? identifier (COMMA identifier)* TYPE codecArg (COMMA codecArg)*
    | DROP STATISTICS ifExists? identifier (COMMA identifier)*
    | (CLEAR | MATERIALIZE) STATISTICS (ALL | ifExists? identifier (COMMA identifier)* (IN PARTITION partitionKey)?)
    | MODIFY STATISTICS identifier (COMMA identifier)* TYPE codecArg (COMMA codecArg)*
    ;

alterTableLevel
    : MODIFY ORDER BY expr
    | MODIFY SAMPLE BY expr
    | REMOVE SAMPLE BY
    | MODIFY TTL ttlElement (COMMA ttlElement)*
    | REMOVE TTL
    | MATERIALIZE TTL (IN PARTITION partitionKey)?
    | MODIFY QUERY selectUnion
    | MODIFY refreshStrategy
    | MODIFY SETTING settingAssignment (COMMA settingAssignment)* (ON LOCAL GROUP)?
    | RESET SETTING identifier (COMMA identifier)* (ON LOCAL GROUP)?
    | MODIFY COMMENT STRING_LITERAL
    | MODIFY DATABASE COMMENT STRING_LITERAL
    | MODIFY sqlSecurity
    ;

alterPartition
    : ATTACH PARTITION (partitionKey | ALL) (FROM databaseAndTableName)?
    | ATTACH PART expr (FROM databaseAndTableName)?
    | DETACH PARTITION (partitionKey | ALL)
    | DETACH PART expr
    | DROP PARTITION (partitionKey | ALL)
    | DROP PART expr
    | DROP DETACHED PARTITION partitionKey
    | DROP DETACHED PART LIKE? expr
    | FORGET PARTITION partitionKey
    | MOVE PARTITION partitionKey (TO (DISK | VOLUME | TABLE | SHARD) expr)?
    | MOVE PART expr (TO (DISK | VOLUME | TABLE | SHARD) expr)?
    | REPLACE PARTITION partitionKey FROM databaseAndTableName
    | FREEZE (PARTITION partitionKey)? (WITH NAME STRING_LITERAL)?
    | UNFREEZE (PARTITION partitionKey)? (WITH NAME STRING_LITERAL)?
    | FETCH PARTITION partitionKey FROM STRING_LITERAL
    | FETCH PART expr FROM STRING_LITERAL
    ;

partitionKey
    : ID (STRING_LITERAL | queryParameter)
    | expr
    ;

alterMutation
    : UPDATE assignmentList (IN PARTITION partitionKey (COMMA partitionKey)*)? WHERE expr (IN PARTITION partitionKey)?
    | DELETE (IN PARTITION partitionKey (COMMA partitionKey)*)? WHERE expr (IN PARTITION partitionKey)?
    ;

alterCleanup
    : CLEANUP
    | APPLY PATCHES (IN PARTITION partitionKey)?
    | APPLY DELETED MASK (IN PARTITION partitionKey)?
    | REWRITE PARTS (IN PARTITION partitionKey)?
    | EXECUTE identifier (LPAREN functionArgList? RPAREN)?  // e.g. ALTER TABLE t EXECUTE expire_snapshots('...')
    ;

// =============================================================================
// DROP / UNDROP / RENAME / TRUNCATE
// =============================================================================

dropStatement
    : DROP TEMPORARY? (TABLE | VIEW | DICTIONARY | DATABASE) ifExists? (IF EMPTY)?
        databaseAndTableName (COMMA databaseAndTableName)* onCluster?
        (PERMANENTLY | NO DELAY | SYNC | ASYNC)?
        (settingsClause | formatClause)*
    | DROP INDEX ifExists? identifier onCluster? (ON databaseAndTableName)?
    | DROP HYPOTHETICAL (INDEX | PROJECTION) ifExists? identifier ON databaseAndTableName
    | DROP ALL HYPOTHETICAL (INDEXES | PROJECTIONS)
    | DROP ICEBERG WAREHOUSE ifExists? identifier
    ;

undropStatement
    : UNDROP TABLE ifExists? databaseAndTableName uuidClause? onCluster? formatClause?
    ;

renameStatement
    : RENAME (TABLE | DICTIONARY | DATABASE)? ifExists?
        renameEntry (COMMA renameEntry)* onCluster? (settingsClause | formatClause)*
    | EXCHANGE (TABLES | DICTIONARIES) ifExists? databaseAndTableName AND databaseAndTableName onCluster?
        (settingsClause | formatClause)*
    ;

renameEntry
    : databaseAndTableName TO databaseAndTableName
    ;

truncateStatement
    : TRUNCATE TEMPORARY? TABLE? ifExists? databaseAndTableName onCluster?
        (PERMANENTLY | NO DELAY | SYNC | ASYNC)?
        (settingsClause | formatClause)*
    | TRUNCATE ALL? TABLES FROM ifExists? nameOrParam ((NOT)? LIKE STRING_LITERAL)? onCluster?
    | TRUNCATE DATABASE ifExists? (databaseAndTableName | nameOrParam) onCluster? (SYNC | ASYNC)? settingsClause?
    ;

// =============================================================================
// OPTIMIZE / CHECK / DESCRIBE / EXISTS
// =============================================================================

optimizeStatement
    : OPTIMIZE TABLE databaseAndTableName onCluster?
        (PARTITION partitionKey)?
        ( FINAL | FORCE
        | DEDUPLICATE (BY (LPAREN expr (COMMA expr)* RPAREN | expr (COMMA expr)*))?
        | DRY RUN PARTS STRING_LITERAL (COMMA STRING_LITERAL)*
        | CLEANUP
        )*
        settingsClause?
    ;

checkStatement
    : CHECK TABLE databaseAndTableName (PARTITION partitionKey | PART STRING_LITERAL)?
        (settingsClause | formatClause)*
    | CHECK DATABASE databaseAndTableName (settingsClause | formatClause)*
    | CHECK ALL TABLES (settingsClause | formatClause)*
    ;

describeStatement
    : (DESCRIBE | DESC) TEMPORARY? TABLE? TEMPORARY?
        (databaseAndTableName | tableFunctionCall | LPAREN selectUnion RPAREN (AS? identifier)? | selectUnion)
        FINAL?
        (settingsClause | formatClause)*
    ;

existsStatement
    : EXISTS TEMPORARY? (TABLE | VIEW | DATABASE | DICTIONARY)?
        databaseAndTableName (settingsClause | formatClause)*
    ;

// =============================================================================
// SYSTEM (ParserSystemQuery.cpp; command enum in ASTSystemQuery.h)
// =============================================================================

systemStatement
    : SYSTEM onCluster? systemCommand onCluster? systemTarget? systemSuffix* settingsClause?
    ;

// Post-target modifiers used by various SYSTEM commands:
// SYNC REPLICA … STRICT | LIGHTWEIGHT [FROM 'r1','r2'] | PULL | IF EXISTS
// TEST VIEW … SET FAKE TIME 'ts' | UNSET FAKE TIME
systemSuffix
    : STRICT
    | PULL
    | LIGHTWEIGHT (FROM STRING_LITERAL (COMMA STRING_LITERAL)*)?
    | ifExists
    | SET FAKE TIME STRING_LITERAL
    | UNSET FAKE TIME
    | WITH identifier+                            // SYSTEM START LISTEN TCP WITH PROXY
    | FILE STRING_LITERAL (OFFSET NUMBER | TO END)?  // SYSTEM RESET FILELOG t FILE 'f' OFFSET n
    ;

// SYSTEM commands. These are sequences of single-word keywords (from the
// Type enum in ASTSystemQuery.h with underscore → space). The full list is
// expressed as alternatives of token sequences; the rule is intentionally
// permissive to cover the ~110 command variants.
systemCommand
    : SHUTDOWN
    | KILL
    | SUSPEND (FOR expr (SECOND | SECONDS))?
    | UNFREEZE (WITH NAME STRING_LITERAL)?
    | UNLOCK SNAPSHOT STRING_LITERAL (FROM identifier LPAREN functionArgList? RPAREN)?
    | DROP AMBER NODE ifExists? STRING_LITERAL
    | ALLOCATE AMBER VOLUME IN CLUSTER NUMBER
    | CREATE AMBER VOLUME NUMBER IN CLUSTER NUMBER SHARDS NUMBER SEGMENTS NUMBER
    | DROP AMBER VOLUME NUMBER FROM CLUSTER NUMBER
    | (PREWARM | CLEAR | DROP) VECTOR SIMILARITY INDEX CACHE onCluster?
        FOR TABLE databaseAndTableName (INDEX identifier)?
    // START / STOP / RESTART / RESTORE families
    | (START | STOP | RESTART | RESTORE | SYNC | WAIT | REFRESH | CANCEL | TEST | PAUSE | RESUME | DROP | CLEAR | LOAD | UNLOAD | PREWARM | ENABLE | DISABLE | NOTIFY | RELOAD | FLUSH | RESET | SYNC | SET | UNSET | ALLOCATE | FREE | SCHEDULE) systemCommandTail
    // SYSTEM KILL ...
    | KILL systemCommandTail
    // JEMALLOC
    | JEMALLOC (PURGE | FLUSH PROFILE | ENABLE PROFILE | DISABLE PROFILE)
    // Special INSTRUMENT commands
    | INSTRUMENT (ADD | REMOVE) identifier (LPAREN functionArgList? RPAREN)?
    ;

// Catch-all tail for the many space-separated SYSTEM command names
// (MERGES, REPLICA, DATABASE REPLICA, MARK CACHE, DISTRIBUTED SENDS, ...).
// Accepts an optional comma-separated identifier tail for commands like
// SYSTEM FLUSH LOGS log1, log2 and SYSTEM FLUSH ASYNC INSERT QUEUE name.
systemCommandTail
    : systemNamePart+ (LPAREN functionArgList? RPAREN)? (COMMA systemNamePart)* NUMBER?
      (STRING_LITERAL (COMMA STRING_LITERAL)*)?
    ;

systemNamePart
    : identifier (DOT identifier)?
    ;

// Target specifier — SYSTEM SYNC REPLICA name, SYSTEM DROP REPLICA '...' FROM ...
systemTarget
    : ON VOLUME identifier DOT identifier
    | STRING_LITERAL (FROM SHARD STRING_LITERAL)?
        ( FROM TABLE databaseAndTableName
        | FROM DATABASE identifier
        | FROM ZKPATH STRING_LITERAL
        )?
        (KEY identifier (OFFSET NUMBER)?)?         // SYSTEM DROP FILESYSTEM CACHE 'n' KEY k [OFFSET o]
    | databaseAndTableName
    ;

// =============================================================================
// SHOW (ParserShow*Query.cpp)
// =============================================================================

showStatement
    : SHOW CREATE (ROW | MASKING)? POLICIES (settingsClause | formatClause | outfileClause)*  # showCreatePolicies
    | SHOW CREATE TEMPORARY? (TABLE | VIEW | DICTIONARY | DATABASE | USER | ROLE | QUOTA | (ROW | MASKING)? POLICY | SETTINGS? PROFILE | NAMED COLLECTION | WORKLOAD | RESOURCE | FUNCTION)? showTarget (COMMA showTarget)* (settingsClause | formatClause | outfileClause)*  # showCreate
    | SHOW TABLE databaseAndTableName (settingsClause | formatClause)*        # showTable   // alias for SHOW CREATE TABLE
    | SHOW DATABASE databaseAndTableName (settingsClause | formatClause)*     # showDatabase // alias for SHOW CREATE DATABASE
    | SHOW TEMPORARY VIEW databaseAndTableName (settingsClause | formatClause)*  # showTemporaryView
    | SHOW FULL? TEMPORARY? TABLES (FROM databaseAndTableName | IN databaseAndTableName)? showFilter? limitOptional? (settingsClause | formatClause)*   # showTables
    | SHOW FULL? MATERIALIZED? VIEWS ((FROM | IN) databaseAndTableName)? showFilter? limitOptional? (settingsClause | formatClause)*   # showViews
    | SHOW FULL? DATABASES showFilter? limitOptional? (settingsClause | formatClause)*  # showDatabases
    | SHOW FULL? CLUSTERS showFilter? limitOptional? (settingsClause | formatClause)*   # showClusters
    | SHOW FULL? CLUSTER (STRING_LITERAL | identifier) (settingsClause | formatClause)*  # showCluster
    | SHOW FULL? DICTIONARIES (FROM nameOrParam)? showFilter? limitOptional? (settingsClause | formatClause)*  # showDictionaries
    | SHOW (EXTENDED | FULL)? (COLUMNS | FIELDS) (FROM | IN) databaseAndTableName (FROM nameOrParam)? showFilter? limitOptional?  # showColumns
    | SHOW (EXTENDED | FULL)? (INDEX | INDEXES | INDICES | KEYS) (FROM | IN) databaseAndTableName (FROM identifier)? showFilter?  # showIndexes
    | SHOW FULL? MERGES (FROM databaseAndTableName)? showFilter? limitOptional? (settingsClause | formatClause)*  # showMerges
    | SHOW FULL? CHANGED? SETTINGS ((LIKE | ILIKE) STRING_LITERAL)? limitOptional? (settingsClause | formatClause)*  # showSettings
    | SHOW SETTING identifier                                                  # showSetting
    | SHOW FULL? FILESYSTEM CACHES (settingsClause | formatClause)*            # showFsCaches
    | SHOW ENGINES                                                             # showEngines
    | SHOW FUNCTIONS showFilter? limitOptional?                                # showFunctions
    | SHOW PROCESSLIST showFilter? (WHERE expr)?                               # showProcesslist
    | SHOW ACCESS                                                              # showAccess
    | SHOW CURRENT? QUOTA                                                      # showQuota
    | SHOW GRANTS (FOR (CURRENTUSER | CURRENT_USER | identifier))? formatClause?  # showGrants
    | SHOW PRIVILEGES                                                          # showPrivileges
    | SHOW CURRENT ROLES                                                       # showCurrentRoles
    | SHOW ENABLED ROLES                                                       # showEnabledRoles
    | SHOW (ROW | MASKING)? accessEntitiesKeyword accessEntityShortName?
        ((FROM | ON) databaseAndTableName)?
        (settingsClause | formatClause | outfileClause)*                       # showAccessEntities
    ;

// Plural access-entity keywords accepted by ParserShowAccessEntitiesQuery.cpp.
// POLICIES and QUOTAS are not MR_MACROS keywords upstream (matched there via
// text compare); we tokenize them so this list is the exact valid set rather
// than any identifier. The ROW / MASKING prefixes are handled by the caller.
accessEntitiesKeyword
    : USERS | ROLES | PROFILES | QUOTAS | POLICIES
    ;

// Optional short-name filter on a SHOW ... <entities> list. Restricted to plain
// or backtick-quoted identifiers so a trailing FORMAT / SETTINGS / INTO OUTFILE
// keyword is left for the output clause instead of being swallowed as the name.
accessEntityShortName
    : IDENT | QUOTED_IDENT
    ;

showFilter
    : NOT? (LIKE | ILIKE) STRING_LITERAL
    | WHERE expr
    ;

// Target for SHOW CREATE — may be a qualified name, a `user@host` access-
// entity target, or a bare identifier (e.g. SHOW CREATE QUOTA default).
showTarget
    : (databaseAndTableName | STRING_LITERAL) (AT (identifier | STRING_LITERAL))? (ON policyTarget)?
    ;

limitOptional
    : LIMIT expr
    ;

// =============================================================================
// EXPLAIN (ParserExplainQuery.cpp)
// =============================================================================

// The explained query may be parenthesized, with the EXPLAIN's own output
// options after it: `EXPLAIN AST (INSERT INTO t SELECT 1) FORMAT TSV`.
// `(SELECT 1)` alone stays a select, as upstream tries the query parser first.
explainStatement
    : EXPLAIN explainKind?
        (settingsClause | explainSetting (COMMA explainSetting)*)?
        ( statement
        | LPAREN statement RPAREN (settingsClause | outfileClause | formatClause)*
        )?
    ;

// EXPLAIN can take bare key=value settings without the SETTINGS prefix
// (e.g. `EXPLAIN PLAN header = 1 SELECT 1`).
explainSetting
    : identifier EQ expr
    ;

explainKind
    : AST
    | SYNTAX
    | QUERY TREE
    | PIPELINE
    | PLAN
    | ESTIMATE
    | TABLE OVERRIDE
    | CURRENT TRANSACTION
    | ANALYZE
    | WHATIF
    | SUBSTRAIT
    ;

// =============================================================================
// KILL (ParserKillQueryQuery.cpp)
// =============================================================================

killStatement
    : KILL (QUERY | MUTATION | TRANSACTION | PART_MOVE_TO_SHARD)? onCluster?
        (WHERE expr)? (SYNC | ASYNC | TEST)?
        (settingsClause | formatClause)*
    ;

// =============================================================================
// WATCH (ParserWatchQuery.cpp)
// =============================================================================

watchStatement
    : WATCH databaseAndTableName EVENTS? (LIMIT expr)?
    ;

// =============================================================================
// ATTACH / DETACH (ParserAttachAccessEntity.cpp + ParserDetach... via ALTER)
// Generic forms; access-entity ATTACH variants land in checkpoint 6.
// =============================================================================

attachStatement
    : ATTACH (TABLE | VIEW | DICTIONARY | DATABASE | TEMPORARY TABLE)? ifNotExists?
        databaseAndTableName uuidClause? onCluster?
        (FROM STRING_LITERAL)?          // ATTACH TABLE t FROM '/path' (cols) ENGINE=...
        tableBody? engineClause? asSelect?
    | ATTACH PART STRING_LITERAL FROM? STRING_LITERAL?
    | ATTACH PARTITION partitionKey FROM? STRING_LITERAL?
    ;

detachStatement
    : DETACH (TABLE | VIEW | DICTIONARY | DATABASE | TEMPORARY TABLE)? ifExists?
        databaseAndTableName onCluster? (PERMANENTLY | NO DELAY | SYNC | ASYNC)?
    | DETACH PART STRING_LITERAL
    | DETACH PARTITION partitionKey
    ;

// =============================================================================
// Access control: GRANT / REVOKE / CHECK GRANT / SET ROLE (Parsers/Access/*)
// =============================================================================

grantStatement
    : GRANT onCluster? grantPrivItem (COMMA grantPrivItem)*
        TO granteeList (WITH GRANT OPTION | WITH REPLACE OPTION)*
    | GRANT onCluster? grantedRoleList TO granteeList
        (WITH ADMIN OPTION | WITH REPLACE OPTION)*
    ;

// A single `<privs> ON <target>` — GRANT can chain several with commas.
grantPrivItem
    : privilegeList ON grantTarget
    ;

revokeStatement
    : REVOKE onCluster? (GRANT OPTION FOR | ADMIN OPTION FOR)?
        (privilegeList ON grantTarget FROM granteeList
         | grantedRoleList FROM granteeList)
    ;

checkGrantStatement
    : CHECK GRANT privilegeList ON grantTarget
    ;

privilegeList
    : privilege (COMMA privilege)*
    ;

privilege
    : privilegeWord+ (LPAREN identifier (COMMA identifier)* RPAREN)?
    ;

// Words that may appear in GRANT/REVOKE privilege names. Many are core
// keywords (SELECT, INSERT, ...) that aren't non-reserved identifiers
// elsewhere, so we carve out a dedicated set here.
privilegeWord
    : identifier
    | SELECT | INSERT | UPDATE | DELETE | CREATE | ALTER | DROP | SHOW
    | GRANT | REVOKE | BACKUP | RESTORE | SYSTEM | OPTIMIZE | TRUNCATE | USE
    | ALL | NONE | ADMIN | OPTION
    ;

grantTarget
    : STAR DOT STAR
    | STAR                                              // every table of the current database
    | identifier DOT STAR
    | identifier STAR DOT STAR                          // GRANT ... ON prefix*.*
    | identifier STAR                                   // GRANT ... ON foo*
    | identifier DOT identifier STAR                    // db.tbl*
    | databaseAndTableName
    ;

granteeList
    : ALL (EXCEPT grantee (COMMA grantee)*)?
    | NONE
    | grantee (COMMA grantee)*
    ;

grantee
    : CURRENT_USER
    | CURRENTUSER
    | accessEntityNameTarget
    ;

// GRANT/REVOKE also take `{role:Identifier}`; SET ROLE does not.
grantedRoleList
    : accessEntityNameTarget (COMMA accessEntityNameTarget)*
    ;

roleList
    : identifier (COMMA identifier)*
    ;

setRoleStatement
    : SET DEFAULT ROLE (roleList | ALL (EXCEPT roleList)? | NONE) TO granteeList
    | SET ROLE (DEFAULT | NONE | ALL (EXCEPT roleList)? | roleList)
    ;

// ===== CREATE/ALTER/DROP USER/ROLE/POLICY/QUOTA/PROFILE ======================

createAccessStatement
    : (CREATE | ATTACH) (OR REPLACE)? accessEntityKind (OR REPLACE)? ifNotExists?
        accessEntityNameTarget (COMMA accessEntityNameTarget)*
        accessEntityOnClause*
        accessEntityBodyItem*
    ;

alterAccessStatement
    : ALTER accessEntityKind ifExists?
        accessEntityNameTarget (COMMA accessEntityNameTarget)*
        accessEntityOnClause*
        (RENAME TO accessEntityNameTarget)?
        accessEntityBodyItem*
    ;

// Row policies are scoped to a table (`CREATE ROW POLICY p ON db.t ...`); all
// access entities also support ON CLUSTER. Branching on what follows ON avoids
// ANTLR prematurely committing to one alternative.
accessEntityOnClause
    : ON CLUSTER (identifier | STRING_LITERAL)
    | ON policyTarget (COMMA policyTarget)*
    ;

// Row policies can scope to a single table (`db.t`), all tables in a db
// (`db.*`), or everything (`*`).
policyTarget
    : databaseAndTableName
    | identifier DOT STAR
    | STAR
    ;

// A single reference in a DROP/SHOW comma list — either `name [ON target]`
// (used by access entities) or a bare policy target (subsequent targets of
// a single policy after the first `ON`).
accessRefItem
    : accessEntityNameTarget (ON policyTarget)?
    | policyTarget                       // continuation: db.tbl after `… ON db1.t1, db2.t2`
    ;

dropAccessStatement
    : DROP accessEntityKind ifExists?
        accessRefItem (COMMA accessRefItem)*
        onCluster?
        (FROM STRING_LITERAL)?
    | MOVE accessEntityKind identifier TO STRING_LITERAL
    ;

// Access-entity name targets. Users can be scoped by `@host`; quoted-string
// names are accepted as well (e.g. SHOW CREATE USER 'alice@1.2.3.4').
accessEntityNameTarget
    : (identifier | STRING_LITERAL | queryParameter) (AT (identifier | STRING_LITERAL | queryParameter))?
    ;

accessEntityKind
    : USER
    | ROLE
    | QUOTA
    | ROW? POLICY
    | MASKING POLICY
    | SETTINGS? PROFILE
    ;

// Loose grab-bag for the per-entity clauses; mirrors the extensive options in
// ParserCreateUserQuery.cpp / ParserCreateRowPolicyQuery.cpp / etc.
accessEntityBodyItem
    : ADD? IDENTIFIED identifiedMethod (COMMA identifiedMethod)*
    | IDENTIFIED
    | NOT IDENTIFIED
    | RESET AUTHENTICATION METHODS TO NEW    // ALTER USER: keep only the most recently added method
    | DEFAULT ROLE (identifier (COMMA identifier)* | NONE | ALL (EXCEPT identifier (COMMA identifier)*)?)
    | DEFAULT DATABASE identifier
    | (ADD | DROP)? HOST (ANY | NONE | hostSpec (COMMA hostSpec)*)
    | GRANTEES (ANY | NONE | identifier (COMMA identifier)* | EXCEPT identifier (COMMA identifier)*)
    | SETTINGS accessSettingItem (COMMA accessSettingItem)*
    | validClause
    | IN STRING_LITERAL
    | TO granteeList
    | policyFilter (COMMA policyFilter)*
    | AS (PERMISSIVE | RESTRICTIVE)
    | UPDATE assignmentList                  // masking-policy body: UPDATE col = expr [, ...]
    | (KEYED | KEY) BY (identifier | STRING_LITERAL) (COMMA (identifier | STRING_LITERAL))*
    | NOT KEYED
    | FOR RANDOMIZED? INTERVAL? expr intervalUnit quotaLimits
    | NO LIMITS
    | TRACKING ONLY
    | (ADD | MODIFY)? SETTINGS accessSettingItem (COMMA accessSettingItem)*
    | DROP SETTINGS identifier (COMMA identifier)*
    | ADMIN OPTION FOR identifier
    | ENABLE FOR granteeList
    | DISABLE FOR granteeList
    | commentClause
    ;

// Row policy filter (parseForClauses in ParserCreateRowPolicyQuery.cpp); the
// filter may be NONE, which `expr` already reads as an identifier.
policyFilter
    : (FOR policyCommand (COMMA policyCommand)*)?
      (USING expr (WITH CHECK expr)? | WITH CHECK expr)
    ;

policyCommand
    : SELECT | INSERT | UPDATE | DELETE | ALL
    ;

hostSpec
    : (LOCAL | NAME | REGEXP | LIKE | IP)? STRING_LITERAL
    | (LOCAL | NAME | REGEXP | LIKE | IP)
    ;

// Authentication clause segments. ClickHouse allows mixing method and BY
// clauses in any order, with subsequent BY-only entries reusing the previous
// method name. We accept the union loosely.
identifiedMethod
    : ( WITH authMethodName (BY identifiedBy)? identifiedOption*
      | BY identifiedBy identifiedOption*
      | authMethodName (BY identifiedBy)? identifiedOption*
      | sshKeyClause                        // SSH key auth: `KEY 'k' TYPE 't'`
      )
      validClause? grantsClause?            // per-method deadline and privilege limit
    ;

// Before IDENTIFIED (or with no method) the deadline is user-level; after a
// method it applies to that method only. VALID FOR takes an interval
// expression (`INTERVAL 1 DAY + INTERVAL 12 HOUR`) resolved at execution time.
validClause
    : VALID UNTIL (STRING_LITERAL | queryParameter)
    | VALID FOR expr
    ;

grantsClause
    : GRANTS LPAREN grantPrivItem (COMMA grantPrivItem)* RPAREN
    ;

// The complete upstream AuthenticationType set (ParserCreateUserQuery.cpp).
// A bare identifier here would let `IDENTIFIED WITH foobar` parse as valid.
authMethodName
    : NO_PASSWORD | NO_AUTHENTICATION
    | PLAINTEXT_PASSWORD
    | SHA256_PASSWORD | SHA256_HASH
    | DOUBLE_SHA1_PASSWORD | DOUBLE_SHA1_HASH
    | BCRYPT_PASSWORD | BCRYPT_HASH
    | SCRAM_SHA256_PASSWORD | SCRAM_SHA256_HASH
    | LDAP | KERBEROS | SSL_CERTIFICATE | SSH_KEY | HTTP | JWT
    ;

// kerberos REALM 'x', ldap SERVER 'y', etc. — provider-specific auth options.
identifiedOption
    : identifier (STRING_LITERAL | identifier | NUMBER)
    ;

identifiedBy
    : sshKeyClause                          // BY KEY 'k' TYPE 't'
    | STRING_LITERAL
    | queryParameter
    | LPAREN functionArgList? RPAREN
    ;

sshKeyClause
    : KEY STRING_LITERAL TYPE STRING_LITERAL
    ;

accessSettingItem
    : PROFILE (STRING_LITERAL | identifier)
    | INHERIT (STRING_LITERAL | identifier)
    | identifier (EQ expr)?
      (MIN EQ? expr | MAX EQ? expr | READONLY | WRITABLE | CONST | CHANGEABLE_IN_READONLY)*
    ;

quotaLimits
    : NO? LIMITS
    | quotaLimitItem (COMMA? quotaLimitItem)*
    ;

quotaLimitItem
    : MAX? identifier+ (EQ expr | expr)       // `MAX errors = 11`, `MAX errors 11`, or `errors = 11`, or `RESULT ROWS MAX 1002`
    | identifier+ MAX (EQ expr | expr)        // `errors MAX 5` / `RESULT ROWS MAX 1002`
    ;

// =============================================================================
// CREATE / DROP FUNCTION, NAMED COLLECTION, RESOURCE, WORKLOAD
// =============================================================================

createFunctionStatement
    : (CREATE | ATTACH) (OR REPLACE)? WASM? FUNCTION ifNotExists?
        identifier onCluster?
        AS (expr | STRING_LITERAL) settingsClause?
    | (CREATE | ATTACH) (OR REPLACE)? FUNCTION ifNotExists?
        identifier onCluster?
        LANGUAGE (WASM | identifier) wasmFunctionClause* settingsClause?
    ;

wasmFunctionClause
    : ARGUMENTS LPAREN (wasmArgument (COMMA wasmArgument)*)? RPAREN
    | RETURNS dataType
    | FROM STRING_LITERAL (DOUBLE_COLON STRING_LITERAL)?   // module [:: 'exported_name']
    | SHA256_HASH STRING_LITERAL
    | ABI identifier
    | DETERMINISTIC
    ;

wasmArgument
    : identifier dataType
    | dataType
    ;

dropFunctionStatement
    : DROP FUNCTION ifExists? identifier onCluster?
    ;

createNamedCollectionStatement
    : (CREATE | ATTACH) (OR REPLACE)? NAMED COLLECTION ifNotExists?
        identifier onCluster?
        AS namedCollectionAssignment (COMMA namedCollectionAssignment)*
        commentClause?
    ;

namedCollectionAssignment
    : identifier EQ expr (OVERRIDABLE | NOT OVERRIDABLE)?
    ;

alterNamedCollectionStatement
    : ALTER NAMED COLLECTION ifExists? identifier onCluster?
        (SET namedCollectionAssignment (COMMA namedCollectionAssignment)*)?
        (DELETE identifier (COMMA identifier)*)?
    ;

dropNamedCollectionStatement
    : DROP NAMED COLLECTION ifExists? identifier onCluster?
    ;

createResourceStatement
    : (CREATE | ATTACH) (OR REPLACE)? RESOURCE ifNotExists?
        identifier onCluster?
        LPAREN resourceOp (COMMA resourceOp)* RPAREN
        settingsClause?
    ;

resourceOp
    : (READ | WRITE | MASTER THREAD | WORKER THREAD) ((DISK | ANY DISK) identifier?)?
    ;

dropResourceStatement
    : DROP RESOURCE ifExists? identifier onCluster?
    ;

createWorkloadStatement
    : (CREATE | ATTACH) (OR REPLACE)? WORKLOAD ifNotExists?
        identifier onCluster?
        (IN identifier)?
        (SETTINGS workloadSettingItem (COMMA workloadSettingItem)*)?
    ;

workloadSettingItem
    : identifier EQ expr (FOR identifier)?
    ;

dropWorkloadStatement
    : DROP WORKLOAD ifExists? identifier onCluster?
    ;

// =============================================================================
// BACKUP / RESTORE / SNAPSHOT
// =============================================================================

backupStatement
    : BACKUP ASYNC? backupScope TO backupDestination onCluster?
        (settingsClause | formatClause)*
    ;

restoreStatement
    : RESTORE ASYNC? backupScope FROM backupDestination onCluster?
        (settingsClause | formatClause)*
    ;

snapshotStatement
    : SNAPSHOT backupScope TO backupDestination onCluster? settingsClause?
    ;

// The reference parser allows backup targets to appear either comma-separated
// or space-separated: BACKUP TABLES a, b EXCEPT TABLES c TO ...
backupScope
    : backupTarget (COMMA? backupTarget)*
    ;

backupTarget
    : (DATABASES | DATABASE) identifier (COMMA identifier)*
    | (TABLES | TABLE) databaseAndTableName (COMMA databaseAndTableName)* (AS databaseAndTableName)?
    | EXCEPT (DATABASES | DATABASE) identifier (COMMA identifier)*
    | EXCEPT (TABLES | TABLE) databaseAndTableName (COMMA databaseAndTableName)*
    | (PARTITION | PARTITIONS) partitionKey (COMMA partitionKey)*
    | TEMPORARY TABLE databaseAndTableName
    | ALL
    ;

backupDestination
    : identifier (LPAREN functionArgList? RPAREN)?
    | STRING_LITERAL
    ;

// =============================================================================
// COPY / PARALLEL WITH / PREPARED STATEMENT
// =============================================================================

copyStatement
    : COPY (databaseAndTableName (LPAREN identifier (COMMA identifier)* RPAREN)?
            | LPAREN selectUnion RPAREN)
        (FROM | TO) (STRING_LITERAL | identifier LPAREN functionArgList? RPAREN)
        settingsClause?
    ;

parallelWithStatement
    : PARALLEL WITH (statement | LPAREN selectUnion RPAREN)
        (COMMA (statement | LPAREN selectUnion RPAREN))+
    ;

preparedStatement
    : PREPARE identifier AS statement
    | EXECUTE identifier (LPAREN (expr (COMMA expr)*)? RPAREN)?
    ;

deallocateStatement
    : DEALLOCATE PREPARE? identifier
    ;

