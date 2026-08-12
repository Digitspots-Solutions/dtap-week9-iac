import request from "supertest";
import app from "./index";

describe("GET /health", () => {
  it("returns 200 ok — this is the check CI runs before anything gets deployed", async () => {
    const res = await request(app).get("/health");
    expect(res.status).toBe(200);
    expect(res.body).toEqual({ status: "ok" });
  });
});

describe("GET /", () => {
  it("returns the deploy color so students can see Blue vs Green in the response", async () => {
    const res = await request(app).get("/");
    expect(res.status).toBe(200);
    expect(res.body).toHaveProperty("color");
  });
});
