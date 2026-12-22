/** @type {import('jest').Config} */
module.exports = {
  preset: "ts-jest",
  testEnvironment: "node",
  roots: ["<rootDir>/src"],
  // Emulator-backed tests run via `npm run test:emulator`.
  testPathIgnorePatterns: ["/node_modules/", "\\.emulator\\.test\\.ts$"],
};
