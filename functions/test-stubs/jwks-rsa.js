// Jest stub: firebase-admin's token verifier pulls in jwks-rsa → jose (ESM
// only), which Jest cannot load on Node 22. Tests never verify real tokens.
module.exports = function jwksClient() {
  return { getSigningKey: async () => { throw new Error("jwks-rsa stub"); } };
};
