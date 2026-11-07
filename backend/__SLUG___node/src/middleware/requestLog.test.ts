import express from "express";
import request from "supertest";
import { describe, expect, it, vi } from "vitest";
import { requestLog } from "./requestLog";
import * as loggerModule from "../logger/logger";

function mockLogger() {
  const logger = { debug: vi.fn(), warn: vi.fn(), error: vi.fn() };
  vi.spyOn(loggerModule, "loggerFromContext").mockReturnValue(logger as any);
  return logger;
}

describe("requestLog middleware", () => {
  it("calls next and returns the response untouched", async () => {
    let called = false;
    const app = express();
    app.use(requestLog);
    app.get("/", (_req, res) => {
      called = true;
      res.sendStatus(200);
    });
    const res = await request(app).get("/");
    expect(called).toBe(true);
    expect(res.status).toBe(200);
  });

  it("passes through non-2xx statuses", async () => {
    const app = express();
    app.use(requestLog);
    app.get("/", (_req, res) => res.sendStatus(404));
    const res = await request(app).get("/");
    expect(res.status).toBe(404);
  });

  it("logs at debug level with no response body for a 2xx response", async () => {
    const logger = mockLogger();
    const app = express();
    app.use(requestLog);
    app.get("/", (_req, res) => res.json({ ok: true }));
    await request(app).get("/");
    expect(logger.debug).toHaveBeenCalledWith(
      expect.objectContaining({ http_status: 200 }),
      "request complete",
    );
    expect(logger.warn).not.toHaveBeenCalled();
    expect(logger.error).not.toHaveBeenCalled();
  });

  it("logs the response body at warn level for a 4xx response", async () => {
    const logger = mockLogger();
    const app = express();
    app.use(requestLog);
    app.post("/apps", (_req, res) => res.status(400).json({ error: "canvasWidth must be positive", trace_id: "t1" }));
    await request(app).post("/apps");
    expect(logger.warn).toHaveBeenCalledWith(
      expect.objectContaining({
        http_status: 400,
        reason: { error: "canvasWidth must be positive", trace_id: "t1" },
      }),
      "request complete",
    );
  });

  it("logs the response body at error level for a 5xx response", async () => {
    const logger = mockLogger();
    const app = express();
    app.use(requestLog);
    app.get("/", (_req, res) => res.status(500).json({ error: "internal server error", trace_id: "t2" }));
    await request(app).get("/");
    expect(logger.error).toHaveBeenCalledWith(
      expect.objectContaining({
        http_status: 500,
        reason: { error: "internal server error", trace_id: "t2" },
      }),
      "request complete",
    );
  });
});
