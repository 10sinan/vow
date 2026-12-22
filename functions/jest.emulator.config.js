/** Tests that need the Firestore emulator (`npm run test:emulator`). */
/** @type {import('jest').Config} */
module.exports = {
  preset: "ts-jest",
  testEnvironment: "node",
  roots: ["<rootDir>/src"],
  testMatch: ["**/*.emulator.test.ts"],
  testTimeout: 20000,
  // See test-stubs/jwks-rsa.js.
  moduleNameMapper: { "^jwks-rsa$": "<rootDir>/test-stubs/jwks-rsa.js" },
};
