import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../client/fairu_client.dart';
import '../errors/fairu_error.dart';

/// Upload progress information.
class UploadProgress {
  final int loaded;
  final int total;
  final double percentage;

  UploadProgress({
    required this.loaded,
    required this.total,
    required this.percentage,
  });
}

/// Upload status.
enum UploadStatus {
  preparing,
  uploading,
  syncing,
  completed,
  failed,
}

/// Result of a successful upload.
class UploadResult {
  final String id;
  final String? uploadUrl;
  final String? syncUrl;
  final String? mime;

  UploadResult({
    required this.id,
    this.uploadUrl,
    this.syncUrl,
    this.mime,
  });

  factory UploadResult.fromJson(Map<String, dynamic> json) {
    return UploadResult(
      id: json['id'] as String,
      uploadUrl: json['upload_url'] as String?,
      syncUrl: json['sync_url'] as String?,
      mime: json['mime'] as String?,
    );
  }
}

/// Operations for file uploads.
class UploadOperations {
  final FairuClient _client;

  final http.Client _transport;
  UploadOperations(this._client, {http.Client? transport})
      : _transport = transport ?? http.Client();

  void close() => _transport.close();

  Future<void> _sync(String url) async {
    final result = await _transport.get(Uri.parse(url));
    if (result.statusCode < 200 || result.statusCode >= 300) {
      throw FairuError('Upload synchronization failed');
    }
  }

  /// Simple file upload.
  ///
  /// Returns an [UploadResult] containing the file ID and URLs.
  ///
  /// [file] - The file to upload (File on mobile/desktop, Uint8List for web)
  /// [filename] - The name of the file
  /// [folderId] - Optional folder ID to upload to
  /// [alt] - Optional alt text
  /// [caption] - Optional caption
  /// [description] - Optional description
  /// [onProgress] - Optional progress callback
  /// [onStatusChange] - Optional status change callback
  Future<UploadResult> simple({
    required dynamic file,
    required String filename,
    String? folderId,
    String? alt,
    String? caption,
    String? description,
    String? focalPoint,
    String? copyright,
    void Function(UploadProgress)? onProgress,
    void Function(UploadStatus)? onStatusChange,
  }) async {
    onStatusChange?.call(UploadStatus.preparing);

    // Determine file size
    int fileSize;
    if (file is File) {
      fileSize = await file.length();
    } else if (file is Uint8List) {
      fileSize = file.length;
    } else {
      throw ArgumentError('File must be a File or Uint8List');
    }

    // Create upload link
    const mutation = r'''
      mutation CreateFairuUploadLink(
        $type: FairuUploadType
        $folder: ID
        $filename: String!
        $fileSize: Int
        $alt: String
        $caption: String
        $description: String
        $focal_point: String
        $copyright: String
      ) {
        createFairuUploadLink(
          type: $type
          folder: $folder
          filename: $filename
          fileSize: $fileSize
          alt: $alt
          caption: $caption
          description: $description
          focal_point: $focal_point
          copyright: $copyright
        ) {
          id
          upload_url
          sync_url
          mime
        }
      }
    ''';

    final linkResult = await _client.mutate(mutation, variables: {
      'type': 'STANDARD',
      'folder': folderId,
      'filename': filename,
      'fileSize': fileSize,
      'alt': alt,
      'caption': caption,
      'description': description,
      'focal_point': focalPoint,
      'copyright': copyright,
    });

    final linkData =
        linkResult.data?['createFairuUploadLink'] as Map<String, dynamic>?;

    if (linkData == null) {
      throw FairuError('Failed to create upload link');
    }

    final uploadResult = UploadResult.fromJson(linkData);

    if (uploadResult.uploadUrl == null) {
      throw FairuError('No upload URL returned');
    }

    // Upload file
    onStatusChange?.call(UploadStatus.uploading);

    final stream = file is File
        ? file.openRead()
        : Stream<List<int>>.value(file as Uint8List);
    final request =
        _UploadRequest(Uri.parse(uploadResult.uploadUrl!), stream, fileSize);
    request.headers['Content-Type'] =
        uploadResult.mime ?? 'application/octet-stream';
    final response = await _transport.send(request);
    await response.stream.drain<void>();

    if (response.statusCode < 200 || response.statusCode >= 300) {
      onStatusChange?.call(UploadStatus.failed);
      throw FairuError('Upload failed with status ${response.statusCode}');
    }

    onProgress?.call(
        UploadProgress(loaded: fileSize, total: fileSize, percentage: 100));
    // Sync if sync URL is provided
    if (uploadResult.syncUrl != null) {
      onStatusChange?.call(UploadStatus.syncing);
      await _sync(uploadResult.syncUrl!);
    }

    onStatusChange?.call(UploadStatus.completed);
    return uploadResult;
  }

  /// Initialize a multipart upload for large files.
  Future<MultipartUploadSession> initMultipart({
    required String filename,
    required int fileSize,
    String? folderId,
    String? contentType,
    String? alt,
    String? caption,
    String? description,
    String? copyright,
  }) async {
    const mutation = r'''
      mutation InitFairuMultipartUpload(
        $filename: String!
        $folder: ID
        $fileSize: Int
        $contentType: String
        $alt: String
        $caption: String
        $description: String
        $copyright: String
      ) {
        initFairuMultipartUpload(
          filename: $filename
          folder: $folder
          fileSize: $fileSize
          contentType: $contentType
          alt: $alt
          caption: $caption
          description: $description
          copyright: $copyright
        ) {
          id
          uploadId
          partSize
          totalParts
          sync_url
          parts {
            partNumber
            uploadUrl
          }
        }
      }
    ''';

    final result = await _client.mutate(mutation, variables: {
      'filename': filename,
      'folder': folderId,
      'fileSize': fileSize,
      'contentType': contentType,
      'alt': alt,
      'caption': caption,
      'description': description,
      'copyright': copyright,
    });

    final data =
        result.data?['initFairuMultipartUpload'] as Map<String, dynamic>?;

    if (data == null) {
      throw FairuError('Failed to initialize multipart upload');
    }

    return MultipartUploadSession(
      transport: _transport,
      client: _client,
      fileId: data['id'] as String,
      uploadId: data['uploadId'] as String,
      partSize: data['partSize'] as int? ?? 5 * 1024 * 1024,
      totalParts: data['totalParts'] as int?,
      syncUrl: data['sync_url'] as String?,
      parts: (data['parts'] as List?)
              ?.map((p) => MultipartPart(
                    partNumber: p['partNumber'] as int,
                    uploadUrl: p['uploadUrl'] as String,
                  ))
              .toList() ??
          [],
    );
  }
}

/// Represents a part in a multipart upload.
class MultipartPart {
  final int partNumber;
  final String uploadUrl;
  String? etag;

  MultipartPart({
    required this.partNumber,
    required this.uploadUrl,
    this.etag,
  });
}

/// Session for managing a multipart upload.
class MultipartUploadSession {
  final FairuClient client;
  final http.Client? transport;
  final String fileId;
  final String uploadId;
  final int partSize;
  final int? totalParts;
  final String? syncUrl;
  final List<MultipartPart> parts;

  final List<MultipartPart> completedParts = [];
  bool _aborted = false;

  MultipartUploadSession({
    required this.client,
    required this.fileId,
    required this.uploadId,
    required this.partSize,
    this.totalParts,
    this.syncUrl,
    this.transport,
    required this.parts,
  });

  /// Get a presigned URL for a specific part.
  Future<MultipartPart> getPartUrl(int partNumber) async {
    const mutation = r'''
      mutation GetFairuMultipartPartUrl($fileId: ID!, $uploadId: String!, $partNumber: Int!) {
        getFairuMultipartPartUrl(fileId: $fileId, uploadId: $uploadId, partNumber: $partNumber) {
          partNumber
          uploadUrl
        }
      }
    ''';

    final result = await client.mutate(mutation, variables: {
      'fileId': fileId,
      'uploadId': uploadId,
      'partNumber': partNumber,
    });

    final data =
        result.data?['getFairuMultipartPartUrl'] as Map<String, dynamic>?;

    if (data == null) {
      throw FairuError('Failed to get part URL');
    }

    return MultipartPart(
      partNumber: data['partNumber'] as int,
      uploadUrl: data['uploadUrl'] as String,
    );
  }

  /// Upload a part.
  Future<String> uploadPart(MultipartPart part, Uint8List data) async {
    if (_aborted) {
      throw FairuError('Upload was aborted');
    }

    final response = await (transport?.put ?? http.put)(
      Uri.parse(part.uploadUrl),
      body: data,
      headers: {'Content-Type': 'application/octet-stream'},
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw FairuError('Part upload failed with status ${response.statusCode}');
    }

    // Extract ETag from response headers
    final etag = response.headers['etag'] ?? response.headers['ETag'] ?? '';
    part.etag = etag.replaceAll('"', '');
    completedParts.add(part);

    return part.etag!;
  }

  /// Complete the multipart upload.
  Future<UploadResult> complete() async {
    if (_aborted) {
      throw FairuError('Upload was aborted');
    }

    const mutation = r'''
      mutation CompleteFairuMultipartUpload($fileId: ID!, $uploadId: String!, $parts: [FairuMultipartPartInput!]!) {
        completeFairuMultipartUpload(fileId: $fileId, uploadId: $uploadId, parts: $parts) {
          id
          upload_url
          sync_url
          mime
        }
      }
    ''';

    final partsInput = completedParts
        .map((p) => {
              'partNumber': p.partNumber,
              'etag': p.etag,
            })
        .toList();

    final result = await client.mutate(mutation, variables: {
      'fileId': fileId,
      'uploadId': uploadId,
      'parts': partsInput,
    });

    final data =
        result.data?['completeFairuMultipartUpload'] as Map<String, dynamic>?;

    if (data == null) {
      throw FairuError('Failed to complete multipart upload');
    }

    // Sync if sync URL is provided
    final resultSyncUrl = data['sync_url'] as String?;
    if (resultSyncUrl != null) {
      final sync = await (transport?.get ?? http.get)(Uri.parse(resultSyncUrl));
      if (sync.statusCode < 200 || sync.statusCode >= 300) {
        throw FairuError('Upload synchronization failed');
      }
    }

    return UploadResult.fromJson(data);
  }

  /// Abort the multipart upload.
  Future<bool> abort() async {
    _aborted = true;

    const mutation = r'''
      mutation AbortFairuMultipartUpload($fileId: ID!, $uploadId: String!) {
        abortFairuMultipartUpload(fileId: $fileId, uploadId: $uploadId)
      }
    ''';

    final result = await client.mutate(mutation, variables: {
      'fileId': fileId,
      'uploadId': uploadId,
    });

    return result.data?['abortFairuMultipartUpload'] as bool? ?? false;
  }
}

class _UploadRequest extends http.BaseRequest {
  final Stream<List<int>> _bytes;
  _UploadRequest(Uri url, this._bytes, int size) : super('PUT', url) {
    contentLength = size;
  }
  @override
  http.ByteStream finalize() {
    super.finalize();
    return http.ByteStream(_bytes);
  }
}
