; extends

(section
  (request_separator
    value: (value) @name)
  (#set! "kind" "Interface")) @symbol

(request
  (method) @name
  (target_url) @name
  (#set! "kind" "Function")) @symbol
