/**
 * Tests that need the Firestore and Storage emulators (`npm run test:emulator`).
 * The Storage SDK loads modules with import(), hence --experimental-vm-modules.
 */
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
