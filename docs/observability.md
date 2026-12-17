# Observability

The application gives three signals:

| Signal | Content | Destination | Variable |
| --- | --- | --- | --- |
| Log entries | One JSON object for each entry | Log file. For a log collector: output of the process | Always on. `RAILS_LOG_TO_STDOUT` selects the destination. |
| Traces | Spans of the requests, the jobs and the SQL statements | OTLP collector | `OTEL_EXPORTER_OTLP_ENDPOINT` |
| Errors | Exceptions of the server and of the browser | Sentry server | `SENTRY_DSN` |

Each signal has its own variable, and no signal needs a different signal. An
instance can use Sentry without Grafana, and Grafana without Sentry: see
[Sentry without Grafana, Grafana without Sentry](#sentry-without-grafana-grafana-without-sentry).

The application does not send metrics. The application does not send logs
with OTLP and does not send logs to Sentry.

A local run keeps `OTEL_EXPORTER_OTLP_ENDPOINT` and `SENTRY_DSN` unset.

Contents:

- [Set up an instance](#set-up-an-instance)
- [Log entries](#log-entries)
- [Traces](#traces)
- [Query performance](#query-performance)
- [Error tracking](#error-tracking)
- [Go from one signal to a different signal](#go-from-one-signal-to-a-different-signal)

## Set up an instance

The web process and the Sidekiq process read the same variables. Give the
variables to the two containers.

### Sentry without Grafana, Grafana without Sentry

In this section, Grafana is the log store and the trace store. Three
variables select the signals of an instance:

| Setup | `SENTRY_DSN` | `RAILS_LOG_TO_STDOUT` | `OTEL_EXPORTER_OTLP_ENDPOINT` |
| --- | --- | --- | --- |
| No Sentry and no Grafana, the default | Not set | Not set | Not set |
| Sentry without Grafana | DSN of the Sentry project | Not set | Not set |
| Grafana without Sentry | Not set | `true` | Address of the OTLP collector |
| Sentry and Grafana | DSN of the Sentry project | `true` | Address of the OTLP collector |

- In each setup the application writes the log entries. Without
  `RAILS_LOG_TO_STDOUT=true` the entries are in the log file, and the
  instance needs no log collector.
- The two Grafana variables are independent too. Grafana can get the log
  entries without the traces, and the traces without the log entries.
- An instance with no variable sends nothing to a different server.

### Variables

| Variable | Value | Result without the variable |
| --- | --- | --- |
| `RAILS_ENV` | `production`. The Docker image sets the variable. | The environment is `development`, and the log file is `log/development.jsonl`. |
| `RAILS_LOG_TO_STDOUT` | `true` for a log collector, or `false`. The Docker image does not set the variable. | The log entries go to the log file `log/production.jsonl`. |
| `RAILS_LOG_LEVEL` | `debug`, `info`, `warn`, `error` or `fatal` | The level of the log entries is `info`. |
| `MARKETPLACE_VARIANT` | `marketplace`, `pl` or `whitelabel`. The Docker image sets the variable. | The log entries and the spans have no `mp.variant`. |
| `ROOT_URL` | URL of the instance | The log entries and the spans have no `mp.instance`. The Sentry events have no tag `instance`. |
| `MP_VERSION` | Version or commit of the deploy. The application uses the last word of the value. | The log entries and the spans have no `service.version`. The Sentry events have no release. |
| `OTEL_EXPORTER_OTLP_ENDPOINT` | `http://<host of the collector>:4318`, or `false` | Tracing is off. The log entries have no `trace_id`. |
| `OTEL_EXPORTER_OTLP_PROTOCOL` | `http/protobuf`, or keep the variable unset | - |
| `OTEL_TRACES_SAMPLER` | For example `parentbased_traceidratio` | The application sends all traces. |
| `OTEL_TRACES_SAMPLER_ARG` | For example `0.1`: one trace of ten | A ratio sampler sends all traces. The other samplers do not use the variable. |
| `SENTRY_DSN` | DSN of the Sentry project, or `false` | Error tracking is off. |
| `SENTRY_ENVIRONMENT` | `production`, `staging` or `pr` | The environment of the Sentry events, of the log entries and of the spans is the value of `RAILS_ENV`. |
| `SENTRY_TRACES_SAMPLE_RATE` | Share of the requests that Sentry stores as transactions | The share is `0.01`. |

The application reads the value of the three variables that select the
signals, not only the presence of the variable. These values are equal to
`false`: `false`, `FALSE`, `f`, `F`, `0`, `off` and `OFF`. The application
reads the letters of a value as they are, thus `False` and `Off` are not
equal to `false`.

- `RAILS_LOG_TO_STDOUT`: use `true` or `false`. An empty value and a value
  of spaces only are equal to no variable. Each value that is not equal to
  `false` is equal to `true`, thus `False` sends the entries to the output.
- `SENTRY_DSN` and `OTEL_EXPORTER_OTLP_ENDPOINT`: a value that is equal to
  `false`, an empty value and a value of spaces only turn the signal off, as
  no variable does. Each other value must be the DSN or the address.
- `SENTRY_DSN=true` gives no destination: the application sends nothing to
  Sentry.
- `OTEL_EXPORTER_OTLP_ENDPOINT=true` gives no destination: tracing stays off
  and the application sends nothing. At the start, the process writes this
  text line to its output. The line is not a JSON log entry:

  ```text
  OpenTelemetry error: unexpected configuration error due to both URI are relative
  ```

These variables have no effect:

- `OTEL_SERVICE_NAME`: the service name is always `web` or `worker`.
- `OTEL_TRACES_EXPORTER`: the exporter is always OTLP.
- `RAILS_LOG_FORMAT`: the log entries are always JSON objects.

### Collectors

The application does not send the log entries to a log store. With
`RAILS_LOG_TO_STDOUT=true`, a log collector on the host must read the output
of the containers and must send each line to the log store. Without a log
collector, keep the default: the log entries are in the log file
([Destination of the entries](#destination-of-the-entries)). The examples in
this document use Loki as the log store and Tempo as the trace store.

The containers must have a network path to the OTLP collector. The
application sends the spans with HTTP to port 4318 of the collector.

For the instances that Cyfronet hosts, the `infrastructure` repository of
the `cyfronet-fid` organisation describes the log collector, the OTLP
collector and the network rules.

### Check of an instance

1. Open a page of the instance.
2. Read the last log entry of the web container:
   - Without `RAILS_LOG_TO_STDOUT=true`, read the last line of
     `log/production.jsonl` in the container.
   - With `RAILS_LOG_TO_STDOUT=true`, read the output of the container.
3. Make sure that the last entry is a JSON object with the field
   `http.request.method`.

Do the next steps only for an instance with tracing:

1. Make sure that the entry has the field `trace_id`. Without the field,
   tracing is off.
2. Make sure that the field `trace_flags` of the entry is `01`. With the
   value `00` the application does not send the trace. Open the page again
   until an entry has the value `01`.
3. Search the trace store for the `trace_id` of the entry.

Do the next step only for an instance with a log collector. Search the log
store for the entry:

```text
{service="web"} | json | __error__=""
```

Do the next step only for an instance with Sentry. When Sentry shows the
next event, make sure that the event has the tags `variant` and `instance`.

The label `service` comes from the log collector. A different log collector
can give a different label name.

## Log entries

In each environment each log entry is one JSON object on one line
(`lib/otel_logging`). The field names follow the OpenTelemetry log data
model. The application has no text log and no variable for the format.

In the production environment `RAILS_LOG_LEVEL` sets the level of the
entries. The default level is `info`. At the `debug` level the entries have
the SQL statements with their values, thus use the level for a short time
only.

### Destination of the entries

`RAILS_LOG_TO_STDOUT` selects the destination of the entries
(`lib/otel_logging/log_option.rb`):

- Without the variable, with an empty value or with `false`, the entries go
  to the log file `log/<environment>.jsonl`. The instance needs no log
  collector.
- With `true`, the entries go to the output of the process and not to the
  log file. A log collector reads the output.

| Environment | No variable, an empty value or `false` | `RAILS_LOG_TO_STDOUT=true` |
| --- | --- | --- |
| production | `log/production.jsonl` | Output of the process |
| development | `log/development.jsonl` and the console of `rails server` | Output of the process |
| test | `log/test.jsonl` | Output of the process |

The application does not write to `log/production.log`, the log file of the
earlier releases. A file with this name stays as it is.

The log file has rotation in each environment
(`lib/otel_logging/log_destination.rb`):

- The size limit of the log file is 100 MiB.
- At the limit, the logger moves the entries to an old file, for example
  `log/production.jsonl.0`.
- The logger keeps five old files, from `.0` with the newest entries to `.4`
  with the oldest entries.
- The logger deletes the entries that are older.

Thus the log files of one container use 600 MiB at most.

The web process and the Sidekiq process write to the same destination: the
entries of Rails and the entries of Sidekiq go to the log file or to the
output of the process. The JMS publisher and the JMS subscriber
(`bin/jms-subscriber`) write with the Rails logger too. The files
`log/jms.publisher.log` and `log/jms.log` and the variable
`MP_STOMP_PUBLISHER_LOGGER_PATH` are not in use.

The Puma server always writes its own entries to the output of the process.
The entries of Puma are JSON objects too.

In a container the log file is `/marketplace/log/production.jsonl`. The log
file stays as long as the container stays. To keep the log file for a longer
time, mount a volume on `/marketplace/log`.

To read the last entries of the log file in a container:

```bash
tail -n 20 log/production.jsonl
```

The example shows the entry of one HTTP request on more than one line:

```json
{
  "timestamp": "2026-12-04T12:01:27.850145Z",
  "severity_text": "INFO",
  "severity_number": 9,
  "service.namespace": "marketplace",
  "service.name": "web",
  "service.version": "c0864c19",
  "deployment.environment.name": "staging",
  "mp.variant": "whitelabel",
  "mp.instance": "marketplace.example.org",
  "trace_id": "5b8efff798038103d269b633813fc60c",
  "span_id": "eee19b7ec3c1b174",
  "trace_flags": "01",
  "request_id": "0d2c1f0e-6f5b-4d3a-9a55-0c1c7b0f2f11",
  "http.request.method": "GET",
  "url.path": "/services",
  "http.response.status_code": 200,
  "code.namespace": "ServicesController",
  "code.function": "index",
  "duration_ms": 275.09,
  "db_duration_ms": 93.62,
  "view_duration_ms": 138.25,
  "user.id": 7,
  "db_query_count": 55,
  "db_cached_query_count": 12,
  "body": "GET /services 200"
}
```

An entry does not have a field without a value.

### Fields of each entry

| Field | Value |
| --- | --- |
| `timestamp` | Time of the entry in UTC, with microseconds |
| `severity_text` | `DEBUG`, `INFO`, `WARN`, `ERROR` or `FATAL` |
| `severity_number` | OpenTelemetry number of the severity: 5, 9, 13, 17 or 21 |
| `body` | Text of the entry |
| `service.namespace` | `marketplace` |
| `service.name` | `web` or `worker` |
| `service.version` | Last word of `MP_VERSION` |
| `deployment.environment.name` | `SENTRY_ENVIRONMENT`, or `RAILS_ENV` if `SENTRY_ENVIRONMENT` has no value |
| `mp.variant` | `MARKETPLACE_VARIANT` |
| `mp.instance` | Host of `ROOT_URL` |

The spans have the same six resource fields, from `service.namespace` to
`mp.instance`.

### Fields of an entry in a request, a job or a span

| Field | Value |
| --- | --- |
| `request_id` | Id of the HTTP request. All entries of one request have the same id. |
| `trace_id` | Id of the trace, with tracing on |
| `span_id` | Id of the active span, with tracing on |
| `trace_flags` | `01` for a sampled trace, `00` for a trace that the application does not send |
| `messaging.system` | `sidekiq`, in the entries of a Sidekiq job |
| `messaging.message.id` | Id of the Sidekiq job |
| `messaging.destination.name` | Queue of the Sidekiq job |
| `messaging.sidekiq.job_class` | Class of the Sidekiq job |
| `duration_ms` | Time of the Sidekiq job in milliseconds, in the last entry of the job |

### Request entry

Each HTTP request gives one entry (`lib/otel_logging/request_entry.rb`). The
entry has no request parameters.

| Field | Value |
| --- | --- |
| `http.request.method` | Method of the request |
| `url.path` | Path of the request, without the query |
| `http.response.status_code` | Status of the response |
| `code.namespace` | Controller |
| `code.function` | Action |
| `duration_ms` | Time of the request in milliseconds. The value is not equal to the sum of `db_duration_ms` and `view_duration_ms`. The value also includes the time of the controller code, of the callbacks and of the calls to other services. |
| `db_duration_ms` | Time of the SQL statements in milliseconds |
| `view_duration_ms` | Time of the templates in milliseconds. The value does not include the time of the SQL statements that a template makes. |
| `db_query_count` | Number of queries. The number includes the queries that the query cache answers. |
| `db_cached_query_count` | Number of queries that the query cache answers |
| `user.id` | Internal id of the signed-in user. The entry has no other reference to the user. |
| `exception.type` | Class of the exception of a failed request |
| `exception.message` | Message of the exception of a failed request |
| `body` | Method, path and status |

### Exception entry

An entry of an exception has these fields:

- `exception.type`
- `exception.message`
- `exception.stacktrace`

### Entries with an event name

An entry of the AMS subscriptions or of the Checkin membership check has the
field `event_name`. The name stays the same when the text of the entry
changes. The names are:

- `ams.messages.found`
- `ams.messages.processed`
- `ams.message.decode_failed`
- `ams.message.unsupported`
- `checkin.membership_check.failed`
- `checkin.membership_status.unhandled`

### Log queries

Loki reads the fields of an entry with `| json`. Loki changes each dot in a
field name to an underscore: `http.response.status_code` becomes
`http_response_status_code`. The filter `__error__=""` removes the lines
that are not JSON.

The requests with a server error:

```text
{service="web"} | json | http_response_status_code >= 500
```

The entries with an exception:

```text
{service=~"web|worker"} | json | exception_type != ""
```

The entries of one Sidekiq job class:

```text
{service="worker"} | json | messaging_sidekiq_job_class = "<job class>"
```

## Traces

Tracing is on in every environment that has the address of an OTLP collector
in `OTEL_EXPORTER_OTLP_ENDPOINT` (`config/initializers/opentelemetry.rb`).
Without the variable, with an empty value or with `false`, tracing is off.
Tracing does not need Sentry and does not need a log collector. The
application sends these spans:

- one span for each HTTP request,
- one span for each Sidekiq job, with the job class as the name,
- one span for each SQL statement.

Properties of the spans:

- The service name of the spans is `web` or `worker`, the same as in the log
  entries.
- The span of a request has the attributes `code.namespace`,
  `code.function` and `http.route`.
- In the production environment the span of a request from a signed-in user
  has the attribute `user.id`, the same internal id as in the request entry.
- The spans do not have the query of the request URL
  (`lib/otel_logging/queryless_span_exporter.rb`): a query can hold a secret.
- An SQL span does not have the message and the stack trace of an exception
  (`lib/otel_logging/messageless_sql_span_exporter.rb`): the message of a
  database error can hold the values of a row. The span keeps the class of
  the exception.
- By default the application sends all traces. `OTEL_TRACES_SAMPLER` and
  `OTEL_TRACES_SAMPLER_ARG` set the share of the traces that the application
  sends.
- Each SQL statement is one span. A request with 50 queries gives more than
  50 spans. The sampler sets the quantity of data in the trace store.

## Query performance

Two sources show the performance of the queries:

- the request entry, for the time of each action,
- the SQL spans, for the time of each statement.

### Database time of the actions

The request entry shows where a request uses its time, with the fields
`db_duration_ms`, `view_duration_ms`, `db_query_count` and
`db_cached_query_count`. The entries do not need tracing.

The database time of each action:

```text
sum by (code_namespace, code_function) (
  sum_over_time({service="web"} | json | unwrap db_duration_ms [5m])
)
```

The requests with more than 100 queries:

```text
{service="web"} | json | db_query_count > 100
```

The requests with more than 500 milliseconds of database time:

```text
{service="web"} | json | db_duration_ms > 500
```

### Time of the statements

With tracing on, each SQL statement is a span in the span of the request or
of the job (`opentelemetry-instrumentation-pg`). A TraceQL query finds the
slow statements and their requests:

```text
{ span.db.system = "postgresql" && duration > 200ms }
```

The slow statements of one controller:

```text
{ span.code.namespace = "ServicesController" } >> { span.db.system = "postgresql" && duration > 200ms }
```

Attributes of an SQL span:

| Attribute | Value |
| --- | --- |
| `db.system` | `postgresql` |
| `db.name` | Name of the database |
| `db.operation` | Operation, for example `SELECT` or `EXECUTE` |
| `db.statement` | Statement text with a placeholder in the position of each value: a value can be personal data |
| `db.collection.name` | Table name, if the statement is not a prepared statement |
| `db.response.returned_rows` | Number of rows that the statement returns |
| `db.response.affected_rows` | Number of rows that the statement changes |

Limits of the SQL spans:

- The span of a prepared statement has the name `EXECUTE <database>` and no
  table name. The instrumentation keeps the text of the 50 most recent
  prepared statements of each connection. The span of an older prepared
  statement has no `db.statement`.
- A statement longer than 10000 characters has no text in the span. Tempo
  keeps the first 2048 bytes of an attribute by default.
- A statement outside a request and outside a job is a trace of its own, for
  example a statement of a rake task.

## Error tracking

The Sentry integration is on in every environment that has the DSN of a
Sentry project in `SENTRY_DSN` (`config/initializers/sentry.rb`). Without
the variable, with an empty value, with spaces only or with `false`, the
integration is off. Sentry does not need tracing and does not need a log
collector. In the test environment, `.env.test` gives an empty value to the
variable.

The initializer is the only reader of the switch. The initializer sets
`config.sentry_enabled`, and the controllers and the views read the value.
The server and the browser report to the same Sentry project. The browser
gets the DSN from the meta tags of the page (`app/javascript/app/sentry.js`).

All variants and all instances report to one Sentry project. Four fields
tell the events apart:

| Field | Value | Source |
| --- | --- | --- |
| Tag `variant` | `marketplace`, `pl` or `whitelabel` | `MARKETPLACE_VARIANT` |
| Tag `instance` | Host of the instance | `ROOT_URL` |
| Environment | `production`, `staging` or `pr` | `SENTRY_ENVIRONMENT`, or the Rails environment |
| Release | Version or commit of the deploy | `MP_VERSION` |

An instance that runs with `RAILS_ENV=production` and without
`SENTRY_ENVIRONMENT` shows its events as `production` events.

With tracing on, an event of a request or of a Sidekiq job has the tag
`otel_trace_id`. The value is the id of the trace in the trace store and the
value of the field `trace_id` in the log entries. The trace id that Sentry
shows in the trace details is a different id.

An event has the tag also when the sampler does not send the trace. The
trace store does not have such a trace. The log entry with the same
`trace_id` shows the decision of the sampler: the field `trace_flags` is `00`.
An event of the browser does not have the tag.

Sentry gets these events:

- the exceptions of the requests and of the Sidekiq jobs,
- the errors that the code reports with `Rails.error.report`,
- the errors of the browser,
- the share of the requests that `SENTRY_TRACES_SAMPLE_RATE` sets, as
  transactions.

## Go from one signal to a different signal

- From a log entry to the trace: search the trace store for the `trace_id`
  of the entry.
- From a trace to the log entries:

  ```text
  {service=~"web|worker"} | json | trace_id = "<trace id>"
  ```

- From one entry of a request to all entries of the request:

  ```text
  {service="web"} | json | request_id = "<request id>"
  ```

- From a Sentry event of a request or of a Sidekiq job to the trace, with
  tracing on:
  1. Search the log store for the value of the tag `otel_trace_id`:

     ```text
     {service=~"web|worker"} | json | trace_id = "<value of otel_trace_id>"
     ```

  2. Read the field `trace_flags` of an entry. With the value `00` the trace
     store does not have the trace.
  3. With the value `01`, search the trace store for the value of the tag.
- An event of the browser does not have the tag `otel_trace_id`. For such an
  event, use the log entries.
- From a Sentry event to the log entries: use the time of the event and the
  tag `instance`. The query has no filter on the severity: an error of the
  browser gives no `ERROR` entry, and the request entry is an `INFO` entry.

  ```text
  {service=~"web|worker"} | json | mp_instance = "<host>"
  ```
