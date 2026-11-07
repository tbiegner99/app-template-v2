// Package httpclient provides a thin wrapper over the standard library
// http.Client that propagates the current request's trace ID (see
// go_backend/src/logger) onto outbound requests, so a call from one
// backend service to another can still be correlated in log output — see
// inter-service calls.
//
// No new span/trace concept is introduced here: the receiving service's
// own middleware.Trace already reads X-Trace-Id if present (falling back
// to minting a new one) and always mints a fresh span ID for itself. This
// package only ensures that header is set on the way out.
package httpclient

import (
	"context"
	"net/http"

	"go_backend/src/logger"
)

// TraceHeader is the HTTP header used to propagate a trace ID between
// services. Must match the header middleware.Trace reads on the receiving
// side.
const TraceHeader = "X-Trace-Id"

// Client wraps *http.Client, propagating the trace ID from a request's
// context (if any) onto every outgoing request made via Do.
type Client struct {
	inner *http.Client
}

// New returns a Client. A nil inner client defaults to http.DefaultClient.
func New(inner *http.Client) *Client {
	if inner == nil {
		inner = http.DefaultClient
	}
	return &Client{inner: inner}
}

// Do sends req, first setting the TraceHeader from ctx's trace ID if one is
// present (logger.TraceIDFromContext) and the header isn't already set by
// the caller. It does not otherwise modify req.
func (c *Client) Do(ctx context.Context, req *http.Request) (*http.Response, error) {
	if req.Header.Get(TraceHeader) == "" {
		if traceID := logger.TraceIDFromContext(ctx); traceID != "" {
			req.Header.Set(TraceHeader, traceID)
		}
	}
	return c.inner.Do(req.WithContext(ctx))
}
