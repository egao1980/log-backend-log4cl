# log-backend-log4cl

[log4cl](https://github.com/sharplispers/log4cl) backend for [`log-protocol`](https://github.com/egao1980/log-protocol). Not the protocol — product backends stay in their own repos.

Loading the system binds `*log-backend*` (`use-log4cl-backend`).

```lisp
(asdf:load-system "log-backend-log4cl")
(stack-log:configure :level :info :layout :text)
(stack-log:info "started" :port 8080)
```

With no `:stream` or `:file`, records go to **standard error**: the current `*error-output*` at each write. Standard output is the wire of a stdio JSON-RPC / MCP server; to log there, or to a file:

```lisp
(log-backend-log4cl:use-log4cl-backend :stream *standard-output*)
(log-backend-log4cl:use-log4cl-backend :file "app.log")   ; appends
```

In-protocol default writer is `stream-log-backend`. Alternate: [`log-backend-vom`](https://github.com/egao1980/log-backend-vom).

Part of [cl-stack](https://github.com/egao1980/cl-stack). Cookbook: [logging.md](https://github.com/egao1980/cl-stack/blob/main/docs/cookbooks/logging.md).

## License

MIT — see [LICENSE](LICENSE).
