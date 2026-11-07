package middleware

import (
	"bytes"
	"net/http"
	"time"

	"github.com/felixge/httpsnoop"
	"go.uber.org/zap"
	"go_backend/src/logger"
)

// maxCapturedReasonBytes bounds how much of a non-2xx response body is captured for logging —
// enough for a JSON error envelope like {"error":"..."}, not a full arbitrary payload.
const maxCapturedReasonBytes = 1024

// reasonCapturingWriter wraps http.ResponseWriter to buffer the first bytes written to the
// response body, but only while the status code is non-2xx — a 2xx response's body is never
// buffered, so this adds no overhead to the common case.
type reasonCapturingWriter struct {
	http.ResponseWriter
	statusCode int
	reason     bytes.Buffer
}

func (w *reasonCapturingWriter) WriteHeader(statusCode int) {
	w.statusCode = statusCode
	w.ResponseWriter.WriteHeader(statusCode)
}

func (w *reasonCapturingWriter) Write(b []byte) (int, error) {
	// http.ResponseWriter.Write implicitly calls WriteHeader(200) if it hasn't been called yet.
	if w.statusCode == 0 {
		w.statusCode = http.StatusOK
	}
	if w.statusCode >= 400 && w.reason.Len() < maxCapturedReasonBytes {
		remaining := maxCapturedReasonBytes - w.reason.Len()
		if remaining > len(b) {
			remaining = len(b)
		}
		w.reason.Write(b[:remaining])
	}
	return w.ResponseWriter.Write(b)
}

// RequestLog logs method, path, http_status, and duration for every request. A non-2xx response
// is logged at a higher severity (warn for 4xx, error for 5xx) than a successful one (debug),
// with the response body's leading bytes attached as `reason` — this is the single place a 4xx/5xx
// is guaranteed to be logged, regardless of whether the handler/domain that produced it also logs
// (constitution XVIII: datasource/controller-boundary logging must not depend on every caller
// forwarding it correctly).
func RequestLog(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		start := time.Now()
		capturing := &reasonCapturingWriter{ResponseWriter: w}
		metrics := httpsnoop.CaptureMetrics(next, capturing, r)

		fields := []zap.Field{
			zap.String("method", r.Method),
			zap.String("path", r.URL.Path),
			zap.Int("http_status", metrics.Code),
			zap.Int64("duration_ms", time.Since(start).Milliseconds()),
		}

		log := logger.LoggerFromContext(r.Context())
		switch {
		case metrics.Code >= 500:
			log.Error("request complete", append(fields, zap.String("reason", capturing.reason.String()))...)
		case metrics.Code >= 400:
			log.Warn("request complete", append(fields, zap.String("reason", capturing.reason.String()))...)
		default:
			log.Debug("request complete", fields...)
		}
	})
}
