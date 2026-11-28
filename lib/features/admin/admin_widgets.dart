import 'package:flutter/material.dart';

import '../../core/util/image_upload.dart';
import '../../core/widgets/common.dart';

/// Pick a brand color from presets or type a hex value.
class BrandColorPicker extends StatefulWidget {
  const BrandColorPicker({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  static const presets = <int>[
    0xFFE4572E,
    0xFFD32F2F,
    0xFFF59E0B,
    0xFF16A34A,
    0xFF0D9488,
    0xFF2563EB,
    0xFF7C3AED,
    0xFFDB2777,
    0xFF1B1F3B,
    0xFF3F3F46,
  ];

  @override
  State<BrandColorPicker> createState() => _BrandColorPickerState();
}

class _BrandColorPickerState extends State<BrandColorPicker> {
  late final TextEditingController _hex = TextEditingController(
    text: _toHex(widget.value),
  );

  static String _toHex(int v) =>
      (v & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();

  @override
  void didUpdateWidget(covariant BrandColorPicker old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value &&
        _hex.text.toUpperCase() != _toHex(widget.value)) {
      _hex.text = _toHex(widget.value);
    }
  }

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  void _onHex(String s) {
    final clean = s.replaceAll('#', '').trim();
    if (clean.length == 6) {
      final v = int.tryParse(clean, radix: 16);
      if (v != null) widget.onChanged(0xFF000000 | v);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final c in BrandColorPicker.presets)
              GestureDetector(
                onTap: () => widget.onChanged(c),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Color(c),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: widget.value == c
                          ? t.colorScheme.onSurface
                          : Colors.transparent,
                      width: 3,
                    ),
                  ),
                  child: widget.value == c
                      ? const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 18,
                        )
                      : null,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: 180,
          child: TextField(
            controller: _hex,
            onChanged: _onHex,
            maxLength: 7,
            decoration: InputDecoration(
              counterText: '',
              labelText: 'Hex color',
              prefixIcon: Container(
                margin: const EdgeInsets.all(12),
                width: 20,
                decoration: BoxDecoration(
                  color: Color(widget.value),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Image preview with an upload button. Calls [onChanged] with the new URL.
class ImagePickerField extends StatefulWidget {
  const ImagePickerField({
    super.key,
    required this.label,
    required this.url,
    required this.onChanged,
    this.aspect = 1,
    this.height = 120,
  });
  final String label;
  final String url;
  final ValueChanged<String> onChanged;
  final double aspect;
  final double height;

  @override
  State<ImagePickerField> createState() => _ImagePickerFieldState();
}

class _ImagePickerFieldState extends State<ImagePickerField> {
  bool _busy = false;

  Future<void> _pick() async {
    setState(() => _busy = true);
    try {
      final url = await ImageUpload.pickAndUpload();
      if (url != null) widget.onChanged(url);
    } catch (e) {
      if (mounted) showToast(context, '$e', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: _busy ? null : _pick,
          child: Container(
            height: widget.height,
            width: widget.height * widget.aspect,
            decoration: BoxDecoration(
              color: t.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: t.colorScheme.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: _busy
                ? const Center(
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  )
                : widget.url.isEmpty
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        color: t.colorScheme.primary,
                      ),
                      const SizedBox(height: 6),
                      Text('Upload', style: t.textTheme.labelMedium),
                    ],
                  )
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      NetImage(widget.url),
                      Positioned(
                        right: 6,
                        bottom: 6,
                        child: CircleAvatar(
                          radius: 15,
                          backgroundColor: t.colorScheme.surface,
                          child: Icon(
                            Icons.edit_rounded,
                            size: 16,
                            color: t.colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

/// Wraps content in a titled card used across admin pages.
class AdminCard extends StatelessWidget {
  const AdminCard({
    super.key,
    this.title,
    this.subtitle,
    required this.child,
    this.padding = 20,
  });
  final String? title;
  final String? subtitle;
  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Text(
                title!,
                style: t.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subtitle != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    subtitle!,
                    style: t.textTheme.bodySmall?.copyWith(
                      color: t.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
            ],
            child,
          ],
        ),
      ),
    );
  }
}
