/// Classification of storage drive hardware or mount types.
enum DriveType {
  /// Internal, non-removable hard disk drive (HDD) or solid-state drive (SSD).
  fixed,

  /// Removable storage media such as USB flash drives, SD cards, or external HDDs.
  removable,

  /// Network-attached storage (NAS) or remote shared directory (SMB, NFS, etc.).
  network,

  /// Optical disc media (CD-ROM, DVD, Blu-ray).
  optical,

  /// In-memory RAM disk.
  ramdisk,

  /// Unrecognized or unspecified drive type.
  unknown;

  /// Parses a string representation into a [DriveType].
  static DriveType fromString(String? value) {
    if (value == null) return DriveType.unknown;
    switch (value.toLowerCase().trim()) {
      case 'fixed':
      case 'internal':
        return DriveType.fixed;
      case 'removable':
      case 'external':
      case 'sdcard':
      case 'sd_card':
      case 'usb':
        return DriveType.removable;
      case 'network':
      case 'remote':
        return DriveType.network;
      case 'optical':
      case 'cdrom':
        return DriveType.optical;
      case 'ramdisk':
      case 'ram':
        return DriveType.ramdisk;
      default:
        return DriveType.unknown;
    }
  }
}
