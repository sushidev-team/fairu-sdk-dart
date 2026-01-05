import 'package:fairu_sdk_dart/fairu_sdk_dart.dart';
import 'package:test/test.dart';

void main() {
  group('FairuClientConfig', () {
    test('should use default values', () {
      final config = FairuClientConfig();

      expect(config.url, equals('https://fairu.app/graphql'));
      expect(config.fileProxyUrl, equals('https://files.fairu.app'));
      expect(config.timeout, equals(30000));
      expect(config.token, isNull);
    });

    test('should accept custom values', () {
      final config = FairuClientConfig(
        url: 'https://custom.api.com/graphql',
        token: 'test-token',
        fileProxyUrl: 'https://custom.files.com',
        timeout: 60000,
      );

      expect(config.url, equals('https://custom.api.com/graphql'));
      expect(config.token, equals('test-token'));
      expect(config.fileProxyUrl, equals('https://custom.files.com'));
      expect(config.timeout, equals(60000));
    });

    test('should support copyWith', () {
      final original = FairuClientConfig(token: 'original');
      final copy = original.copyWith(token: 'updated');

      expect(original.token, equals('original'));
      expect(copy.token, equals('updated'));
      expect(copy.url, equals(original.url));
    });
  });

  group('FileProxyBuilder', () {
    test('should build basic URL', () {
      final url = fileProxy('asset-123', 'image.jpg').build();

      expect(url, equals('https://files.fairu.app/asset-123/image.jpg'));
    });

    test('should build URL with width and height', () {
      final url = fileProxy('asset-123', 'image.jpg')
          .width(800)
          .height(600)
          .build();

      expect(
        url,
        equals(
            'https://files.fairu.app/asset-123/image.jpg?width=800&height=600'),
      );
    });

    test('should build URL with all parameters', () {
      final url = fileProxy('asset-123', 'image.jpg')
          .width(800)
          .height(600)
          .quality(85)
          .format(ImageFormat.webp)
          .fit(FitMode.cover)
          .build();

      expect(url, contains('width=800'));
      expect(url, contains('height=600'));
      expect(url, contains('quality=85'));
      expect(url, contains('format=webp'));
      expect(url, contains('fit=cover'));
    });

    test('should support focal point', () {
      final url = fileProxy('asset-123', 'image.jpg')
          .focal(50, 30, zoom: 1.5)
          .build();

      expect(url, contains('focal=50-30-1.5'));
    });

    test('should support raw mode', () {
      final url = fileProxy('asset-123', 'image.jpg').raw(true).build();

      expect(url, contains('raw=true'));
    });

    test('should encode special characters in filename', () {
      final url = fileProxy('asset-123', 'my image.jpg').build();

      expect(url, contains('my%20image.jpg'));
    });

    test('should validate width range', () {
      expect(
        () => fileProxy('id', 'image.jpg').width(0),
        throwsArgumentError,
      );
      expect(
        () => fileProxy('id', 'image.jpg').width(7000),
        throwsArgumentError,
      );
    });

    test('should validate quality range', () {
      expect(
        () => fileProxy('id', 'image.jpg').quality(0),
        throwsArgumentError,
      );
      expect(
        () => fileProxy('id', 'image.jpg').quality(101),
        throwsArgumentError,
      );
    });

    test('should support custom base URL', () {
      final url = fileProxy(
        'asset-123',
        'image.jpg',
        baseUrl: 'https://custom.cdn.com',
      ).build();

      expect(url, startsWith('https://custom.cdn.com/'));
    });
  });

  group('FileProxyUtils', () {
    test('should build meta URL', () {
      final url = FileProxyUtils.meta('asset-123');

      expect(url, equals('https://files.fairu.app/meta/asset-123'));
    });

    test('should build HLS URL', () {
      final url = FileProxyUtils.hls('tenant-id', 'asset-id', 'playlist.m3u8');

      expect(
        url,
        equals(
            'https://files.fairu.app/hls/tenant-id/asset-id/playlist.m3u8'),
      );
    });
  });

  group('PaginatorInfo', () {
    test('should parse from JSON', () {
      final json = {
        'total': 100,
        'count': 20,
        'perPage': 20,
        'currentPage': 1,
        'lastPage': 5,
        'hasMorePages': true,
      };

      final info = PaginatorInfo.fromJson(json);

      expect(info.total, equals(100));
      expect(info.count, equals(20));
      expect(info.perPage, equals(20));
      expect(info.currentPage, equals(1));
      expect(info.lastPage, equals(5));
      expect(info.hasMorePages, isTrue);
    });

    test('should handle missing values with defaults', () {
      final info = PaginatorInfo.fromJson({});

      expect(info.total, equals(0));
      expect(info.perPage, equals(20));
      expect(info.currentPage, equals(1));
      expect(info.hasMorePages, isFalse);
    });
  });

  group('FairuError', () {
    test('should create basic error', () {
      final error = FairuError('Something went wrong');

      expect(error.message, equals('Something went wrong'));
      expect(error.code, isNull);
    });

    test('should create error with code', () {
      final error = FairuError('Network failed', code: 'NETWORK_ERROR');

      expect(error.code, equals('NETWORK_ERROR'));
      expect(error.isNetworkError, isTrue);
    });
  });

  group('ValidationError', () {
    test('should store validation errors', () {
      final error = ValidationError(
        'Validation failed',
        validationErrors: {
          'name': ['Name is required', 'Name is too short'],
          'email': ['Invalid email format'],
        },
      );

      expect(error.fields, contains('name'));
      expect(error.fields, contains('email'));
      expect(error.getFieldErrors('name'), hasLength(2));
      expect(error.getFirstFieldError('email'), equals('Invalid email format'));
      expect(error.hasFieldError('name'), isTrue);
      expect(error.hasFieldError('unknown'), isFalse);
      expect(error.allMessages, hasLength(3));
    });
  });

  group('AuthenticationError', () {
    test('should detect expired token', () {
      final error = AuthenticationError('Token has expired');

      expect(error.isTokenExpired, isTrue);
      expect(error.isMissingToken, isFalse);
    });

    test('should detect missing token', () {
      final error = AuthenticationError('Token is missing');

      expect(error.isTokenExpired, isFalse);
      expect(error.isMissingToken, isTrue);
    });
  });
}
