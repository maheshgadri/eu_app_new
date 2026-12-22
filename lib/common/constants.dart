// Custom domain routed to Railway (point api.asianlovedate.com CNAME to euapinew-production.up.railway.app).
// Until DNS is live, you can temporarily switch back to "https://euapinew-production.up.railway.app".
const String BASE_URL = "https://api.asianlovedate.com";

/// Launch phase 1: Google sign-in + selfie only. Flip to true (and set
/// EMAIL_AUTH_ENABLED=true on the backend) to bring email signup/login back.
const bool EMAIL_AUTH_ENABLED = false;

/// Resolves relative backend `/uploads/...` paths and full CDN URLs (Cloudinary).
String resolvePhotoUrl(String url) {
  if (url.isEmpty) return '';
  if (url.startsWith('http://') || url.startsWith('https://')) return url;
  return '$BASE_URL$url';
}
