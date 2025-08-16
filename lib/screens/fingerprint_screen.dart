import 'package:flutter/material.dart';
import '../models/fingerprint_data.dart';
import '../services/fingerprint_service.dart';
import '../l10n/app_localizations.dart';

class FingerprintScreen extends StatefulWidget {
  const FingerprintScreen({super.key});

  @override
  State<FingerprintScreen> createState() => _FingerprintScreenState();
}

class _FingerprintScreenState extends State<FingerprintScreen> {
  List<FingerprintData> _fingerprints = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFingerprints();
  }

  Future<void> _loadFingerprints() async {
    final fingerprints = await FingerprintService.getRegisteredFingerprints();
    setState(() {
      _fingerprints = fingerprints;
      _isLoading = false;
    });
  }

  Future<void> _deleteFingerprint(String id) async {
    final success = await FingerprintService.removeFingerprint(id);
    if (success) {
      _loadFingerprints();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('지문이 삭제되었습니다')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.appTitle ?? 'PickMaster'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _fingerprints.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.fingerprint,
                        size: 80,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '등록된 지문이 없습니다',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '지문을 등록하면 선택에서 제외됩니다',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _fingerprints.length,
                  itemBuilder: (context, index) {
                    final fingerprint = _fingerprints[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.fingerprint,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        title: Text(
                          fingerprint.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          '등록일: ${fingerprint.createdAt.year}년 ${fingerprint.createdAt.month}월 ${fingerprint.createdAt.day}일',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            Icons.delete,
                            color: Theme.of(context).colorScheme.error,
                          ),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('지문 삭제'),
                                content: Text('${fingerprint.name}님의 지문을 삭제하시겠습니까?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('취소'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      _deleteFingerprint(fingerprint.id);
                                    },
                                    child: Text(
                                      '삭제',
                                      style: TextStyle(
                                        color: Theme.of(context).colorScheme.error,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const RegisterFingerprintScreen(),
            ),
          ).then((_) => _loadFingerprints());
        },
        icon: const Icon(Icons.add),
        label: const Text('지문 등록'),
      ),
    );
  }
}

// 지문 등록 화면
class RegisterFingerprintScreen extends StatefulWidget {
  const RegisterFingerprintScreen({super.key});

  @override
  State<RegisterFingerprintScreen> createState() => _RegisterFingerprintScreenState();
}

class _RegisterFingerprintScreenState extends State<RegisterFingerprintScreen> {
  final _nameController = TextEditingController();
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    // Add listener to update UI when text changes
    _nameController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('지문 등록'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '이름',
                hintText: '지문 주인의 이름을 입력하세요',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '지문 등록 방법',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '1. 위에 이름을 입력하세요\n'
                      '2. 아래 "기록 시작" 버튼을 누르세요\n'
                      '3. 메인 화면에서 손가락으로 터치하세요\n'
                      '4. 터치 패턴이 저장됩니다',
                      textAlign: TextAlign.left,
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _nameController.text.isEmpty ? null : () {
                // 메인 화면으로 이동하여 터치 기록
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FingerprintRecordingScreen(
                      name: _nameController.text,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
              child: const Text(
                '기록 시작',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 지문 기록 화면
class FingerprintRecordingScreen extends StatefulWidget {
  final String name;
  
  const FingerprintRecordingScreen({
    super.key,
    required this.name,
  });

  @override
  State<FingerprintRecordingScreen> createState() => _FingerprintRecordingScreenState();
}

class _FingerprintRecordingScreenState extends State<FingerprintRecordingScreen> {
  final List<double> _touchPattern = [];
  bool _isRecording = false;
  DateTime? _lastTouchTime;

  void _recordTouch() {
    final now = DateTime.now();
    if (_lastTouchTime != null) {
      final duration = now.difference(_lastTouchTime!).inMilliseconds.toDouble();
      _touchPattern.add(duration);
    }
    _lastTouchTime = now;
    
    setState(() {
      _isRecording = true;
    });
    
    // After recording enough touches, save the pattern
    if (_touchPattern.length >= 3) {
      _saveFingerprint();
    }
  }

  Future<void> _saveFingerprint() async {
    final success = await FingerprintService.registerFingerprint(
      widget.name,
      _touchPattern,
    );
    
    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${widget.name}님의 지문이 등록되었습니다')),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('지문 등록에 실패했습니다')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
      body: GestureDetector(
        onTapDown: (_) => _recordTouch(),
        child: Container(
          color: Colors.transparent,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.fingerprint,
                  size: 120,
                  color: _isRecording ? Colors.green : Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 20),
                Text(
                  _isRecording ? '터치 패턴 기록중...' : '화면을 터치하세요',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  '${widget.name}님의 지문을 기록합니다',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 10),
                Text(
                  '화면을 4번 이상 터치하세요 (${_touchPattern.length + 1}/4)',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 40),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('취소'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}