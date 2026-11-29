/// High-level categorization of files for storage analysis and cloud backup prioritization.
enum FileCategory {
  /// Video media files (.mp4, .mkv, .mov, etc.).
  video,

  /// Audio and music files (.mp3, .wav, .flac, etc.).
  audio,

  /// Images, photos, and digital graphics (.jpg, .png, .raw, .heic, etc.).
  image,

  /// Documents, text files, spreadsheets, and presentations (.pdf, .docx, .xlsx, etc.).
  document,

  /// Compressed archives and disk images (.zip, .rar, .7z, .iso, etc.).
  archive,

  /// Source code, configuration, and scripts (.dart, .py, .js, .json, etc.).
  code,

  /// Miscellaneous or uncategorized file types.
  other;

  /// User-friendly display label.
  String get displayName {
    switch (this) {
      case FileCategory.video:
        return 'Videos';
      case FileCategory.audio:
        return 'Audio & Music';
      case FileCategory.image:
        return 'Photos & Images';
      case FileCategory.document:
        return 'Documents';
      case FileCategory.archive:
        return 'Archives & Backups';
      case FileCategory.code:
        return 'Code & Configs';
      case FileCategory.other:
        return 'Other Files';
    }
  }

  /// Categorizes a file based on its file extension (with or without leading dot).
  static FileCategory fromExtension(String? extension) {
    if (extension == null || extension.isEmpty) return FileCategory.other;

    final ext = extension.startsWith('.') ? extension.substring(1).toLowerCase() : extension.toLowerCase();

    switch (ext) {
      // Video
      case 'mp4':
      case 'mkv':
      case 'mov':
      case 'avi':
      case 'wmv':
      case 'flv':
      case 'webm':
      case 'm4v':
      case '3gp':
      case 'm2ts':
      case 'mts':
        return FileCategory.video;

      // Audio
      case 'mp3':
      case 'wav':
      case 'flac':
      case 'aac':
      case 'ogg':
      case 'm4a':
      case 'wma':
      case 'alac':
      case 'aiff':
      case 'opus':
        return FileCategory.audio;

      // Images
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'webp':
      case 'svg':
      case 'bmp':
      case 'tiff':
      case 'tif':
      case 'heic':
      case 'heif':
      case 'raw':
      case 'cr2':
      case 'nef':
      case 'arw':
      case 'dng':
        return FileCategory.image;

      // Documents
      case 'pdf':
      case 'doc':
      case 'docx':
      case 'xls':
      case 'xlsx':
      case 'ppt':
      case 'pptx':
      case 'txt':
      case 'rtf':
      case 'csv':
      case 'epub':
      case 'pages':
      case 'numbers':
      case 'key':
      case 'md':
        return FileCategory.document;

      // Archives
      case 'zip':
      case 'rar':
      case '7z':
      case 'tar':
      case 'gz':
      case 'bz2':
      case 'xz':
      case 'iso':
      case 'dmg':
      case 'tgz':
        return FileCategory.archive;

      // Code
      case 'dart':
      case 'js':
      case 'ts':
      case 'py':
      case 'java':
      case 'cpp':
      case 'c':
      case 'cs':
      case 'h':
      case 'hpp':
      case 'html':
      case 'css':
      case 'scss':
      case 'json':
      case 'yaml':
      case 'yml':
      case 'xml':
      case 'sh':
      case 'bat':
      case 'ps1':
      case 'go':
      case 'rs':
      case 'rb':
      case 'php':
      case 'sql':
        return FileCategory.code;

      default:
        return FileCategory.other;
    }
  }
}
