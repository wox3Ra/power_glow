import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/charging_widgets.dart';

class CustomScreen extends StatefulWidget {
  const CustomScreen({super.key});

  @override
  State<CustomScreen> createState() => _CustomScreenState();
}

class _CustomScreenState extends State<CustomScreen>
    with TickerProviderStateMixin {
  String? _imagePath;
  bool _imageExists = false;
  List<EditorWidgetData> _widgets = [];
  String? _selectedId;
  int _batteryLevel = 72;

  late AnimationController _pulseCtrl;
  late AnimationController _cycleCtrl;
  late DateTime _now;
  late Timer _clockTimer;

  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);
    _cycleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _now = DateTime.now();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    _loadSaved();
    Battery().batteryLevel.then((v) {
      if (mounted) setState(() => _batteryLevel = v);
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _cycleCtrl.dispose();
    _clockTimer.cancel();
    super.dispose();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('custom_image_path');
    final widgetsJson = prefs.getString('custom_widgets');
    List<EditorWidgetData> widgets = [];
    if (widgetsJson != null) {
      try {
        final list = jsonDecode(widgetsJson) as List;
        widgets = list
            .map((j) => EditorWidgetData.fromJson(j as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }
    if (widgets.isEmpty) {
      widgets = [
        EditorWidgetData(
          id: 'clock_default',
          type: EditorWidgetType.clock,
          x: 0.5,
          y: 0.35,
        ),
        EditorWidgetData(
          id: 'label_default',
          type: EditorWidgetType.chargingLabel,
          x: 0.5,
          y: 0.68,
        ),
      ];
    }
    final exists = path != null && await File(path).exists();
    if (mounted) {
      setState(() {
        _imagePath = path;
        _imageExists = exists;
        _widgets = widgets;
      });
    }
  }

  Future<void> _saveAll() async {
    if (_imagePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Önce bir arka plan seçin'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('custom_image_path', _imagePath!);
    await prefs.setString(
      'custom_widgets',
      jsonEncode(_widgets.map((w) => w.toJson()).toList()),
    );
    await prefs.setBool('custom_active', true);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Şarj ekranı kaydedildi!'),
          backgroundColor: Color(0xFF1A1A2E),
        ),
      );
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final result = await _picker.pickImage(source: source, imageQuality: 90);
    if (result == null || !mounted) return;
    final exists = await File(result.path).exists();
    setState(() {
      _imagePath = result.path;
      _imageExists = exists;
    });
  }

  EditorWidgetData? get _selected {
    if (_selectedId == null) return null;
    try {
      return _widgets.firstWhere((w) => w.id == _selectedId);
    } catch (_) {
      return null;
    }
  }

  // Single-widget rule: if type already exists, select it; don't add a second
  void _addWidget(EditorWidgetType type) {
    EditorWidgetData? existing;
    try {
      existing = _widgets.firstWhere((w) => w.type == type);
    } catch (_) {}
    if (existing != null) {
      setState(() => _selectedId = existing!.id);
      return;
    }
    final id = '${type.name}_${DateTime.now().millisecondsSinceEpoch}';
    setState(() {
      _widgets.add(EditorWidgetData(id: id, type: type, x: 0.5, y: 0.5));
      _selectedId = id;
    });
  }

  void _deleteSelected() {
    if (_selectedId == null) return;
    setState(() {
      _widgets.removeWhere((w) => w.id == _selectedId);
      _selectedId = null;
    });
  }

  String _etaStr(int level) {
    final min = ((100 - level) * 1.2).round();
    if (min < 60) return '$min dk';
    return '${min ~/ 60}s ${min % 60}dk';
  }

  // ─────────────────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050510),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: _imageExists
                  ? _buildMockupArea()
                  : _buildPickerPrompt(),
            ),
            _buildBottomPanel(),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────
  // TOP BAR
  // ─────────────────────────────────────────────────────────────────

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        children: [
          ShaderMask(
            shaderCallback: (b) => const LinearGradient(
              colors: [Color(0xFFFF6B35), Color(0xFFBB00FF)],
            ).createShader(b),
            child: const Text(
              'Kendin Oluştur',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Spacer(),
          if (_imageExists) ...[
            _topBtn(
              Icons.image_rounded,
              'Arka Plan',
              _showImageSourceSheet,
            ),
            const SizedBox(width: 8),
            _topBtn(
              Icons.check_rounded,
              'Uygula',
              _saveAll,
              accent: const Color(0xFFFF6B35),
            ),
          ],
        ],
      ),
    );
  }

  Widget _topBtn(
    IconData icon,
    String label,
    VoidCallback onTap, {
    Color? accent,
  }) {
    final c = accent ?? Colors.white60;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: c, size: 14),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: c,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────
  // PICKER PROMPT (no image selected)
  // ─────────────────────────────────────────────────────────────────

  Widget _buildPickerPrompt() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: _showImageSourceSheet,
            child: Container(
              width: 180,
              height: 130,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: const Color(0xFF1E1E40),
                  width: 2,
                ),
                color: const Color(0xFF0E0E1E),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B35).withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add_photo_alternate_rounded,
                      color: Color(0xFFFF6B35),
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Arka Plan Seç',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Fotoğraf veya GIF',
                    style: TextStyle(color: Colors.white38, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Başlamak için bir arka plan seçin',
            style: TextStyle(color: Colors.white24, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────
  // PHONE MOCKUP AREA
  // ─────────────────────────────────────────────────────────────────

  Widget _buildMockupArea() {
    return LayoutBuilder(
      builder: (ctx, constraints) {
        // Phone proportions ~9:19.5
        final maxW = constraints.maxWidth * 0.68;
        final maxH = constraints.maxHeight * 0.97;
        double pw = maxW;
        double ph = pw * (19.5 / 9);
        if (ph > maxH) {
          ph = maxH;
          pw = ph * (9 / 19.5);
        }

        return Center(
          child: Container(
            width: pw,
            height: ph,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(34),
              border: Border.all(color: const Color(0xFF2A2A50), width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.65),
                  blurRadius: 24,
                  spreadRadius: 6,
                ),
                BoxShadow(
                  color: const Color(0xFF7C4DFF).withValues(alpha: 0.08),
                  blurRadius: 40,
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: AnimatedBuilder(
              animation: Listenable.merge([_pulseCtrl, _cycleCtrl]),
              builder: (_, __) => Stack(
                children: [
                  // Background image
                  Positioned.fill(
                    child: Image.file(
                      File(_imagePath!),
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                    ),
                  ),
                  // Dim
                  Container(color: Colors.black.withValues(alpha: 0.18)),
                  // Tap anywhere to deselect
                  GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () => setState(() => _selectedId = null),
                    child: const SizedBox.expand(),
                  ),
                  // Draggable widgets
                  ..._widgets.map((w) => _buildDraggable(w, pw, ph)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ─────────────────────────────────────────────────────────────────
  // DRAGGABLE WIDGET (scale bug fix: Transform.scale wraps the border)
  // ─────────────────────────────────────────────────────────────────

  Widget _buildDraggable(EditorWidgetData w, double pw, double ph) {
    final isSelected = _selectedId == w.id;
    final pulse = _pulseCtrl.value;
    final cycle = _cycleCtrl.value;
    final color = w.color;

    Widget content;
    switch (w.type) {
      case EditorWidgetType.clock:
        content = buildClockWidget(
          style: w.styleIndex,
          color: color,
          now: _now,
          pulse: pulse,
          cycle: cycle,
        );
      case EditorWidgetType.date:
        content = buildDateWidget(
          style: w.styleIndex,
          color: color,
          now: _now,
        );
      case EditorWidgetType.battery:
        content = buildBatteryWidget(
          style: w.styleIndex,
          color: color,
          level: _batteryLevel,
          pulse: pulse,
        );
      case EditorWidgetType.chargingLabel:
        content = buildChargingLabelWidget(
          style: w.styleIndex,
          color: color,
          level: _batteryLevel,
          eta: _etaStr(_batteryLevel),
          pulse: pulse,
        );
    }

    return Positioned(
      left: w.x * pw,
      top: w.y * ph,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: GestureDetector(
          onTap: () =>
              setState(() => _selectedId = isSelected ? null : w.id),
          onPanUpdate: (d) => setState(() {
            w.x = (w.x + d.delta.dx / pw).clamp(0.04, 0.96);
            w.y = (w.y + d.delta.dy / ph).clamp(0.04, 0.96);
          }),
          // Transform.scale wraps the border so both scale together
          child: Transform.scale(
            scale: w.scale,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 130),
              padding:
                  isSelected ? const EdgeInsets.all(5) : EdgeInsets.zero,
              decoration: isSelected
                  ? BoxDecoration(
                      border: Border.all(
                        color: color.withValues(alpha: 0.85),
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      color: color.withValues(alpha: 0.07),
                    )
                  : null,
              child: content,
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────
  // BOTTOM PANEL
  // ─────────────────────────────────────────────────────────────────

  Widget _buildBottomPanel() {
    final sel = _selected;
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0A0A18),
        border: Border(top: BorderSide(color: Color(0xFF1A1A30))),
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        14,
        16,
        MediaQuery.of(context).padding.bottom + 14,
      ),
      child: sel != null ? _buildControlPanel(sel) : _buildToolbar(),
    );
  }

  // ─────────────────────────────────────────────────────────────────
  // TOOLBAR (no widget selected)
  // ─────────────────────────────────────────────────────────────────

  Widget _buildToolbar() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'WİDGET EKLE',
          style: TextStyle(
            color: Colors.white30,
            fontSize: 10,
            letterSpacing: 2,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: EditorWidgetType.values.map(_addBtn).toList(),
        ),
      ],
    );
  }

  Widget _addBtn(EditorWidgetType type) {
    final exists = _widgets.any((w) => w.type == type);
    const green = Color(0xFF00FF88);
    const orange = Color(0xFFFF6B35);
    final c = exists ? green : orange;

    return GestureDetector(
      onTap: () => _addWidget(type),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: exists
              ? green.withValues(alpha: 0.08)
              : const Color(0xFF0E0E20),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: exists
                ? green.withValues(alpha: 0.4)
                : const Color(0xFF1E1E40),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(EditorWidgetData.typeIcon(type), color: c, size: 20),
            const SizedBox(height: 4),
            Text(
              EditorWidgetData.typeName(type),
              style: TextStyle(
                color: exists ? green : Colors.white60,
                fontSize: 9,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (exists) ...[
              const SizedBox(height: 3),
              const Icon(Icons.check_circle, color: green, size: 10),
            ],
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────
  // CONTROL PANEL (widget selected)
  // ─────────────────────────────────────────────────────────────────

  Widget _buildControlPanel(EditorWidgetData w) {
    final styles = EditorWidgetData.styleNames(w.type);
    final color = w.color;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header row
        Row(
          children: [
            Icon(EditorWidgetData.typeIcon(w.type), color: color, size: 16),
            const SizedBox(width: 7),
            Text(
              EditorWidgetData.typeName(w.type),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: _deleteSelected,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.red.withValues(alpha: 0.4),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.delete_rounded, color: Colors.red, size: 13),
                    SizedBox(width: 4),
                    Text(
                      'Sil',
                      style: TextStyle(color: Colors.red, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () => setState(() => _selectedId = null),
              child: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.white38,
                size: 22,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Style chips
        SizedBox(
          height: 32,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: styles.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (_, i) {
              final sel = w.styleIndex == i;
              return GestureDetector(
                onTap: () => setState(
                  () => _widgets
                      .firstWhere((x) => x.id == w.id)
                      .styleIndex = i,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: sel
                        ? color.withValues(alpha: 0.2)
                        : const Color(0xFF0E0E20),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: sel ? color : const Color(0xFF1E1E40),
                    ),
                  ),
                  child: Text(
                    styles[i],
                    style: TextStyle(
                      color: sel ? color : Colors.white38,
                      fontSize: 10,
                      fontWeight:
                          sel ? FontWeight.w700 : FontWeight.normal,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),

        // 20 preset colors in a Wrap (2 rows of 10)
        Wrap(
          spacing: 7,
          runSpacing: 6,
          children: presetColors.map((c) {
            final active = w.colorValue == c.toARGB32();
            return GestureDetector(
              onTap: () => setState(
                () => _widgets
                    .firstWhere((x) => x.id == w.id)
                    .colorValue = c.toARGB32(),
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 130),
                width: active ? 28 : 22,
                height: active ? 28 : 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c,
                  border: Border.all(
                    color: active ? Colors.white : Colors.transparent,
                    width: 2,
                  ),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: c.withValues(alpha: 0.7),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 10),

        // Scale slider
        Row(
          children: [
            const Icon(Icons.remove_rounded, color: Colors.white30, size: 14),
            Expanded(
              child: SliderTheme(
                data: SliderThemeData(
                  trackHeight: 3,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 7),
                  activeTrackColor: color,
                  inactiveTrackColor: Colors.white12,
                  thumbColor: color,
                  overlayColor: color.withValues(alpha: 0.2),
                ),
                child: Slider(
                  value: w.scale.clamp(0.3, 2.5),
                  min: 0.3,
                  max: 2.5,
                  onChanged: (v) => setState(
                    () => _widgets
                        .firstWhere((x) => x.id == w.id)
                        .scale = v,
                  ),
                ),
              ),
            ),
            const Icon(Icons.add_rounded, color: Colors.white30, size: 14),
            const SizedBox(width: 4),
            Text(
              '${(w.scale * 100).round()}%',
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────
  // IMAGE SOURCE SHEET
  // ─────────────────────────────────────────────────────────────────

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0E0E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Arka Plan Kaynağı',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _sourceBtn(
                    Icons.photo_library_rounded,
                    'Galeri',
                    'Fotoğraf veya GIF',
                    () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.gallery);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _sourceBtn(
                    Icons.camera_alt_rounded,
                    'Kamera',
                    'Fotoğraf çek',
                    () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.camera);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sourceBtn(
    IconData icon,
    String title,
    String sub,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0A1A),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF1E1E40)),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFFFF6B35), size: 28),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sub,
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
