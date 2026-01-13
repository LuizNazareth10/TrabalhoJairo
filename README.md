# Trabalho NoSQL - Airbnb (Neo4j + MongoDB)

Este repositório contém:
- Modelagem e carga de dados em **Neo4j (grafo)** e **MongoDB (documentos)**
- Conjunto de **consultas** (Cypher e Mongo Shell)
- Relatório em DOCX (pasta `report/`)

## 1) Requisitos
- Neo4j Desktop ou Neo4j Server (Cypher)
- MongoDB + mongosh
- (Opcional) Docker

## 2) Estrutura
- `neo4j/neo4j_airbnb.cypher` - criação + inserção (grafo)
- `mongo/mongo_airbnb.js` - criação + inserção (documentos)
- `queries/neo4j_queries.cypher` - 10 consultas Cypher
- `queries/mongo_queries.js` - 10 consultas Mongo
- `assets/diagrams/` - diagramas usados no relatório
- `report/Relatorio_Airbnb_NoSQL.docx` - relatório final

## 3) Como executar

### Neo4j
1. Abra o Neo4j Browser (Neo4j Desktop -> Open)
2. Cole e execute o conteúdo de `neo4j/neo4j_airbnb.cypher`

### MongoDB
1. Abra o mongosh
2. Execute:
   ```bash
   mongosh < mongo/mongo_airbnb.js
   ```

## 4) Consultas

### Neo4j
No Neo4j Browser, execute as consultas em `queries/neo4j_queries.cypher`.

### MongoDB
No mongosh, execute as consultas em `queries/mongo_queries.js`.

## 5) Dumps para entrega

### Neo4j (exemplo)
O comando exato pode variar por versão. Exemplos comuns:
```bash
neo4j-admin database dump neo4j --to-path=./dumps
```

### MongoDB
```bash
mongodump --db=airbnb --out=./dump_airbnb
tar -czf dump_airbnb.tar.gz dump_airbnb
```
