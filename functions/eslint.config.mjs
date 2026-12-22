import js from "@eslint/js";
import tseslint from "typescript-eslint";

export default tseslint.config(
  { ignores: ["lib/**", "node_modules/**", "*.config.*", "test-stubs/**", "scripts/**"] },
  js.configs.recommended,
  ...tseslint.configs.recommended,
);
