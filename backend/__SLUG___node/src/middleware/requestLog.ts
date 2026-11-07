import type { NextFunction, Request, Response } from "express";
import { loggerFromContext } from "../logger/logger";

/**
 * Logs method, path, status, and duration for every request. For non-2xx
 * responses, also captures and logs the JSON response body (the error
 * cause) — server errors (5xx) at "error" level, client errors (4xx) at
 * "warn" level — so failures are diagnosable from logs alone, without
 * needing to reproduce the request.
 */
export function requestLog(req: Request, res: Response, next: NextFunction): void {
  const start = Date.now();

  let responseBody: unknown;
  const originalJson = res.json.bind(res);
  res.json = ((body: unknown) => {
    responseBody = body;
    return originalJson(body);
  }) as Response["json"];

  res.on("finish", () => {
    const fields = {
      method: req.method,
      path: req.path,
      http_status: res.statusCode,
      duration_ms: Date.now() - start,
    };
    if (res.statusCode >= 500) {
      loggerFromContext().error({ ...fields, reason: responseBody }, "request complete");
    } else if (res.statusCode >= 400) {
      loggerFromContext().warn({ ...fields, reason: responseBody }, "request complete");
    } else {
      loggerFromContext().debug(fields, "request complete");
    }
  });
  next();
}
