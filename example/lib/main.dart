import 'dart:async';
import 'package:flutter/material.dart';
import 'package:storage_analysis/storage_analysis.dart';

void main() {
  runApp(const StorageAnalysisExampleApp());
}

class StorageAnalysisExampleApp extends StatelessWidget {
  const StorageAnalysisExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Storage Analysis Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3B82F6),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const StorageDashboardScreen(),
    );
  }
}

class StorageDashboardScreen extends StatefulWidget {
  const StorageDashboardScreen({super.key});

  @override
  State<StorageDashboardScreen> createState() => _StorageDashboardScreenState();
}

class _StorageDashboardScreenState extends State<StorageDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  StorageSpace? _primaryStorage;
  List<StorageDrive> _drives = [];
  String _platformVersion = 'Loading...';
  bool _isLoading = true;
  String? _errorMessage;

  // Inspector state
  final TextEditingController _scanPathController = TextEditingController();
  StreamSubscription<StorageScanProgress>? _scanSubscription;
  StorageScanProgress? _scanProgress;
  bool _isScanning = false;
  List<StorageFileCandidate> _candidates = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadStorageData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scanSubscription?.cancel();
    _scanPathController.dispose();
    super.dispose();
  }

  Future<void> _loadStorageData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final platform = await StorageAnalysis.getPlatformVersion() ?? 'Unknown Platform';
      final storage = await StorageAnalysis.getStorageSpace();
      final drives = await StorageAnalysis.getDrives();

      if (!mounted) return;

      setState(() {
        _platformVersion = platform;
        _primaryStorage = storage;
        _drives = drives;
        _isLoading = false;

        if (_scanPathController.text.isEmpty && drives.isNotEmpty) {
          _scanPathController.text = drives.first.mountPath;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Error loading storage info: $e';
        _isLoading = false;
      });
    }
  }

  void _startDirectoryScan() {
    final path = _scanPathController.text.trim();
    if (path.isEmpty) return;

    _scanSubscription?.cancel();

    setState(() {
      _isScanning = true;
      _scanProgress = null;
      _candidates = [];
    });

    final stream = StorageAnalysis.inspectDirectory(
      directoryPath: path,
      recursive: true,
      minSizeToFlag: 5 * 1024 * 1024, // Flag files > 5MB
      maxCandidates: 100,
    );

    _scanSubscription = stream.listen(
      (progress) {
        if (!mounted) return;
        setState(() {
          _scanProgress = progress;
          _candidates = List.of(progress.candidates);
          if (progress.isCompleted) {
            _isScanning = false;
          }
        });
      },
      onError: (dynamic error) {
        if (!mounted) return;
        setState(() {
          _isScanning = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Scan error: $error')),
        );
      },
      onDone: () {
        if (!mounted) return;
        setState(() {
          _isScanning = false;
        });
      },
    );
  }

  void _toggleCandidateSelection(int index) {
    setState(() {
      final candidate = _candidates[index];
      _candidates[index] = candidate.copyWith(isSelected: !candidate.isSelected);
    });
  }

  void _selectAllCandidates(bool select) {
    setState(() {
      _candidates = _candidates.map((c) => c.copyWith(isSelected: select)).toList();
    });
  }

  void _showMigrationDialog() {
    final selectedFiles = _candidates.where((c) => c.isSelected).toList();
    if (selectedFiles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one file to migrate.')),
      );
      return;
    }

    final totalSelectedBytes = selectedFiles.fold<int>(0, (sum, item) => sum + item.sizeInBytes);
    final formattedTotal = ByteFormatter.format(totalSelectedBytes);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.cloud_upload_outlined, size: 44, color: Colors.blue),
        title: const Text('Migrate Files to Cloud'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ready to offload ${selectedFiles.length} file(s) to cloud storage:'),
            const SizedBox(height: 8),
            Text(
              'Total Space Reclaimed: $formattedTotal',
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 12),
            Container(
              constraints: const BoxConstraints(maxHeight: 160),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: selectedFiles.length,
                itemBuilder: (context, idx) {
                  final f = selectedFiles[idx];
                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.insert_drive_file, size: 18),
                    title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: Text(f.formattedSize),
                  );
                },
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            icon: const Icon(Icons.cloud_upload),
            label: const Text('Start Upload'),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.green,
                  content: Text('Simulated cloud offload started for ${selectedFiles.length} files ($formattedTotal)!'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.pie_chart_outline),
            SizedBox(width: 8),
            Text('Storage Analysis'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload storage data',
            onPressed: _loadStorageData,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.storage), text: 'Drives & Capacity'),
            Tab(icon: Icon(Icons.search), text: 'File Inspector & Cloud'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: Colors.red),
                      const SizedBox(height: 12),
                      Text(_errorMessage!),
                      const SizedBox(height: 16),
                      FilledButton(onPressed: _loadStorageData, child: const Text('Retry')),
                    ],
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildDrivesTab(),
                    _buildInspectorTab(),
                  ],
                ),
    );
  }

  Widget _buildDrivesTab() {
    return RefreshIndicator(
      onRefresh: _loadStorageData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Platform Badge
          Center(
            child: Chip(
              avatar: const Icon(Icons.devices, size: 18),
              label: Text(_platformVersion),
            ),
          ),
          const SizedBox(height: 12),

          // Primary Storage Summary Card
          if (_primaryStorage != null) ...[
            _buildPrimaryStorageCard(_primaryStorage!),
            const SizedBox(height: 20),
          ],

          // Drives Header
          Row(
            children: [
              const Icon(Icons.dns, size: 20),
              const SizedBox(width: 8),
              Text(
                'Available Drives & Volumes (${_drives.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Drives List
          if (_drives.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No disk drives detected.'),
              ),
            )
          else
            ..._drives.map(_buildDriveCard),
        ],
      ),
    );
  }

  Widget _buildPrimaryStorageCard(StorageSpace storage) {
    final usedRatio = (storage.totalBytes > 0) ? (storage.usedBytes / storage.totalBytes).clamp(0.0, 1.0) : 0.0;
    final progressColor = storage.isLowOnSpace ? Colors.red : (usedRatio > 0.85 ? Colors.orange : Colors.blue);

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Device Primary Storage', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                if (storage.isLowOnSpace)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.red.shade100, borderRadius: BorderRadius.circular(4)),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.warning, color: Colors.red, size: 16),
                        SizedBox(width: 4),
                        Text('Low Space', style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: usedRatio,
                minHeight: 12,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Used: ${storage.usedFormatted} (${storage.usedPercent.toStringAsFixed(1)}%)'),
                Text('Free: ${storage.availableFormatted} (${storage.availablePercent.toStringAsFixed(1)}%)'),
                Text('Total: ${storage.totalFormatted}', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDriveCard(StorageDrive drive) {
    final usedRatio = (drive.totalBytes > 0) ? (drive.usedBytes / drive.totalBytes).clamp(0.0, 1.0) : 0.0;
    final progressColor = drive.isLowOnSpace ? Colors.red : (usedRatio > 0.85 ? Colors.orange : Colors.teal);

    IconData driveIcon = Icons.storage;
    if (drive.isRemovable) driveIcon = Icons.usb;
    if (drive.driveType == DriveType.network) driveIcon = Icons.cloud_outlined;
    if (drive.driveType == DriveType.optical) driveIcon = Icons.album;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(driveIcon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(drive.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(
                        'Mount: ${drive.mountPath} ${drive.fileSystem != null ? "• ${drive.fileSystem}" : ""}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (drive.isPrimary)
                  const Chip(
                    label: Text('Primary', style: TextStyle(fontSize: 10)),
                    padding: EdgeInsets.zero,
                  ),
                if (drive.isRemovable)
                  const Chip(
                    label: Text('Removable', style: TextStyle(fontSize: 10)),
                    padding: EdgeInsets.zero,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: usedRatio,
                minHeight: 8,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Available: ${drive.availableFormatted}', style: const TextStyle(fontSize: 12)),
                Text('Used: ${drive.usedFormatted} (${drive.usedPercent.toStringAsFixed(1)}%)', style: const TextStyle(fontSize: 12)),
                Text('Total: ${drive.totalFormatted}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInspectorTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Inspect Storage & Find Large Files',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Scan a directory or volume to discover space consumers and select files to offload into your cloud storage.',
                  style: TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _scanPathController,
                        decoration: const InputDecoration(
                          labelText: 'Directory or Volume Path',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: _isScanning ? null : _startDirectoryScan,
                      icon: _isScanning
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.play_arrow),
                      label: Text(_isScanning ? 'Scanning...' : 'Scan'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        if (_scanProgress != null) ...[
          // Live Progress Card
          Card(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _isScanning ? 'Scan in progress...' : 'Scan Complete',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _isScanning ? Colors.blue : Colors.green,
                        ),
                      ),
                      Text('Files: ${_scanProgress!.filesScannedCount} (${_scanProgress!.formattedBytesScanned})'),
                    ],
                  ),
                  if (_scanProgress!.currentPath != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _scanProgress!.currentPath!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Category Breakdown Chips
          if (_scanProgress!.categoryBreakdown.isNotEmpty) ...[
            const Text('Category Breakdown:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _scanProgress!.categoryBreakdown.entries.map((entry) {
                final count = _scanProgress!.categoryCount[entry.key] ?? 0;
                return Chip(
                  avatar: Icon(_getCategoryIcon(entry.key), size: 16),
                  label: Text('${entry.key.displayName}: ${ByteFormatter.format(entry.value)} ($count files)'),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
          ],
        ],

        // Candidates List Header
        if (_candidates.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Candidate Space Hogs (${_candidates.length})',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              Row(
                children: [
                  TextButton(onPressed: () => _selectAllCandidates(true), child: const Text('Select All')),
                  TextButton(onPressed: () => _selectAllCandidates(false), child: const Text('Deselect All')),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),

          ..._candidates.asMap().entries.map((entry) {
            final idx = entry.key;
            final file = entry.value;
            return Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: CheckboxListTile(
                value: file.isSelected,
                onChanged: (_) => _toggleCandidateSelection(idx),
                secondary: Icon(_getCategoryIcon(file.category)),
                title: Text(file.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('${file.formattedSize} • ${file.path}', maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            );
          }),

          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: Colors.blue.shade700,
            ),
            onPressed: _showMigrationDialog,
            icon: const Icon(Icons.cloud_upload),
            label: Text(
              'Offload Selected (${_candidates.where((c) => c.isSelected).length}) to Cloud',
              style: const TextStyle(fontSize: 16),
            ),
          ),
          const SizedBox(height: 24),
        ] else if (!_isScanning && _scanProgress != null) ...[
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('No large files (> 5MB) found in the selected folder.'),
            ),
          ),
        ],
      ],
    );
  }

  IconData _getCategoryIcon(FileCategory category) {
    switch (category) {
      case FileCategory.video:
        return Icons.movie;
      case FileCategory.audio:
        return Icons.music_note;
      case FileCategory.image:
        return Icons.image;
      case FileCategory.document:
        return Icons.description;
      case FileCategory.archive:
        return Icons.archive;
      case FileCategory.code:
        return Icons.code;
      case FileCategory.other:
        return Icons.insert_drive_file;
    }
  }
}
