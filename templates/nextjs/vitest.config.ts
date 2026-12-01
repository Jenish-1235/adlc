import { configDefaults, defineConfig } from "vitest/config"

export default defineConfig({
  resolve: { alias: { "@": new URL("./src", import.meta.url).pathname } },
  // .adlc links to the ADLC repo, whose templates have their own tests.
  test: { exclude: [...configDefaults.exclude, ".adlc/**"] },
})
