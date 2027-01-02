// One port for the four emulators, so that one tunnel is enough (prompt 12).
// Only what the app needs gets through: no admin key ("Bearer owner" skips the
// Security Rules) and no emulator management routes. The emulators accept
// unsigned tokens, so this is for made-up data only.
import http from "node:http";
import http2 from "node:http2";

const HOST = "127.0.0.1";
// recaptchaConfig and passwordPolicy are asked for before a sign-up; the SDK
// needs the emulator's own answer, even though that is "not implemented".
const AUTH = /^\/(identitytoolkit|securetoken)\.googleapis\.com\/(v1\/(accounts:|token$|recaptchaParams$)|v2\/(recaptchaConfig|passwordPolicy|accounts:revokeToken)$)/;
// The Android SDK still uses the older addresses. The ones left out
// (downloadAccount, uploadAccount, setProjectConfig) are for administrators.
const AUTH_ANDROID = /^\/www\.googleapis\.com\/identitytoolkit\/v3\/relyingparty\/(createAuthUri|deleteAccount|emailLinkSignin|getAccountInfo|getOobConfirmationCode|getRecaptchaParam|resetPassword|sendVerificationCode|setAccountInfo|signupNewUser|verifyAssertion|verifyCustomToken|verifyPassword|verifyPhoneNumber)$/;
const SERVICES = {
  auth: { port: 9099, allowed: (path) => AUTH.test(path) || AUTH_ANDROID.test(path) },
  storage: { port: 9199, allowed: (path) => path.startsWith("/v0/b/") },
  functions: { port: 5001, allowed: (path) => /^\/demo-vow\/europe-west1\/[A-Za-z]+$/.test(path) },
};
const FIRESTORE = /^\/google\.firestore\.v1\.Firestore\/(Listen|Write|Commit|BatchGetDocuments|RunQuery|RunAggregationQuery)$/;
const DROPPED = new Set(["connection", "keep-alive", "transfer-encoding", "upgrade", "host", "http2-settings", "proxy-connection"]);

const keep = (headers) =>
  Object.fromEntries(Object.entries(headers).filter(([name]) => !name.startsWith(":") && !DROPPED.has(name)));

function toFirestore(stream, headers, session) {
  const upstream = session.request({
    ":method": headers[":method"],
    ":path": headers[":path"],
    ":scheme": "http",
    ":authority": `${HOST}:8080`,
    ...keep(headers),
  });
  let trailers = {};
  upstream.on("response", (answer, flags) => {
    if (stream.destroyed || stream.headersSent) return;
    const answered = keep(answer);
    // A refusal comes as headers alone, with the gRPC status in them. ngrok
    // loses that status, so it is sent at the end, as after a normal answer.
    if (flags & http2.constants.NGHTTP2_FLAG_END_STREAM) {
      trailers = Object.fromEntries(Object.entries(answered).filter(([name]) => name.startsWith("grpc-")));
      for (const name of Object.keys(trailers)) delete answered[name];
    }
    stream.respond({ ":status": answer[":status"], ...answered }, { waitForTrailers: true });
  });
  upstream.on("trailers", (t) => { trailers = keep(t); });
  stream.on("wantTrailers", () => stream.sendTrailers(trailers));
  upstream.on("error", () => { if (!stream.destroyed) stream.close(http2.constants.NGHTTP2_INTERNAL_ERROR); });
  // A phone that leaves must not keep its listeners open.
  stream.on("close", () => { if (!upstream.destroyed) upstream.close(http2.constants.NGHTTP2_CANCEL); });
  stream.pipe(upstream);
  upstream.pipe(stream);
}

function toHttp(stream, headers, service) {
  const upstream = http.request(
    {
      host: HOST,
      port: service.port,
      method: headers[":method"],
      path: headers[":path"],
      // Upload addresses are built from this; the phone knows them by it too.
      headers: { ...keep(headers), host: `${HOST}:${service.port}` },
    },
    (answer) => {
      if (stream.destroyed) return answer.destroy();
      stream.respond({ ":status": answer.statusCode, ...keep(answer.headers) });
      answer.pipe(stream);
    },
  );
  upstream.on("error", () => refuse(stream, 502));
  stream.on("close", () => upstream.destroy());
  stream.pipe(upstream);
}

function refuse(stream, status) {
  if (stream.destroyed) return;
  if (stream.headersSent) return stream.close();
  stream.respond({ ":status": status }, { endStream: true });
}

/** Starts the gateway; resolves with the server once it listens. */
export function startGateway(port) {
  let session;
  const firestore = () => {
    if (!session || session.closed || session.destroyed) {
      session = http2.connect(`http://${HOST}:8080`);
      session.on("error", () => {});
    }
    return session;
  };
  const server = http2.createServer();
  server.on("sessionError", () => {});
  server.on("stream", (stream, headers) => {
    stream.on("error", () => {});
    const path = headers[":path"].split("?")[0];
    if (/^(bearer|firebase)\s+owner$/i.test((headers.authorization ?? "").trim())) return refuse(stream, 403);
    if (FIRESTORE.test(path)) return toFirestore(stream, headers, firestore());
    const name = headers["x-vow-service"];
    const service = Object.hasOwn(SERVICES, name ?? "") ? SERVICES[name] : undefined;
    if (!service?.allowed(path)) {
      console.log(`Kapalı adres: ${headers[":method"]} ${name ?? "-"} ${path.slice(0, 120)}`);
      return refuse(stream, 404);
    }
    toHttp(stream, headers, service);
  });
  return new Promise((resolve, reject) => {
    server.once("error", reject);
    server.listen(port, HOST, () => resolve(server));
  });
}
