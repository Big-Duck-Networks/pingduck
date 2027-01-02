/// Hostname of the production Supabase project. Non-prod builds are blocked
/// from talking to this host at startup.
const prodSupabaseHost = 'rumwtzzyrhzudguolasq.supabase.co';
const _prodSupabaseUrl = 'https://$prodSupabaseHost';
const _prodSupabasePublishableKey = 'sb_publishable_eWbf9jGpxBWQ6t7Vtz8r5A_mWfdmVrK';

/// Explicit environment override (`dev` or `prod`) via `--dart-define=APP_ENV=...`
/// or `--dart-define-from-file=env/dev.json`. Needed on platforms without
/// Flutter flavors (such as Windows desktop).
const appEnv = String.fromEnvironment('APP_ENV', defaultValue: '');

const _isExplicitNonProd = appEnv != '' && appEnv != 'prod';

/// Supabase / DuckStack backend the app talks to. The publishable key is meant
/// to ship in the app: RLS and the RPCs decide what it can do. Override both
/// with `--dart-define-from-file=env/dev.json` to point a build at dev.
const supabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: _isExplicitNonProd ? '' : _prodSupabaseUrl,
);

const supabasePublishableKey = String.fromEnvironment(
  'SUPABASE_PUBLISHABLE_KEY',
  defaultValue: _isExplicitNonProd ? '' : _prodSupabasePublishableKey,
);

/// Refuses to start a non-production build that is missing backend defines or
/// points at the production Supabase project.
void validateBackendConfig({
  String env = appEnv,
  String? flavor,
  String url = supabaseUrl,
  String publishableKey = supabasePublishableKey,
}) {
  final isNonProd = (env.isNotEmpty && env != 'prod') || (env.isEmpty && flavor == 'dev');
  if (!isNonProd) return;

  final trimmedUrl = url.trim();
  final trimmedKey = publishableKey.trim();
  if (trimmedUrl.isEmpty || trimmedKey.isEmpty) {
    throw StateError(
      'Non-prod build is missing SUPABASE_URL or SUPABASE_PUBLISHABLE_KEY. '
      'Copy pingduck_app/env/dev.json.example to pingduck_app/env/dev.json '
      'and pass --dart-define-from-file=env/dev.json.',
    );
  }

  final uri = Uri.tryParse(trimmedUrl);
  if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http') || uri.host.isEmpty) {
    throw StateError('Invalid SUPABASE_URL for non-prod build: "$trimmedUrl".');
  }

  if (uri.host.toLowerCase() == prodSupabaseHost) {
    throw StateError(
      'Refusing to start non-prod build against production host ($prodSupabaseHost). '
      'Pass --dart-define-from-file=env/dev.json with your dev DuckStack URL.',
    );
  }

  if (trimmedKey == _prodSupabasePublishableKey) {
    throw StateError(
      'Refusing to start non-prod build with the production publishable key. '
      'Set SUPABASE_PUBLISHABLE_KEY to your dev DuckStack key in pingduck_app/env/dev.json.',
    );
  }
}

/// Where an email confirmation link lands. The page there offers a
/// pingduck://auth-callback link back into the app, which works on any device.
/// Must be in the project's Redirect URLs allow list.
const confirmEmailRedirect = 'https://pingduck.app/confirmed';
