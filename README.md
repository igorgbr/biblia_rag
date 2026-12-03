# biblia_rag

Protótipo de API em Elixir/Phoenix para perguntas sobre textos bíblicos com
**resposta citada**: cada resposta aponta livro, capítulo, versículo e edição, e a
API **se recusa a responder** quando as fontes indexadas não sustentam a pergunta.

## Rodando

Precisa de Elixir 1.14+ e Postgres.

```bash
mix setup                                         # deps + cria banco + migração
mix biblia.ingest priv/data/amostra.json amostra  # indexa a amostra
mix biblia.eval                                   # mede a qualidade da busca
mix phx.server
```

```bash
curl "localhost:4000/api/search?q=quem%20é%20o%20meu%20pastor"
curl "localhost:4000/api/answer?q=quem%20criou%20os%20céus%20e%20a%20terra"
curl "localhost:4000/api/answer?q=qual%20a%20capital%20da%20França"   # supported: false
```

## Como está organizado

| Etapa | Onde | O que faz |
|---|---|---|
| Ingestão | `Bible.Parser`, `Bible.Ingest`, `mix biblia.ingest` | JSON → versículos com referência estável (edição + livro + cap + vers), upsert idempotente |
| Índice | migração `create_verses` | coluna `tsvector` gerada pelo Postgres + índice GIN |
| Recuperação | `Search` | full-text search em português, termos em OU, ordenado por `ts_rank` |
| Resposta | `Answer` | cita só o que passa do limiar `:min_rank`; abaixo disso, `supported: false` |
| Avaliação | `Eval`, `mix biblia.eval` | hit rate, MRR, falso suporte e abstenção indevida sobre perguntas em português |
| Migração | `LegacyProxy` | strangler fig: rotas migradas no Elixir, resto repassado à API antiga |

## Migração da API antiga (rollout e rollback)

O Phoenix fica na frente. `MIGRATED_ROUTES` diz quais rotas o Elixir atende;
todo o resto vai para `LEGACY_API_URL`.

```bash
LEGACY_API_URL=https://api-antiga.exemplo MIGRATED_ROUTES=/api/search mix phx.server
```

Migrar mais uma rota = adicionar o prefixo. Rollback = tirar o prefixo e reiniciar.

## Calibração

Na amostra, as respostas certas ficaram com `ts_rank` ≥ 0,040 e a pergunta fora
da base com 0,020, por isso `:min_rank` está em 0,03. Com a Bíblia inteira e mais
perguntas, esse número precisa ser recalibrado com `mix biblia.eval`.

## Dados

`priv/data/amostra.json` tem poucos versículos, só para testes. Para indexar uma
edição completa, use um texto em **domínio público** (ex.: Almeida de 1911 ou
anterior) no formato `[{"abbrev", "name", "chapters": [[versículos]]}]`.
Confira a licença: várias revisões modernas da Almeida são protegidas.

## Próximos passos

- Busca híbrida: embeddings com `pgvector` somados ao full-text (pega sinônimos)
- `unaccent` no índice para tolerar perguntas sem acento
- LLM para redigir a resposta, recebendo só os trechos citados
- Proxy com POST e repasse de headers
