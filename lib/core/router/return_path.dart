import 'routes.dart';

/// The sign-up location that remembers where the user was going.
///
/// The guard sends a signed-out visitor here instead of to the page the link
/// pointed at, so the target has to travel with them or it is lost.
String signupWithReturn(String target) =>
    '${Routes.signup}?from=${Uri.encodeQueryComponent(target)}';

/// The target carried in [from], when it is a path inside this app.
///
/// The value comes from a link, so anything that is not a plain in-app path is
/// dropped: an absolute URL, a scheme, or a protocol-relative `//host` would
/// turn the app into an open redirect.
String? safeReturnPath(String? from) {
  if (from == null || from.isEmpty) return null;
  if (!from.startsWith('/')) return null;
  if (from.startsWith('//')) return null;
  if (from.contains('://')) return null;
  if (from == Routes.signup || from.startsWith('${Routes.signup}?')) return null;
  if (from == Routes.resetPassword) return null;
  return from;
}
