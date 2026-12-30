import { Storage } from "firebase-admin/storage";

export type Bucket = ReturnType<Storage["bucket"]>;
/** A factory: without a configured bucket the lookup itself throws. */
export type BucketSource = () => Bucket;

/** Same limit as in storage.rules. */
const MAX_BYTES = 5 * 1024 * 1024;

/** All that is logged of a Storage error: its text may name the file. */
export const codeOf = (error: unknown): unknown => (error as { code?: unknown } | null)?.code ?? "unknown";

export interface ProofFile {
  size: number;
}

/** The files among `paths` that are proper photos, by the given key. */
export async function findPhotos(
  bucket: BucketSource,
  paths: ReadonlyMap<string, string>,
): Promise<Map<string, ProofFile>> {
  const found = await Promise.all(
    [...paths].map(async ([key, path]): Promise<[string, ProofFile] | null> => {
      const file = bucket().file(path);
      const [exists] = await file.exists();
      if (!exists) return null;
      const [metadata] = await file.getMetadata();
      const size = Number(metadata.size);
      return metadata.contentType === "image/jpeg" && size > 0 && size < MAX_BYTES ? [key, { size }] : null;
    }),
  );
  return new Map(found.filter((entry) => entry !== null));
}

export async function deletePhotos(bucket: BucketSource, paths: readonly string[]): Promise<void> {
  await Promise.all(paths.map((path) => bucket().file(path).delete({ ignoreNotFound: true })));
}

/** Deletes what was in a folder at `until`; what was uploaded there later stays. */
export async function deleteFilesUntil(bucket: BucketSource, prefix: string, until: number): Promise<void> {
  const [files] = await bucket().getFiles({ prefix });
  await Promise.all(
    files
      .filter((file) => Date.parse(String(file.metadata.timeCreated)) <= until)
      // The generation: a new file under the same name is another one.
      .map((file) => file.delete({ ignoreNotFound: true, ifGenerationMatch: file.metadata.generation })),
  );
}
