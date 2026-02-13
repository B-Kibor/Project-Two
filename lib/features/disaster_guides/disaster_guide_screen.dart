import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../core/accessibility/accessibility_provider.dart';
import '../../core/storage/storage_service.dart';
import '../../core/storage/disaster_guide.dart';
import '../../shared/widgets/accessibility_button.dart';

class DisasterGuideScreen extends ConsumerStatefulWidget {
  final String disasterId;

  const DisasterGuideScreen({super.key, required this.disasterId});

  @override
  ConsumerState<DisasterGuideScreen> createState() => _DisasterGuideScreenState();
}

class _DisasterGuideScreenState extends ConsumerState<DisasterGuideScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DisasterGuide? _disasterGuide;
  FlutterTts? _flutterTts;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadDisasterGuide();
    _initTts();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _flutterTts?.stop();
    super.dispose();
  }

  void _loadDisasterGuide() {
    _disasterGuide = StorageService.getDisasterGuide(widget.disasterId);
    setState(() {});
  }

  void _initTts() async {
    _flutterTts = FlutterTts();
    await _flutterTts?.setLanguage('en-US');
    await _flutterTts?.setSpeechRate(0.5);
  }

  void _speakText(String text) async {
    final settings = ref.read(accessibilityProvider);
    if (settings.readAloud && _flutterTts != null) {
      final cleanText = text.replaceAll(RegExp(r'[✅❌]'), '');
      await _flutterTts?.speak(cleanText);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    if (_disasterGuide == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loading...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    border: Border(
                      bottom: BorderSide(
                        color: theme.colorScheme.outline.withOpacity(0.2),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _disasterGuide!.icon,
                              style: TextStyle(fontSize: theme.textTheme.headlineMedium!.fontSize),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _disasterGuide!.title,
                              style: theme.textTheme.headlineSmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 48), // Balance the back button
                    ],
                  ),
                ),
                
                // Tabs
                TabBar(
                  controller: _tabController,
                  tabs: const [
                    Tab(text: 'BEFORE'),
                    Tab(text: 'DURING'),
                    Tab(text: 'AFTER'),
                  ],
                ),
                
                // Content
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildStepsList('before'),
                      _buildStepsList('during'),
                      _buildStepsList('after'),
                    ],
                  ),
                ),
              ],
            ),
            
            const AccessibilityButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildStepsList(String phase) {
    final steps = _disasterGuide!.getStepsByPhase(phase);
    final theme = Theme.of(context);
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: steps.length + (phase == 'during' && _disasterGuide!.warnings.isNotEmpty ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < steps.length) {
          final step = steps[index];
          final isDanger = step.toLowerCase().contains('do not') || 
                          step.toLowerCase().contains('don\'t') || 
                          step.toLowerCase().contains('avoid');
          final formattedStep = isDanger ? '❌ $step' : '✅ $step';
          
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            color: isDanger 
                ? theme.colorScheme.errorContainer.withOpacity(0.3)
                : null,
            child: InkWell(
              onTap: () => _speakText(formattedStep),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  formattedStep,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ),
          );
        } else {
          // Warnings section for 'during' phase
          return _buildWarningsSection();
        }
      },
    );
  }

  Widget _buildWarningsSection() {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.only(top: 20),
      color: theme.colorScheme.errorContainer.withOpacity(0.2),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '⚠️ Important Warnings',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ..._disasterGuide!.warnings.map((warning) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '• $warning',
                style: theme.textTheme.bodyMedium,
              ),
            )),
          ],
        ),
      ),
    );
  }
}