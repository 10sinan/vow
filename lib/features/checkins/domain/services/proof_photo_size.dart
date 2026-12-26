/// The longest edge of a stored photo in pixels (BR-06).
const maxProofEdge = 1920;

/// The size a photo is stored in: the same shape, never enlarged.
({int width, int height}) proofPhotoSize(int width, int height) {
  final longest = width > height ? width : height;
  if (longest <= maxProofEdge) return (width: width, height: height);
  int scaled(int edge) {
    final value = (edge * maxProofEdge / longest).round();
    return value < 1 ? 1 : value;
  }

  return (width: scaled(width), height: scaled(height));
}
