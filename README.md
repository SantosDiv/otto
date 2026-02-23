# Otto

MVP em Ruby on Rails para gestão de agenda, pacientes e faturamento para psicólogos.

## Pré-requisitos

- Ruby `4.0.1`
- Bundler `4.x`
- Docker + Docker Compose

## Setup inicial

1. Instale as dependências Ruby:

```bash
bundle install
```

2. Suba o PostgreSQL via Docker:

```bash
docker compose up -d postgres
```

3. Prepare o banco:

```bash
bin/rails db:prepare
```

## Rodando a aplicação

### Opção recomendada (Rails + Tailwind watcher)

```bash
bin/dev
```

### Opção simples (apenas servidor Rails)

```bash
bin/rails server
```

Aplicação disponível em: `http://localhost:3000`

## Testes

```bash
bin/rails test
```

```bash
bundle exec rspec
```

RNF07: a suíte RSpec usa FactoryBot e gate de cobertura mínima de 80% para models/services.

```bash
bundle exec erb_lint app/views/**/*.erb
```

## Comandos úteis

- Parar containers:

```bash
docker compose down
```

- Recriar banco:

```bash
bin/rails db:drop db:create db:migrate
```

## Observações

- O projeto está configurado para usar PostgreSQL no host `127.0.0.1`, porta `5433`.
- Credenciais padrão locais: usuário `postgres`, senha `postgres`.
- Em `development` e `test`, as chaves de `ActiveRecord::Encryption` são derivadas automaticamente de `secret_key_base`.
- Em `production`, configure obrigatoriamente as chaves:

```bash
ACTIVE_RECORD_ENCRYPTION_PRIMARY_KEY=
ACTIVE_RECORD_ENCRYPTION_DETERMINISTIC_KEY=
ACTIVE_RECORD_ENCRYPTION_KEY_DERIVATION_SALT=
```

## LLM providers (adapter pattern)

- Interface única: `Llm::Client`
- Providers suportados: `openai`, `anthropic`, `gemini`

Exemplo de uso:

```ruby
result = Llm::Client.new(provider: :openai).call(prompt: "Resumo da sessão")
if result.success?
	puts result.content
else
	Rails.logger.error(result.error)
end
```

Configuração recomendada em credentials (`bin/rails credentials:edit`):

```yml
llm:
	default_provider: openai
	openai:
		api_key: "..."
	anthropic:
		api_key: "..."
	gemini:
		api_key: "..."
```

Alternativa via variáveis de ambiente (somente `development`/`test`):

```bash
LLM_PROVIDER=openai
OPENAI_API_KEY=
ANTHROPIC_API_KEY=
GEMINI_API_KEY=
```

Em `production`, a aplicação exige as chaves em `credentials` criptografadas.

## Performance (RNF04)

- O endpoint `dashboard` agora inclui chat com resposta do agente em streaming via Turbo Streams.
- As respostas HTTP expõem `Server-Timing` e `X-App-Response-Time` para observabilidade de latência.
- Requests acima de `500ms` são logadas como `Slow request detected`.
- Consulta de pacientes otimizada com índice composto em `patients(psychologist_id, created_at)`.
- Endpoint interno de métricas: `GET /metrics/performance` (autenticado), incluindo `p50_ms`, `p95_ms`, `sample_count` e `target_met`.

## Integrações Externas (RNF06)

- LLM: adapters com retry e circuit breaker para `openai`, `anthropic` e `gemini`.
- E-mail: `BillingMailer.session_receipt` com anexo PDF de recibo.
- PDF: `Pdf::ReceiptGenerator` usando Prawn.
- Google Calendar: OAuth2 com rotas de conectar/callback/sincronizar/desconectar e sincronização bidirecional com `TherapySession`.

Credenciais recomendadas (`bin/rails credentials:edit`):

```yml
smtp:
	from: "no-reply@seudominio.com"
	user_name: "..."
	password: "..."
	address: "smtp.sendgrid.net"
	port: 587
	domain: "seudominio.com"
	authentication: "plain"

google_calendar:
	client_id: "..."
	client_secret: "..."
	redirect_uri: "http://localhost:3000/google_calendar/callback"
```

Fluxo de sincronização (`POST /google_calendar/sync`):

- **Import**: lê eventos do Google Calendar e faz upsert local por `google_event_id`.
- **Export**: envia sessões locais (`therapy_sessions`) para o Google Calendar (create/update).
- O vínculo usa `extendedProperties.private.patient_id` e `therapy_session_id`.

## Usabilidade (RNF08)

- O chat do agente está disponível globalmente em qualquer tela autenticada via painel flutuante (`Abrir chat Otto`).
- O envio mantém streaming de resposta com Turbo Streams, sem reload completo.
