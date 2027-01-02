import 'package:flutter_test/flutter_test.dart';
import 'package:pingduck_app/core/constants/supabase_config.dart';

void main() {
  group('validateBackendConfig', () {
    const devUrl = 'https://dev-api.pingduck.app';
    const devKey = 'sb_publishable_dev_example';

    test('allows production builds against production host', () {
      expect(
        () => validateBackendConfig(
          env: 'prod',
          flavor: 'prod',
          url: 'https://$prodSupabaseHost',
          publishableKey: supabasePublishableKey,
        ),
        returnsNormally,
      );
    });

    test('allows dev builds pointed at a non-production backend', () {
      expect(
        () => validateBackendConfig(
          env: 'dev',
          flavor: 'dev',
          url: devUrl,
          publishableKey: devKey,
        ),
        returnsNormally,
      );
    });

    test('allows Windows dev builds (null flavor) with APP_ENV=dev and dev backend', () {
      expect(
        () => validateBackendConfig(
          env: 'dev',
          flavor: null,
          url: devUrl,
          publishableKey: devKey,
        ),
        returnsNormally,
      );
    });

    test('refuses dev flavor with missing URL or key', () {
      expect(
        () => validateBackendConfig(env: '', flavor: 'dev', url: '', publishableKey: devKey),
        throwsStateError,
      );
      expect(
        () => validateBackendConfig(env: 'dev', flavor: null, url: devUrl, publishableKey: ''),
        throwsStateError,
      );
    });

    test('refuses dev build pointed at production Supabase host', () {
      expect(
        () => validateBackendConfig(
          env: 'dev',
          flavor: 'dev',
          url: 'https://$prodSupabaseHost',
          publishableKey: devKey,
        ),
        throwsStateError,
      );
      expect(
        () => validateBackendConfig(
          env: 'dev',
          flavor: null,
          url: 'https://$prodSupabaseHost',
          publishableKey: devKey,
        ),
        throwsStateError,
      );
      expect(
        () => validateBackendConfig(
          env: '',
          flavor: 'dev',
          url: 'https://$prodSupabaseHost',
          publishableKey: devKey,
        ),
        throwsStateError,
      );
    });

    test('refuses dev build using the production publishable key', () {
      expect(
        () => validateBackendConfig(
          env: 'dev',
          flavor: 'dev',
          url: devUrl,
          publishableKey: supabasePublishableKey,
        ),
        throwsStateError,
      );
    });

    test('refuses dev build with an invalid URL', () {
      expect(
        () => validateBackendConfig(
          env: 'dev',
          flavor: 'dev',
          url: 'not-a-url',
          publishableKey: devKey,
        ),
        throwsStateError,
      );
    });
  });
}
