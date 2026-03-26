import { defineConfig } from "@playwright/test";

export default defineConfig({
  webServer: {
    command: "bun run dev",
    port: 5173,
    reuseExistingServer: true,
  },
  testDir: "e2e",
});
