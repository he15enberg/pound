import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../../../core/theme/p_tokens.dart';

/// Still thumbnail of an exercise GIF (first frame, greyscale) on a white tile.
///
/// Lists show hundreds of exercises; animating every GIF would be slow, so only the first frame is decoded,
/// at thumbnail size, and kept in a small LRU cache. Greyscale keeps the black-and-white look.
class ExerciseThumb extends StatefulWidget {
  const ExerciseThumb({super.key, required this.asset, this.size = 48});

  final String asset;
  final double size;

  @override
  State<ExerciseThumb> createState() => _ExerciseThumbState();
}

class _ExerciseThumbState extends State<ExerciseThumb> {
  static final _cache = <String, ui.Image>{}; // insertion-ordered: first key = least recent
  static const _maxCached = 160;

  ui.Image? _image;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(ExerciseThumb old) {
    super.didUpdateWidget(old);
    if (old.asset != widget.asset) _load();
  }

  Future<void> _load() async {
    final key = widget.asset;
    final hit = _cache.remove(key);
    if (hit != null) {
      _cache[key] = hit; // move to most-recent
      setState(() => _image = hit);
      return;
    }
    setState(() => _image = null);
    try {
      final data = await rootBundle.load(key);
      final px = (widget.size * 3).round();
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List(), targetWidth: px, targetHeight: px);
      final frame = await codec.getNextFrame();
      codec.dispose();
      _cache[key] = frame.image;
      if (_cache.length > _maxCached) _cache.remove(_cache.keys.first);
      if (mounted && widget.asset == key) setState(() => _image = frame.image);
    } catch (_) {
      // missing asset: keep the blank tile
    }
  }

  static const _greyscale = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(PRadius.md),
        border: Border.all(color: p.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: AnimatedOpacity(
        opacity: _image == null ? 0 : 1,
        duration: PMotion.fast,
        child: _image == null
            ? const SizedBox.shrink()
            : ColorFiltered(
                colorFilter: _greyscale,
                child: RawImage(image: _image, fit: BoxFit.cover),
              ),
      ),
    );
  }
}
