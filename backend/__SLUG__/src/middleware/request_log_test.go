package middleware

import (
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"go.uber.org/zap"
	"go.uber.org/zap/zapcore"
	"go.uber.org/zap/zaptest/observer"
	"go_backend/src/logger"
)

func TestRequestLog_CallsNextAndReturnsResponse(t *testing.T) {
	called := false
	next := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		called = true
		w.WriteHeader(http.StatusOK)
	})
	handler := RequestLog(next)
	req := httptest.NewRequest(http.MethodGet, "/test", nil)
	rr := httptest.NewRecorder()
	handler.ServeHTTP(rr, req)
	assert.True(t, called)
	assert.Equal(t, http.StatusOK, rr.Code)
}

func TestRequestLog_PassesThroughStatus(t *testing.T) {
	next := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusNotFound)
	})
	handler := RequestLog(next)
	req := httptest.NewRequest(http.MethodGet, "/", nil)
	rr := httptest.NewRecorder()
	handler.ServeHTTP(rr, req)
	assert.Equal(t, http.StatusNotFound, rr.Code)
}

func withObservedLogger(req *http.Request) (*http.Request, *observer.ObservedLogs) {
	core, observed := observer.New(zapcore.DebugLevel)
	ctx := logger.WithLogger(req.Context(), zap.New(core))
	return req.WithContext(ctx), observed
}

func TestRequestLog_LogsSuccessAtDebugWithoutReason(t *testing.T) {
	next := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
		_, _ = w.Write([]byte(`{"ok":true}`))
	})
	req, observed := withObservedLogger(httptest.NewRequest(http.MethodGet, "/widgets", nil))
	RequestLog(next).ServeHTTP(httptest.NewRecorder(), req)

	require.Equal(t, 1, observed.Len())
	entry := observed.All()[0]
	assert.Equal(t, zapcore.DebugLevel, entry.Level)
	fields := entry.ContextMap()
	assert.EqualValues(t, http.StatusOK, fields["http_status"])
	_, hasReason := fields["reason"]
	assert.False(t, hasReason, "a 2xx response must not carry a captured reason field")
}

func TestRequestLog_Logs4xxAtWarnWithReason(t *testing.T) {
	next := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusUnauthorized)
		_, _ = w.Write([]byte(`{"error":"missing session cookie"}`))
	})
	req, observed := withObservedLogger(httptest.NewRequest(http.MethodGet, "/me", nil))
	RequestLog(next).ServeHTTP(httptest.NewRecorder(), req)

	require.Equal(t, 1, observed.Len())
	entry := observed.All()[0]
	assert.Equal(t, zapcore.WarnLevel, entry.Level)
	fields := entry.ContextMap()
	assert.EqualValues(t, http.StatusUnauthorized, fields["http_status"])
	assert.Equal(t, `{"error":"missing session cookie"}`, fields["reason"])
}

func TestRequestLog_Logs5xxAtErrorWithReason(t *testing.T) {
	next := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusInternalServerError)
		_, _ = w.Write([]byte(`{"error":"db unavailable"}`))
	})
	req, observed := withObservedLogger(httptest.NewRequest(http.MethodPost, "/sync/v1/pull", nil))
	RequestLog(next).ServeHTTP(httptest.NewRecorder(), req)

	require.Equal(t, 1, observed.Len())
	entry := observed.All()[0]
	assert.Equal(t, zapcore.ErrorLevel, entry.Level)
	fields := entry.ContextMap()
	assert.EqualValues(t, http.StatusInternalServerError, fields["http_status"])
	assert.Equal(t, `{"error":"db unavailable"}`, fields["reason"])
}

func TestRequestLog_TruncatesLongReason(t *testing.T) {
	longBody := make([]byte, maxCapturedReasonBytes*2)
	for i := range longBody {
		longBody[i] = 'x'
	}
	next := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusBadGateway)
		_, _ = w.Write(longBody)
	})
	req, observed := withObservedLogger(httptest.NewRequest(http.MethodGet, "/", nil))
	RequestLog(next).ServeHTTP(httptest.NewRecorder(), req)

	require.Equal(t, 1, observed.Len())
	reason, _ := observed.All()[0].ContextMap()["reason"].(string)
	assert.LessOrEqual(t, len(reason), maxCapturedReasonBytes)
}

func TestRequestLog_ImplicitOKStatusNotTreatedAsError(t *testing.T) {
	next := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		// No explicit WriteHeader call — Write() implicitly sends 200, matching how
		// json.NewEncoder(w).Encode(...) is used throughout the domain controllers.
		_, _ = w.Write([]byte(`{"ok":true}`))
	})
	req, observed := withObservedLogger(httptest.NewRequest(http.MethodGet, "/", nil))
	RequestLog(next).ServeHTTP(httptest.NewRecorder(), req)

	require.Equal(t, 1, observed.Len())
	entry := observed.All()[0]
	assert.Equal(t, zapcore.DebugLevel, entry.Level)
	assert.EqualValues(t, http.StatusOK, entry.ContextMap()["http_status"])
}
