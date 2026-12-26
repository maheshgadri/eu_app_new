// Custom domain routed to Railway (point api.asianlovedate.com CNAME to euapinew-production.up.railway.app).
// Until DNS is live, you can temporarily switch back to "https://euapinew-production.up.railway.app".
const String BASE_URL = "https://api.asianlovedate.com";
// test comment
/// Launch phase 1: Google sign-in + selfie only. Flip to true (and set
/// EMAIL_AUTH_ENABLED=true on the backend) to bring email signup/login back.
const bool EMAIL_AUTH_ENABLED = false;

/// Resolves relative backend `/uploads/...` paths and full CDN URLs (Cloudinary).
String resolvePhotoUrl(String url) {
  if (url.isEmpty) return '';
  if (url.startsWith('http://') || url.startsWith('https://')) return url;
  return '$BASE_URL$url';
}

/// Picks the primary photo URL, preferring remote CDN URLs over legacy `/uploads/`
/// paths when both exist.
String pickPrimaryPhotoUrl(Iterable<String> urls) {
  final nonEmpty = urls.where((u) => u.trim().isNotEmpty).toList();
  if (nonEmpty.isEmpty) return '';
  final chosen = nonEmpty.firstWhere(
    (u) => u.startsWith('http://') || u.startsWith('https://'),
    orElse: () => nonEmpty.first,
  );
  return resolvePhotoUrl(chosen);
}
