package httpclient

import (
	"context"
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"go_backend/src/logger"
)

func TestDo_PropagatesTraceIDFromContext(t *testing.T) {
	var gotHeader string
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		gotHeader = r.Header.Get(TraceHeader)
		w.WriteHeader(http.StatusOK)
	}))
	defer server.Close()

	ctx := logger.WithTraceID(context.Background(), "trace-123", "span-456")
	req, err := http.NewRequest(http.MethodGet, server.URL, nil)
	require.NoError(t, err)

	client := New(nil)
	resp, err := client.Do(ctx, req)
	require.NoError(t, err)
	defer resp.Body.Close()

	assert.Equal(t, "trace-123", gotHeader)
}

func TestDo_NoTraceIDInContext_HeaderNotSet(t *testing.T) {
	var gotHeader string
	sawHeader := false
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		gotHeader, sawHeader = r.Header.Get(TraceHeader), r.Header.Get(TraceHeader) != ""
		w.WriteHeader(http.StatusOK)
	}))
	defer server.Close()

	req, err := http.NewRequest(http.MethodGet, server.URL, nil)
	require.NoError(t, err)

	client := New(nil)
	resp, err := client.Do(context.Background(), req)
	require.NoError(t, err)
	defer resp.Body.Close()

	assert.False(t, sawHeader, "expected no trace header, got %q", gotHeader)
}

func TestDo_DoesNotOverrideExplicitHeader(t *testing.T) {
	var gotHeader string
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		gotHeader = r.Header.Get(TraceHeader)
		w.WriteHeader(http.StatusOK)
	}))
	defer server.Close()

	ctx := logger.WithTraceID(context.Background(), "trace-from-context", "span-456")
	req, err := http.NewRequest(http.MethodGet, server.URL, nil)
	require.NoError(t, err)
	req.Header.Set(TraceHeader, "explicit-trace-id")

	client := New(nil)
	resp, err := client.Do(ctx, req)
	require.NoError(t, err)
	defer resp.Body.Close()

	assert.Equal(t, "explicit-trace-id", gotHeader)
}
