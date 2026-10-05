import 'dart:math' as math;

import 'edge_detect.dart';

/// What the live camera shows and gates on after one frame of tracking.
class TrackState {
  const TrackState({this.quad, this.raw, this.confidence = 0, this.stable = false, this.inside = false, this.ready = false, this.realSides = 0});
  final Quad? quad; // smoothed leader for drawing (null: nothing tracked)
  final Quad? raw; // the leader's latest raw detection (the capture hint)
  final double confidence; // 0..1: the leader's average evidence (score × share of real sides) × its margin over the best genuinely different track
  final bool stable; // the leader held still for [PageTracker.hold] (at least two frames)
  final bool inside; // all four corners inside the visible preview (2 % margin)
  final bool ready; // confidence ≥ 0.6, inside, stable and sharp: auto-capture / "Document detected"
  final int realSides;
  static const none = TrackState();
}

class _Track {
  _Track(this.det);
  Detection det; // latest raw detection
  double score = 0; // exponentially decayed evidence, saturating at the detections' evidence
  double num = 0, den = 0; // decayed sums of (evidence, 1): num / den = recent average evidence
  int missed = 0, leadFrames = 0;
  final recent = <(Quad, Duration)>[]; // raw quads since the last gap, with their frame times
}

/// Multi-hypothesis tracking of live detections: the top-3 quads of every frame are associated with tracks by
/// corner distance (< 6 %; a second outline of the same page in one frame is a variant, not a new track). Each
/// track keeps exponentially decayed evidence (τ ≈ 5 frames; evidence = the detector's confidence × the share of
/// sides it really saw), the leader changes only when another track has led by more than [switchMargin] for
/// [switchFrames] frames, and the displayed corners glide (α) instead of jittering.
///
/// The gate ([TrackState.ready]): average evidence × margin over the best GENUINELY different track (one sharing
/// three corners with the leader is the same page with a corner in doubt, not a rival) ≥ [minConfidence], all
/// corners inside the visible preview ([coverVisible]), the leader still for [hold] and the frame sharper than
/// [minSharpness]. A stable wrong blob cannot pass as a document: a close rival or completed sides keep it low.
class PageTracker {
  PageTracker({
    this.frames = 5,
    this.tolerance = .025,
    this.tau = 5,
    this.alpha = .4,
    this.associate = .06,
    this.switchMargin = .1,
    this.switchFrames = 3,
    this.minConfidence = .6,
    this.minSharpness = 40,
    this.same = .03,
    this.variantMargin = .03,
  });
  final int frames; // auto-capture speed: the leader holds still for [frames] frames at the nominal 5 fps ([hold])
  static const speedFrames = [8, 5, 3]; // [frames] per auto-capture speed: careful, balanced (the default), fast
  static const nominalFrame = Duration(milliseconds: 200);

  /// How long the leader must hold still. A time, not a frame count: a phone that analyses 2 frames a second
  /// waits as long as one that analyses 8, and two frames at least are compared.
  Duration get hold => nominalFrame * (frames - 1);
  final double tolerance, tau, alpha, associate, switchMargin, minConfidence, minSharpness, same, variantMargin;
  final int switchFrames;
  final _tracks = <_Track>[];
  _Track? _leader;
  Quad? _shown;
  TrackState _state = TrackState.none;
  Duration _clock = -nominalFrame; // frame time when the caller passes none: one nominal frame per push

  TrackState get state => _state;

  /// The top-2 tracks' raw quads, to seed the next frame's candidates.
  List<Quad> get seeds => [for (final t in _tracks.take(2)) t.det.quad];

  /// One frame's ranked detections (best first), with the frame's sharpness, the visible part of it and its time
  /// ([at]; default: one [nominalFrame] after the previous push).
  TrackState push(List<Detection> ranked, {double sharpness = double.infinity, NRect visible = NRect.full, Duration? at}) {
    final now = _clock = at ?? _clock + nominalFrame;
    final k = math.exp(-1 / tau);
    for (final t in _tracks) {
      t.score *= k;
      t.num *= k;
      t.den *= k;
      t.missed++;
    }
    for (final d in ranked.take(3)) {
      _Track? best;
      var bestDist = associate;
      for (final t in _tracks) {
        final dist = t.det.quad.maxCornerDistance(d.quad);
        if (dist < bestDist) (best, bestDist) = (t, dist);
      }
      if (best != null && best.missed == 0) continue; // a variant of an outline already matched this frame: same page
      if (best == null) {
        best = _Track(d);
        _tracks.add(best);
      }
      // Evidence = the detector's confidence × the share of sides it actually saw (a completed side is a guess).
      final e = d.confidence * d.realSides / 4;
      best
        ..det = d
        ..missed = 0
        ..score += e * (1 - k)
        ..num += e
        ..den += 1
        ..recent.add((d.quad, now));
      // A sliding window: the oldest frame goes once the next one alone still spans the hold.
      while (best.recent.length > 2 && now - best.recent[1].$2 >= hold) {
        best.recent.removeAt(0);
      }
    }
    _tracks.removeWhere((t) => t.missed > 2 || (t.missed > 0 && t.score < .05));
    for (final t in _tracks) {
      if (t.missed > 0) t.recent.clear(); // a gap breaks the stillness
    }
    _tracks.sort((a, b) => b.score.compareTo(a.score));
    // Leader: kept while it lives; a competitor takes over after leading clearly for a few frames.
    var leader = _leader;
    if (leader == null || !_tracks.contains(leader)) {
      leader = _tracks.firstOrNull;
      for (final t in _tracks) {
        t.leadFrames = 0;
      }
    } else {
      final top = _tracks.first;
      if (top != leader && top.score > leader.score + switchMargin) {
        if (++top.leadFrames >= switchFrames) leader = top;
      } else {
        for (final t in _tracks) {
          if (t != leader) t.leadFrames = 0;
        }
      }
    }
    if (leader != _leader) {
      _leader = leader;
      _shown = null; // snap to the new page, no sliding across the screen
      for (final t in _tracks) {
        t.leadFrames = 0;
      }
    }
    if (leader == null) return _state = TrackState.none;
    final raw = leader.det.quad;
    final shown = _shown == null || _shown!.maxCornerDistance(raw) > .12 ? raw : _shown!.lerp(raw, alpha);
    _shown = shown;
    // Margins, both per frame of the leader's history (not the decayed sums, which ramp up from zero): a rival seen in
    // every frame counts with its full evidence from the first frame on, one seen once fades.
    // - over the best GENUINELY different outline: 0.15 ahead for full confidence;
    // - over a same-page variant (three corners shared within [same], the fourth elsewhere: a bottom on the shadow
    //   line, a top on a heading): only that corner is in doubt, so the leader needs to win it by [variantMargin].
    final avg = leader.num / leader.den;
    var rival = 0.0, variant = 0.0;
    for (final t in _tracks) {
      if (t == leader) continue;
      if (_samePage(t.det.quad, raw)) {
        variant = math.max(variant, t.num / leader.den);
      } else {
        rival = math.max(rival, t.num / leader.den);
      }
    }
    final margin = math.min(((avg - rival + .05) / .2).clamp(0.0, 1.0), ((avg - variant) / variantMargin).clamp(0.0, 1.0));
    final confidence = (avg * margin).clamp(0.0, 1.0);
    final r = leader.recent;
    final stable = r.length >= 2 && now - r.first.$2 >= hold && r.every((e) => e.$1.maxCornerDistance(r.first.$1) < tolerance);
    final inside = raw.points.every((p) => visible.contains(p, .02));
    final ready = confidence >= minConfidence && inside && stable && sharpness > minSharpness;
    return _state = TrackState(quad: shown, raw: raw, confidence: confidence, stable: stable, inside: inside, ready: ready, realSides: leader.det.realSides);
  }

  bool _samePage(Quad a, Quad b) => [for (var i = 0; i < 4; i++) a.points[i].dist(b.points[i]) < same].where((c) => c).length >= 3;

  void reset() {
    _tracks.clear();
    _leader = null;
    _shown = null;
    _state = TrackState.none;
  }
}

/// The part of the analysis frame (sensor orientation, normalised) that a BoxFit.cover camera preview shows in a
/// viewport of aspect [viewAspect] (width / height). [previewAspect] and [analysisAspect] are the upright width /
/// height of the preview and analysis streams (centred crops of one sensor: [mapBetweenStreams]); [sensor] is the
/// sensor orientation (270, else 90: the frame is turned to portrait as the scanner screen does).
NRect coverVisible(double viewAspect, double previewAspect, double analysisAspect, int sensor) {
  final w = math.min(1.0, viewAspect / previewAspect) / 2, h = math.min(1.0, previewAspect / viewAspect) / 2;
  final q = mapBetweenStreams(Quad(NPoint(.5 - w, .5 - h), NPoint(.5 + w, .5 - h), NPoint(.5 + w, .5 + h), NPoint(.5 - w, .5 + h)), previewAspect, analysisAspect);
  final u0 = q.tl.x.clamp(0.0, 1.0), v0 = q.tl.y.clamp(0.0, 1.0), u1 = q.br.x.clamp(0.0, 1.0), v1 = q.br.y.clamp(0.0, 1.0);
  // Upright (u, v) back to the sensor frame: 90° shows (1 − y, x), 270° shows (y, 1 − x).
  return sensor == 270 ? NRect(1 - v1, u0, 1 - v0, u1) : NRect(v0, 1 - u1, v1, 1 - u0);
}
