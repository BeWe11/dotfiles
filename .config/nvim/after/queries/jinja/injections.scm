; extends

; dbt models: parse the text around the Jinja tags as one SQL document
((content) @injection.content
  (#set! injection.language "sql")
  (#set! injection.combined))
